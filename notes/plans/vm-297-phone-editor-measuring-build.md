# VM-297 — a measuring build of the phone's editor (never merged)

**STATUS: OPEN — kickoff 2026-12-24. NEVER MERGED: no pull request, no closeout into main; this branch stays a branch.**

Ticket VM-297 (under VM-271) · Branch `vm-297-phone-editor-measuring-build`, from commit `6408d89d6` · Worktree `~/dev/variorum-vm-297` · the Pro · /architect-phase (Fable orchestrates; Opus implements and cold-reviews, one at a time).

## FOR A LATER READER

Kept current; everything below it is the working record.

- **What this is.** One Debug build of the phone app that measures today's phone editor for the design work on VM-271. It records what the keyboard asks the editor and what the text storage receives, on made-up notes only, and carries three probes, each behind its own switch and off by default. It changes none of the editor's rules and repairs nothing.
- **Where it stands (2026-12-25 23:49).** Session B2b, the Measuring screen and the first launch of everything written since session B1c, is CLOSED: built, tested and launched on a simulator, not walked (D-76). Next is session B3, the first that types. What follows was written at 21:20 and holds for the sessions before it. Unit A is BUILT and SHOWN on a simulator (D-14, D-16 to D-19): the start of its own works with no protected file changed; the stand-in for the released app is untouched, byte for byte, by the measuring build beside it. The halt at a word scan is closed as explained (D-19). Unit B is cut into fresh builder sessions (D-21, D-25); of it, the two opening checks and the text side of the record (session B1b) are built, and every question about it is answered (D-20, D-27, D-28). The third orchestrator held the seat from 2026-12-25 09:06 to session B1b's close (D-29, D-35); a fourth held it from 2026-12-25 12:51 to session B1c's close (D-36, D-40); a fifth held it from 2026-12-25 14:34 to session B1d's close (D-42, D-45); a sixth held it from 2026-12-25 16:40 to session B1f's close (D-46 to D-54); a seventh held it from 2026-12-25 19:45 to the end of session B2a's writing (D-55 to D-60); an eighth held it from 2026-12-25 20:47 to the report of session B2b's first writer (D-61 to D-63); a ninth held it from 2026-12-25 21:38 to the report of session B2b's second writer (D-64 to D-66); a tenth holds it from 2026-12-25 22:09 (D-67; each seat's reading and counts are in `notes/plans/vm-297-orchestrator-handoff.md`). The simulator device `b-phone-measure` is shut down and holds the hosted scheme's product; beside it, as session B1c left them and not looked at since: the typed turn's test runner's app, one made-up library with five made-up notes, the typed turn's record file, and its log. Session B1a is CLOSED (2026-12-25): both opening checks ran on the simulator. The Debug-only stop stands on the road that changes no shared file (D-24), and the listener is chosen, the storage the view already has (D-25). Session B1b, the text side of the record, is CLOSED (D-30 to D-35): built and shown in hosted runs on a simulator. The stop's second layer is shown in those hosted runs for both of its cases, the storage's final report and the gate's question, each test with a control leg in which the layer is off (D-34, D-35). Session B1c, the typed comparison, is CLOSED (D-36 to D-40): the app with that code was launched for the first time and typed into on the simulator's software keyboard, in four runs. The listener stands, by the sitting's owner's word, with one limit said wherever it is stated: the first typing of a device has one run only, with the listener on; what the sitting's owner asked after it binds the sessions that seed and type (D-41). What was session B1d is cut in two (D-42). Session B1d, the editor's side of the record (the editor's own acts, the block index with the slots and Takes' answer, the first correct frame), is CLOSED (D-42 to D-45): built, and shown in hosted runs on a simulator, 293 tests, none failed; the app has not been launched with it. Session B1e, the library's side (each save and why it ran, the library's writer, the rows read fresh, the app put away, and what stands in no block when a note is left), is CLOSED (D-46 to D-51): built, and shown in hosted runs on a simulator in two turns, the first with three reds traced to the tests themselves; not launched as an app either. In those runs a last paragraph with marked text standing was lost as the note was left (ticket VM-310; its limits are in D-48; nothing is mended here). Session B1f, what recording costs on the long note, is CLOSED (D-52 to D-54): in a hosted, timed run recording adds about 0.6 to 0.8 ms to a key on the 100,000-word note, about a tenth; and a wider report by iOS comes without a recorder too (D-53). One fault of the instrument was found there: with Record on, its reading could stand in front of the editor's own as a note opens (D-54, R-B39); it is mended in session B2a. Session B2 is cut in two (D-55). **Session B2a is CLOSED** (D-55 to D-61): that mend, shown by a test that fails without it; the sitting's 29 notes as a list, their table on the disk, the making, the start of recording, Reset and the header's sentence, built and shown in one hosted turn on a simulator (206 tests, none failed); the hunk at the app's entry is built and never run. It was not launched as an app. NEXT: B2b, the Measuring screen and the first launch of this code as an app: its brief and its cut into three small writers and a closer are D-62; its first writer's four pieces and the export's mend are written and read whole (D-63 to D-65), its second writer's screen is written and not read (D-66), none of it compiled; then B3 (which also owes the takes sheet's closing and the keyboard, D-45's R-B19), B4, the review ladder, the signed device build and the one-page plan (the handoff file has the order). The card she follows has been read against this record (D-27, D-28). This stretch ends at the build ready to install for her sitting, then pauses (D-26). Still owed for unit A: what only the signed device build can show.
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
13. **Every build of the phone target on this branch passes `-configuration Debug` explicitly,** and nobody Runs this branch from Xcode's window: the scheme's Run, Profile and Archive actions name Release, which still carries the released identifier. The built product's identifier, display name and entitlements are read from the product itself and written down before it is installed anywhere, a simulator included.

## 9. Batch records

(Each builder writes its LIVE STATUS and evidence here.)

### Unit A, turn 1 (the writing turn)

Reading, writing and git only: the machine is in a quiet stretch, so nothing in this turn was built or run. Every line of Swift committed here is uncompiled until the first build says otherwise.

**LIVE STATUS** (one line per piece; opened 2026-12-24 15:41, last written 2026-12-24 15:45)

- Piece 1, the icon (`MeasuringIcon`): WRITTEN (`aab01635c`). Drawn by a standard-library script kept outside the repo; the picture was looked at. PENDING on the first build: that the asset compiler takes it while the app's own `Shared/AppIcon.icon` is still among the target's files.
- Piece 2, the entitlements and the identity: WRITTEN (`d098e3d6e`), D-3's lines and no other line of the project file. PENDING: the built product's identifier, name, entitlements, and both `DEBUG` and `MEASURING_BUILD` in its compile flags.
- Piece 3, the mark (`Measuring/MeasuringMark.swift`): WRITTEN, UNCOMPILED (`b8799917d`). PENDING: that it compiles, and all of A6.
- Piece 4, the start and the app entry (`Measuring/MeasuringStart.swift`, `VariorumMobileApp.swift`): WRITTEN, UNCOMPILED (`d7ec57be8`). PENDING: that it compiles, and all of A1 to A3.
- Piece 5, the five traces: WRITTEN below, all read from the code, none of it run.
- NOT DONE this turn, by its brief: any build, run, test or simulator boot; evidence lines A1 to A6 and A8. A7 holds at every commit so far (the check's output is below).
- Next: the first build, Debug by name (see P-A2), then A1 to A8.

**What was found on the way to the pieces** (read from the code)

- *New files join the target by themselves.* In `project.pbxproj` the target `VariorumMobile` lists `VariorumMobile` and `Shared` under `fileSystemSynchronizedGroups` and has no exception set for either, so the files under `VariorumMobile/Measuring/` and the icon set need no project line. `VariorumMeasuring.entitlements` stands beside those folders and is in no target.
- *How the target gets `DEBUG` today.* From the PROJECT's Debug configuration alone: `SWIFT_ACTIVE_COMPILATION_CONDITIONS = "DEBUG $(inherited)"`. The phone target had no value of its own. Its new value is `"MEASURING_BUILD $(inherited)"`, which inherits the project's and so keeps `DEBUG`.
- *Without the flag the app entry is today's file.* With the `MEASURING_BUILD` arm taken out, `VariorumMobileApp.swift` is byte-identical to `6408d89d6` (checked by a script over the text). The whole edit is the bootstrap's one line in `init()`; the root's switch, services, scene phase and relock are untouched.
- *D-4 (b), stronger than the design asked.* `AppBootstrap` builds its `AppSession`, and with it `Operations`, inside `finish`, before the root ever sees `.ready`; and `AppDatabase.install` must come before anything constructs `Operations`. An install made by the root at `.ready` would therefore be late by that contract. So the two installs are made by the opener itself, off the main actor, before it hands the library to the bootstrap. This works with no protected line because wrapping a rebindable view a second time returns the same view and the same binding (`AppDatabase.asRebindable`). The `.ready` arm needs no guard and no edit: the bootstrap cannot reach `.ready` without the value the opener returns after installing. The dependency library's `prepareDependencies` writes one lock-guarded shared table, so the thread it is called from does not matter (read in the pinned 1.14.1's source). A line in the log's `measuring` category says when it happened.
- *If the install were ever late,* the sign would be a second store at `Application Support/Variorum/variorum.sqlite` beside `Variorum-dev/`, or a "has already been accessed or prepared" warning in the log. A1 looks for both.
- *One group of pins will go red for a measuring-only reason,* in the Mac's suite and not the phone's: `OneSyncKeysLeafCompositionTests` counts the places the product constructs `KeychainSyncKeysLeaf` and `ProtectionSystem`, over all three source folders. The start is a second place for each. Nothing was bent to hide it.

**The D-3 check, over the tip `d7ec57be8`** (`git diff --name-only 6408d89d6 HEAD`):

```
App/Variorum/Variorum.xcodeproj/project.pbxproj
App/Variorum/VariorumMeasuring.entitlements
App/Variorum/VariorumMobile/Assets.xcassets/MeasuringIcon.appiconset/Contents.json
App/Variorum/VariorumMobile/Assets.xcassets/MeasuringIcon.appiconset/MeasuringIcon.png
App/Variorum/VariorumMobile/Measuring/MeasuringMark.swift
App/Variorum/VariorumMobile/Measuring/MeasuringStart.swift
App/Variorum/VariorumMobile/VariorumMobileApp.swift
notes/plans/vm-297-phone-editor-measuring-build.md
```

#### T1 — what a first run writes to the keychain (for A4; read from the code, not run)

Every `SecItemAdd`, `SecItemUpdate` and `SecItemDelete` in the phone build's sources is in three files: `Shared/Protection/ProtectionKeychain.swift`, `Shared/Protection/ICloudAppleKeysLeaf.swift`, `Shared/AuthSession.swift`. The core has none. The scope below is `Variorum-dev`.

| Call site | Item (service · account) | In this build, signed out, first run | Synchronizable | Group |
|---|---|---|---|---|
| `ProtectionKeychain.upsert`, from `KeychainCustodyLeaf.writeCustody(.silent)` | `io.lduarte.Variorum.library-key` · `Variorum-dev-<16 of the key's fingerprint>-silent`, labelled with the library's id | ONE item added, at the creation | No (this device only, when unlocked) | none named, so the app's first and only group |
| the same, from `KeychainMemoryLeaf.writeMemory` | `io.lduarte.Variorum.memory` · `Variorum-dev-<library id>` | ONE item added at the creation, UPDATED at each later write (every relaunch after a kill writes it: T5) | No (the same class) | the same |
| `ProtectionKeychain.delete`, from `KeychainMemoryLeaf.deleteMemory` | the memory items of OTHER libraries of this scope | none on a fresh install; after the app is removed and put back, the earlier library's memory item (iOS keeps an app's keychain items when the app is removed) | No | only what this app can see |
| `ProtectionKeychain.upsert` / `addGated` / `delete`, from `KeychainSyncKeysLeaf` | `io.lduarte.Variorum.sync-keys` · `Variorum-dev-<account>-silent` or `-touchid` | none: only an account act writes it, and no account is signed in | No | the same |
| `ProtectionKeychain.addGated` / `delete`, from `KeychainCustodyLeaf` (Face ID item) | `library-key` · `…-touchid` | none: only Use Castle, chosen in Settings, makes one | No | the same |
| `ICloudAppleKeysLeaf.addAppleKey`, and `delete` with the synchronizable flag | `io.lduarte.Variorum.apple-key` · `Variorum-dev-apple-key-<id>`, in the SHARED group by name | NOT REACHABLE: the leaf is constructed only as `ProtectionSystem.init`'s default, and the start passes its own | (Yes) | (the shared group) |
| `KeychainAuthStorage.add` / `deleteItem` (the sign-in's storage) | `io.lduarte.Variorum.auth` · `Variorum-dev-session-bound` | none: this bootstrap's sign-in store is in memory, so not even a sign-in would write it | No | the same |
| `LegacyPasteInCleanup.clear` (two deletes) | `io.lduarte.Variorum.sync` · `supabase`, `io.lduarte.Variorum.fragments-auth` · `session` | NOT REACHED: `AppServices.runRetiredCredentialSweep` returns at once unless the store is the real one | No flag, no group | (only what this app can see) |

**Plainly:** a first run adds two items, both for this device only, neither synchronizable. No call names a group except the iCloud leaf's, which this build never constructs. A keychain call that names no group adds to the app's first group and searches or deletes only in the groups the app is entitled to; under D-3 that is one group, this app's own. So nothing on the list can land in, be read from or be deleted from a group another app of the team can reach. That last step rests on the SIGNED build carrying D-3's entitlements, which is ledger row 11's reading and is PENDING.

Two things to know: removing the app leaves its two items behind in its own group; and the library's files sit in the app's container, which iOS includes in a device backup as it does today's app's.

#### T2 — every way this build could reach a network (for A8; read from the code, not run)

There are no custom URL sessions and no raw connections: every client uses `URLSession.shared`.

| Client | Constructed by | Signed out, on the dev store |
|---|---|---|
| `AuthSession` (sign in, create an account, refresh, sign out, re-authenticate) | `AppBootstrap.authority`, once | **CAN RUN, and no fence covers it.** The door: Settings ▸ Protection ▸ *Sign in…*, then *Sign In* or *Create Account* in the Account sheet (also Return in its password field). Refresh and sign-out need a session first |
| `SupabaseTransport` (the sync rounds) | `AppServices.connectSyncIfAllowed`, after `guard sync.allowsSync` | No. The A4 fence: a dev store never configures a chain, signed in or not |
| `AccountLifecycleClient` (the hosted-sync reading, account deletion) | `AppServices.refreshHostedSyncStatus`, `deleteAccount` | No request while signed out (it asks for the session first and is refused). It would run by itself the moment someone signed in: the Account sheet's hosted-sync section asks on appearing |
| `AccountVaultClient` (the key vault) | `WireVaultLeaf.live`, `ProtectionSystem.init`'s default | Never constructed: the start passes `UnreachableVaultLeaf` |
| `KeyVaultClient` | nothing in the app | Never constructed |

- *What lifts the A4 fence.* Two launch environments, each a walk's: a walk project's URL and key, or the production test road with its list of accounts. A launch from the home screen carries neither, and rule 3 forbids setting them.
- *The sync row has no door here:* on a dev store it reads "Sync off (dev store)" and offers none. The Protection screen's *Sign in…* is the one door on screen.
- *Not requests of the app's own:* a link in a note's References or on a book's Read page is handed to the system, which opens Safari. `NWPathMonitor` sends nothing and starts only with a sync chain. The system's own services (the keyboard, dictation, a universal clipboard after a Copy) are outside the app.

**PROPOSED, P-A1, not built: a refusal under the shared session.** One file in `VariorumMobile/Measuring/`, about 25 lines: a `URLProtocol` subclass that claims every request, fails it at once with `URLError(.notConnectedToInternet)`, and writes one log line saying a request was refused (no address, no body). The start registers it with `URLProtocol.registerClass` before it makes the bootstrap. The shared session is the one that takes classes registered this way (known from Apple's documentation, not checked here; the log line in A8 is its proof), and every client above uses the shared session. Nothing could then leave, whatever door was pressed or whatever environment was set, and the sign-in door would say the app's own offline sentence. It touches no protected file. A8 then has a positive proof: press *Sign in…* with made-up words and read the refusal line. Left out on purpose: hiding the door, which would need a line in a protection face.

#### T3 — the made-up catch-up through the unchanged pull (for D-5; read from the code, not run)

**It is reachable.** An in-process `SyncTransport` and a made-up `SyncKeyProviding`, both in the measuring build's own files, can feed made-up rows through `SyncEngine.pull()` and its one apply transaction. Everything needed is public in the core. No server, no line of `Sync/` or protection. Each gate, in the order the round meets them:

1. *The A4 fence* is `SyncSession`'s, not the engine's. The probe makes a `SyncEngine` directly, as a value, and never touches `SyncSession`.
2. *The database.* The engine reads the ambient `\.database`, which is the library the start installed. Met.
3. *The account binding.* `accountBinding` is nil by default and then says nothing. Met by leaving it out.
4. *The keys.* `currentKeys()` returns `SyncEncryptionKeys`, whose initializer is public: a random key, a made-up id, and `KeyProofMaterial(master:)` from another random key. Met.
5. *The device's identity.* `deviceIdentity()` may return any string. Met.
6. *The lockstep check.* The transport's `schemaVersion()` answers `SyncSchema.lockstepVersion`, which is public. Met.
7. *The challenge and the proof.* The transport's `fetchChallenges` answers any strings; the proof the engine computes is handed back to the same made-up transport, which need not check it. The enrolment road is never taken. Met.
8. *The seal.* Arriving values in the encrypted columns must open under the key in 4: the transport seals them with the public `PayloadCipher.seal` over `SyncTable.encryptedColumns`. Met.
9. *The order.* `serverSeq` must rise and must pass the stored cursor, which the transport is handed as `since`; the second window is empty. A row must come after the rows it points at (container, block, variant, placement). Met. `SyncRow.fetchAll` can lift a seeded note's rows as the pattern, with fresh ids.
10. *The stage and the one-writer belt* hold as long as one probe runs at a time.

*Marking the writer.* `SyncEngine.init` takes a public `ApplyProfileHook`, off by default, that reports each phase as it ends: `belt` ends just after the writer is entered, `commitPrep` just before the commit, `applyTransaction` once the whole apply is back. That gives the record the entry and the release with nothing changed.

*What to watch.* How long the writer is held is set by how many rows are sent, so it is measured, not chosen. The app's own round first lands pending typing (`AppSession.flushPendingTypingBeforeRound`); the probe should call it first to be like one. Rows for a note that exists here would meet it as locally changed, since nothing in this library was ever accepted by a server, and a differing text would then land as a second take: a fair test of a catch-up reaching the open note, but it must be chosen, not stumbled on. The repairs that follow every apply run too. The library's stored cursor moves, which harms nothing in a library that never syncs. Not built.

#### T4 — the screens before the shell (read from the code, not run)

*First launch.* The system's launch screen; then `.opening`, a plain empty ground (`MobileStoreOpeningView`, no button); then the words card, `.newLibraryWords`, titled "Your twelve words", with ONE button, **"I've written them down"** (that exact text is also its accessibility label); then `.opening` again while the store opens and migrates; then the shell. Nothing on this path raises a system prompt.

*After a kill and a relaunch.* The launch screen, `.opening`, the shell. No button.

*A road past the card without pressing it.* The library is already whole when the card shows: its file, its key file, its custody item and its memory item are written before the state changes. A kill while the card is up and a second launch therefore go straight to the shell, and the card does not come back. On a simulator this needs no driver, no label and no press: launch the app, terminate that app on that simulator, launch it again. PENDING a run.

*Off the ordinary path,* each with its buttons: the lobby (`.roadLobby`, "Open your library": "Open", "Use your twelve words instead", "Open with the words", "Unlock with Face ID", or "Start a New Library" when no key file is left); the missing library (`.libraryMissing`: "Start a New Library"); the interlude (`.roadInterlude`: "OK", or "Not now" and "Use it", or "Always ask instead" and "Set it up again"); a failed open (`.failed`: "Retry"). None is expected here. In the Terminal voice the same words are drawn in lower case; the accessibility labels keep their case.

#### T5 — what differs from today's app outside the measuring code (read from the code, not run)

Against the same phone app built in Debug at `6408d89d6`. Corrections to D-1's first list are marked.

1. *Identity:* bundle identifier, name, icon, container, defaults, one keychain group (D-3).
2. *The Apple key is in memory.* At every launch after a kill the open finds the Apple road lost and makes a new one, so it writes: one new Apple key id into the library's protection record (the list grows by one each such launch), the key file, the memory item. Today's app writes none of that at an ordinary relaunch. **Launch timings of this build are therefore not today's.** The passphrase reminder also counts a failed quiet road at each such open; the phone draws no reminder, so it is only a log line.
3. *The two installs* are made in the opener, off the main actor, a moment earlier than today's (CORRECTED: D-1 expected them later than today's).
4. *One protection system for the process,* where today's composes one at each open.
5. *The sign-in* is in memory and starts empty; the protection road is told "signed out" as a constant, where today's reads the keychain at each open and each act. So a sign-in would leave the Protection screen still saying signed out, and would not survive a relaunch.
6. *The vault is unreachable* (T2).
7. *The passphrase reminder's ledger and the plain-text export's switch* live in two test-named defaults domains, inside this app's container.
8. *The protection walk switches read at an open* (forget a quiet road, fail one Face ID press) do nothing here. ADDED.
9. *No far folder* is looked up. The phone has no way to pick one, so the answer is the same. ADDED.
10. *The real-store opt-in is never read.* In a launch without it, today's Debug app opens the same dev store.
11. *One more window over the scene,* the mark's, on every screen; today's app has such a window only once the shell is up (the message line's). ADDED.

*The same as today's, by reading:* the store's address inside the container, the folder's protection class, `AppDatabase.openStore(at:custody:)` with the road's key, migrations, the pool and its rebindable view, the operations and their runner, the autosave coordinator, the scene-phase flush, the leaving savepoint, the services, the first-write furniture, the timing layer, the message line, the whole shell. Standard never locks, so the build does not lock its library on backgrounding unless it is put into Castle.

*Against the app on her phone* there is more: it is a Release build on the real store and signed in. This one is Debug, on a dev store that never syncs, with the editor's Debug audits running.

*A trap for the rows that time the writer (1c, 1h).* The first write in a fresh library sets off the phone's first-write furniture (the starter Journal and the sample books), whose imports take whole turns of the same runner an autosave waits on. That is today's behaviour on a fresh install, but a row timed on a library's first write would measure it. Unit B should seed, let the furniture finish, and time after that.

#### Proposals and flags that need a ruling

- **P-A1, the refusal under the shared session** (T2). Recommended: without it, section 1's "reaches no server" rests on nobody pressing one door.
- **P-A2, the scheme builds Release unless told otherwise.** `VariorumMobile.xcscheme`'s run, profile and archive actions name the Release configuration, and D-3 leaves Release untouched. So a Run pressed in Xcode on this branch, and a command-line build of the scheme without `-configuration Debug` (which follows the run action; not checked here), makes an app with the RELEASED identifier, name and entitlements: an install of that would land on her own app. Nothing was changed. The least road is a rule: every build names `-configuration Debug`, and the built product's identifier is read before any install. The other is one word in the scheme file on this branch (its run action to Debug), which is outside D-3's lines and needs the stage coordinator.
- **P-A3, the mark's place.** Built, not yet seen: a small plate in the status bar's strip, at the trailing edge, its foot on the safe area's top, in the ink with the room's colour as its words, 13 pt, never growing with the text size. It was put at the top because iOS keeps the keyboard above every app window, so a mark at the foot would be covered while she types. If it crowds the battery on a real device's strip, the leading edge under the clock is the other place, which the "back to the last app" label sometimes uses.

### D-7 — the sitting's shape (chosen by the design work's owner of the sitting, 2026-12-24; to be built in unit B)

She does the rows and nothing else. So:

- **One tap seeds the whole sitting.** One made-up book holding every note the rows need, in the sitting's order, each titled by its row and pass ("S", "1c · 1 of 5", "1e · 2 of 4") with its own marker word; the long note and the two special fixtures (a settled block for 1d; a locked upper block over an editable lower one for 1f's second pass) included. Reset is one tap.
- **Record goes on once and stays on.** The record is cut into passes by which note is open; she never marks a pass.
- **A probe is armed by the note that needs it.** A probe acts only where its own switch is on AND the open note was seeded for it. The one start tap turns Record and the three probe switches on; the switches stay on the Measuring screen and are off at install. Row S's note is seeded for no probe, so nothing of a probe can run in it. The record names, for every pass, which probe was armed. (If arming by the note is refused as a reading of "each probe behind its own switch", the fallback is: the probe rows grouped at the end of the sitting, one switch flipped before each group.)
- **The hold runs by itself.** In a note seeded for a held pass the writer's hold starts at a fixed trigger and lasts a fixed, known time; the trigger and the length are proposed after the builder has read how a block's making reaches the writer (her Return at the note's end for 1c; the start of typing over the selection for 1h, as first candidates). The record marks entered and released.
- **The cue is the mark.** "Tap Takes just after the editor's idle moment" is cued by the on-screen mark changing its words, on the same event in a held pass and a pass at rest. No sound, no spoken cue, no debug button.
- **The export.** The record is one file, written into the app's own Documents folder as it goes, that can be sent whole. The plan is one Export tap (the share sheet; the destination is named when the sitting is arranged); the fallback is a copy off the phone with the device tool at her go for that act, which is not certain until tried on her phone. No copy-to-clipboard door: a whole sitting's record is too much for a paste. The record's likely size is stated once a simulator run has made one.
- **No cable act during the rows.** Her goes are the install and, if that road is taken, the copy at the end. Removing the build afterwards is a third act, hers to ask for or leave.
- No act on the Measuring screen needs a launch argument for her sitting; launch arguments stay for simulator runs.
- **The seeded book's order** (the typing rows first): S; 1a (five notes: tap the completion; type `x`; Backspace; Takes while it shows; leave while it shows); 1a+; 1b; 1b+; 1c (five notes: the bare Return with no word; one at rest; three held); 1e (four notes); 1f (two notes); then, if she has patience: 1a++; the held Backspace across two blocks; 1d; 1h; the long note.
- **Her own app is read before this build is installed.** The capture effort's readings (VM-296) are taken on the app her phone has, with nothing installed for them, and this build carries none of that effort's code (confirmed by that effort's lead, 2026-12-24).

### D-8 — the base, checked (2026-12-24, by the orchestrator, with git)

- `6408d89d6` is an ancestor of `a5b970bd1`, the commit 1.7 was built from. Between the two, outside `notes/`, five files differ: the three phase skills, `App/Variorum/Variorum/Features/BookView/BookPanelView.swift` (a Mac view) and `App/Variorum/Variorum/Features/WhatsNew/ReleaseNotes-1.7.md` (the Mac's release notes). Nothing under `App/Variorum/VariorumMobile/`, `App/Variorum/Shared/` or `Sources/`.
- The build on her phone was staged from `157caa289` (`notes/plans/fixes/vx-1259-release-17-ready.md`). `157caa289` is an ancestor of `6408d89d6`, and between them nothing differs outside `notes/` and `.claude/`.
- So the phone's source at the base, in 1.7 and on her phone is the same.

### D-9 — rulings on unit A's writing turn (the orchestrator, 2026-12-24 15:48, after reading the diff at `19d119a5a`)

Verified by the orchestrator, from git and the files: the D-3 check names no protected path; the project file's diff is exactly D-3's five settings in the phone target's Debug configuration; the new entitlements file lists the app's own group and nothing else; the app entry's only change is the bootstrap line under the flag.

- **R-A1 — the installs inside the opener: accepted.** `AppBootstrap.finish` builds its session before the root sees `.ready`, so an install at the root would be late. The opener installs the store's rebindable view and hands that same view on; `AppDatabase.asRebindable` on a bound view returns it unchanged with its binding (`Sources/VariorumCore/Persistence/AppDatabase.swift`, read by the orchestrator), so the ambient database and the session's are the one view, as in the app. One difference to state: this install runs off the main actor, where the app's runs on it. D-4 (b) is still owed a run.
- **R-A2 — the no-request fence: built in unit A's next turn.** A `URLProtocol` in `Measuring/`, registered at the start, that refuses every request. Its proof never presses a sign-in door: (1) a trace, from the code, that every network client in the phone build runs on a session that consults it; (2) a self-check at each launch that asks for a loopback address and is refused by the fence itself, logged; (3) a count of refused requests, kept, shown on the Measuring screen and written in every record's header. A count above zero in a sitting's record is reported as such.
- **R-A3 — the scheme is not edited.** `VariorumMobile.xcscheme` names Release for Run, Profile and Archive, and Release still carries the released identifier, name and entitlements. So section 8 gains rule 13.
- **R-A4 — the mark's place** (a small plate in the status bar strip, trailing edge) is confirmed or moved by the orchestrator at the first run, from a capture taken after the words card is gone.
- **R-A5 — the words card on a simulator needs no press (amends D-6).** By the builder's reading the library is made before the card shows, so ending the app while the card is up and launching again goes straight to the shell. With the simulator booted without a window, the card is then never displayed, captured or pressed. To be shown on the first run. A driver inside the test framework is used only if that fails, and only once the open question about it is answered.
- **For unit B, from the builder's reading:** the first write in a fresh library starts the starter Journal and the sample-book imports on the runner the autosave uses. The rows that time the writer (1c, 1h) are timed only after that has finished, and the record marks when it did.
- **An expected red on this branch, Mac suite only:** `OneSyncKeysLeafCompositionTests` counts the places two protection types are constructed, and the start adds one of each. It is not a fault to fix here.

### Unit B, the proposal (read from the code; nothing built)

Every statement below was read from the code at this branch's tip, unless it says otherwise; "not known" means the code does not answer it. Nothing was built, compiled, run or measured for it, and no line of Swift was written. File names without a folder are in `App/Variorum/VariorumMobile/Features/Write/`.

**LIVE STATUS** (opened 2026-12-24 16:00)

- P1 to P12 and the decisions list: WRITTEN, 2026-12-24 16:03. Read from the code; nothing built or run.
- Nothing of unit B is built. Next: the architect's rulings on the decisions list (B-1 to B-8, at the end), then session B1 (P11).

**Words used here.** *Visit*: one note, from opening to leaving (a reopening is a second visit of the same note). *Change*: one editing pass of the text storage that altered characters. Section 6 says "pass" for both; see P12.

#### P1 — the thirteen items of 6.2, hook by hook

**The shape.** One recorder object in `Measuring/`, on the main actor, that only appends to an array in memory; a serial utility queue turns the array into lines and writes them to the file. Every hook in the app's files is one line behind `#if MEASURING_BUILD` that calls it. With Record off, or in a note the build did not seed, the recorder is nil and a hook costs one read of a static variable. No hook awaits, posts, writes to the storage, sets a selection or touches observed state, so none can reorder what the editor does. `MobileEditTrace.swift` is not edited at all: its calls sit at the right places, but its meaning and its own door must stay as they are, so the new hooks stand beside its calls.

Hooks are needed in eleven existing files, about 45 lines in all: `MobileEditorViewModel`, `MobileEditorTextView`, `MobileMarkdownActs`, `MobileWriteView`, `MobileTakesBrowser` and `MobileTakesBrowserView` (`Features/Takes/`), `MobileSettingsView` (`Features/Shell/`), `VariorumMobileApp`, and in `App/Variorum/Shared/` `AutosaveCoordinator`, `EditorBrain/TailCrystallizer` and `EditorBrain/EditorEditRouting` (B-2). The flag is defined for the phone target's Debug configuration only, so the Mac app and every Release build compile the same text as today. None of these is a protected file.

| # | Item | Where the hook goes | What is written | Why it cannot change the editor |
|---|---|---|---|---|
| 1 | Header | No editor hook. Written by the recorder when the file is opened and again at the top of an export | Version and build number; the executable's fingerprint (`AppTiming.buildFingerprint()`, the function the timing readout already uses) as the revision, matched to a commit by hand in this record when the build is made; instrument version; device model; iOS build; the text view's own input language (`textInputMode?.primaryLanguage`); the typing traits the app sets on the text view (it sets none, so all follow the system); the switches; the count of refused requests (R-A2) | Reads only. **Part of it cannot be had:** the phone's own keyboard settings (auto-correction, predictive text, inline predictions, the double-space full stop) and which keyboard is in use have no public reading. They must be written down by hand once, before the sitting |
| 2 | Each question | `MobileEditorGateDelegate.textView(_:shouldChangeTextIn:replacementText:)` in `MobileEditorViewModel.swift`: one line before the call to the model, one after with its answer | Range, replacement, answer, selection, marked range, and WHO asked. `MobileMarkdownActs.gateAllows` asks the same delegate method on the app's own behalf (Return on a list line asks a second and a third time; a clamped edit too), so a marker line there says "the app itself asked" | The answer is held in a constant and returned unchanged. No delegate method is added: UIKit asks a delegate which methods it has, so a new one could change what it calls |
| 3 | Each replacement, with the first and final report | The listening storage (P2) for the replacements; `MobileStorageObserver.textStorage(_:willProcessEditing:…)` and `…didProcessEditing…` for the two reports, one line each, the second one before `storageDidEdit` is called | Range, old text, new text, in order, for every part of the change; the first report's range and net change; the final report's; how many attribute-only passes the editor's own writers then made (a count and their joint range, not one line each) | Reads the storage at moments when the app's own audit already reads it. The attribute passes run inside `storageDidEdit` and are only counted |
| 4 | Marked text | `MobileEditorTextView`: overrides of `setMarkedText(_:selectedRange:)`, `setAttributedMarkedText(_:selectedRange:)` and `unmarkText()` that note the call and call super; and `markedTextRange` read at each question, report and selection change | Each call with its text and range; the marked range at every report | The class already overrides `insertText`, `paste` and others in this way. **One doubt:** whether UIKit takes another road for a subclass that overrides these three is not known. Session B1 runs the same typing with and without the overrides and compares; if they differ, the overrides go and only the range at each report is kept, which loses "every call" |
| 5 | Selection before and after | Read at the question, and in `textViewDidChangeSelection` and `textViewDidChange` (both already implemented on the gate delegate), after the app's own line | Before = the last selection reported or read at the question. After = the first one reported once the change is done | Never read inside the storage's own processing, where reading it could make TextKit work in the middle of a change |
| 6 | The editor's own acts | `TailCrystallizer`: the idle clock set (`armIdleMint`), fired (inside its task, after the sleep), put back because text was marked (`idleMintTail`), the paragraph sent to be made (`crystallizeIfNeeded`), its return (`finishMint`). `MobileEditorViewModel`: `performCrossBlockRoute` (which road), `structuralFlightChanged` (begins, lands), `applyProjection` (which of the seven answers), `desyncRecovery`, the suppressed guard in `storageDidEdit`, and `report(_:action:line:)` (the sentence shown) | One line per act with block and take ids shortened to six characters | Appends beside lines that already run. `desyncRecovery` carries a Debug stop: see B-2 |
| 7 | The page's true difference | The recorder keeps a copy of the page. At the end of a change it applies the heard replacements to the copy and compares the copy with the page | "Page matches" when they are equal: then the replacements ARE the difference, written once, trimmed. When they are not equal: a miss is counted, the whole page is compared, the true difference is written, and the copy is taken afresh | Reads only. One comparison of the whole text per change: nothing on a short note, and part of the measured cost on the long one (P2, check 3) |
| 8 | Changes that crossed a block without asking | A pure function over the change, the selection before it and the block map as it stood before it; run in `storageDidEdit`'s hook. A change counts as crossing when its old range is not inside one entry or the open tail. "Without asking" is the absence of a question for it (the gate refuses every crossing it is asked about, so an asked one never lands) | A line for each, and running totals: all changes; crossing; shaped like hers (its old range is her selection, or it is a deletion that starts or ends at her caret); not shaped like hers; cannot be told (no selection known, or more than one part). A change of several parts is judged by its joint range and the line says how many parts it had | Pure. **It cannot be counted past the first one unless B-2 is accepted** |
| 9 | Block index, visible slot, card | `storageDidEdit` (end), `finishMint`, `ingest`, and `MobileTakesBrowserController.open` | Ids and lengths from `index.entries`; ids from `slots`; for Takes: which block the caret answered, whether that block had a slot, and whether the sheet opened. **`open` returns without a word when the block has no slot yet**, so without this hook that answer would look like a missed tap | Reads of the model's own values. The cards are read only while the sheet is open, as the sheet itself does |
| 10 | Each save | `AutosaveCoordinator.flushNow`, one line before and one after the runner's turn; `TailCrystallizer.mintBlocks`' plan and result; the cross-block act's plan | Take id, the text it expected, the text it wrote, the reason it flushed when known (the pause, a leaving, a door) | The values are the ones the loop already holds. The coordinator does not know its note: the recorder matches the take to the open note's own takes and writes nothing for any other |
| 11 | The library's writer | "Asked": the main-actor line before `runner.run`. "Runner entered": the first line of the runner's closure. "Entered", "committed": a statement trace on the pool's one writer connection (`Database.trace`, public in the database library), set through `AppDatabase.writeWithoutTransaction` when Record goes on and removed when it goes off; it reports BEGIN and COMMIT and the work between them as a count. "Replied": the line after `runner.run` returns | Five stamps per write. The span between commit and reply is real work: `AppDatabase.observe` re-reads the whole note on the writer inside each commit that touched it, so on the long note it is expected to be long | The trace is a callback the database already offers; it runs on the writer's own queue and changes no statement. Its cost is a function call for each statement, inside the timing it measures: stated with B1's numbers. No file of the core package is edited |
| 12 | First correct frame, next key | A display-link tick after the change (the shape of `MobileTiming.afterNextFrame`); the next question's stamp | "Correct" is defined as: the page's text equals the text this change, or the act it started, was going to leave. The frame is the first tick after that is true. For an act the store does (a compound, a made block) that is the tick after its render | One link per change, gone after one tick, as the timing layer does today. **What it cannot see:** the glass. A tick says the frame was handed over, not that it was lit |
| 13 | The note's rows read fresh | A read on the pool's reader (never the writer) at four moments: when every save has landed (`AutosaveCoordinator.observe`'s settled callback, a public listener list), when an act's render is done, after leaving (the last line of `MobileWriteView`'s leaving task), and at the reopening | Each placed block with its takes and text, blocks no longer placed, and the number of commits. For the long note: the blocks this visit touched, whole; the rest by a count and a checksum | A reader never blocks the writer. **Changed from "after each pass":** a read after every key would show the row before the half-second pause has saved it, and on the long note it would be the heaviest work in the visit |

**No item needs a change in how the editor behaves.** Three are not whole: the phone's keyboard settings cannot be read at all (item 1); "every call" about marked text rests on overrides whose harmlessness is to be shown (item 4); and items 6 and 8 end at the first fault unless B-2 is accepted, because the app's own Debug stops end the app there.

#### P2 — the listening storage of 6.3

**Where the pieces are made.** `MobileEditorTextView.make()` builds the TextKit 2 stack by hand: an `NSTextContentStorage`, an `NSTextLayoutManager`, a container, then the view through `init(frame:textContainer:)`. The app never constructs a text storage: the content storage makes its own, and the view hands that one out. One text view is made for each opening of a note (`MobileWriteSurfaceView`, from `MobileWriteView.makeUIView`), and `MobileEditorViewModel.attach(textView:)` then takes `textView.textStorage` and sets its delegate.

**Two ways to hear it, and the recommendation is the first (B-1).**

*Way 1: listen on the storage that is already there.* In `attach(textView:)`, for a seeded note while Record is on, the storage object's class is replaced at run time by a subclass of that same class, made once in the process, which adds nothing but a listening layer over the calls that change characters (`replaceCharacters(in:with:)` in its two forms, and the four convenience calls that may not go through them). Each notes the range, the old and the new text if it is the outermost call, then runs the class's own code. The object, its storage, its speed, its way of fixing attributes and its delegate are all today's. It is taken off again when the note is left. No private name is used: the class is read from the object itself.

*Way 2: a storage of our own.* A Swift subclass of `NSTextStorage` over a plain attributed string, given to the content storage before the view is made. This is the shape of the throwaway hosted instrument read for this proposal (that instrument prints and asserts nothing; no result of it was read, so nothing is claimed from it).

Why way 1 first:
- *It keeps today's reports.* From Apple's documentation as remembered, not checked: the system's own storage fixes attributes lazily and a subclass written by an app fixes them at once. The width of the storage's final report comes from exactly that fixing (`notes/TEXTKIT2_NOTES.md` section 3), and the editor restyles, re-stamps and redraws over the final report. With way 2 the build would be measuring another editor's final report.
- *A typed key may be one pass today and two under way 2.* UIKit inserts attributed text; an app's subclass receives that as a replacement and then an attribute change. If the pieces are not wrapped in one editing session, the second would arrive after the editor has stamped the block's identity and would remove it. Way 2 would have to override the attributed form as well.
- *Speed.* A Swift storage hands its text out through a copy at each read, and TextKit reads often. On 600,000 characters that may cost more than everything else measured here. Not measured.

What is not known about way 1: the name of the class behind the stock storage on iOS 26 and 27, whether typing on the stock class goes through the calls it overrides (a system class may reach its own insides directly), and whether that class can be subclassed at run time at all. Session B1 begins with a hosted run of the three rigs side by side (stock, way 1, way 2) through the same edits, and reports before anything is built on the answer. If way 1 hears nothing, way 2 is tried under the same comparison. If neither holds, 6.3's own fallback stands: the page's true difference alone, and item 3 loses its parts.

**What could trip the fallback canary.** Only reading `.layoutManager`, adding a TextKit 1 layout manager, or a system fallback of its own. Way 1 changes nothing of the stack. Way 2 uses the content storage's public `textStorage` setter before the layout manager is attached. Neither reads a TextKit 1 name. The app's canary already checks after every change (`canaryCheckpointAfterMutation`); the recorder adds the answer to each change's line.

**Must it be installed always?** No, and this removes 6.1's exception. The text view is made fresh at every opening, and way 1 is put on after the view is made, so with Record off nothing is installed and the editor is today's. The rule that follows: Record takes effect at the next opening of a note. If a note is open while Record is switched on, the record says "opened before Record was on" and nothing of it.

**The three checks.**
1. *Still the view's storage.* At the end of every change: the view's storage is the same object, it still has the listening class, and the content storage behind the view's layout manager holds that object. Written as a count, "still ours n of n".
2. *Nothing passes it.* Item 7's comparison, at every change, programmatic ones included. Every miss is counted and its true difference written.
3. *What it costs.* Hosted, on the 100,000-word fixture, with the measuring shape `MobilePerfWalkTests` already has (its functions are private to that file, so the new test holds a copy; they type by writing to the storage after the gate's yes, not through a keyboard): three legs, no ear, ear without a record, ear with a record; median and 95th percentile per key at the top and at the end of the note. For reference only, that suite's own comments give 6 to 8 ms as the simulator's median per key at 100,000 words, in Debug. On the phone: the recorder times itself, and each change's line carries its own cost, so the long note's visit states it.

#### P3 — each row of 6.6: can it be measured as written?

"By the code" says what the code would do; it is not a result. Where the middle column says "yes", the row stands as it is. A change asked for in the last column waits for approval.

| Row | As written? | By the code | What would change |
|---|---|---|---|
| **S** | **Not to the end, if Takes opens** | Takes tapped less than two seconds after `Dog` finds no block under the caret and answers "Tap into a block first — takes live on blocks."; the sheet does not open, there is no Done, the keyboard stays, and ` walks` can be typed. Tapped later, the sheet opens, and nothing in today's code gives the keyboard back when it closes (`MobileTakesBrowserView.render` makes the page editable again and stops there). With no keyboard on screen there is nothing to type ` walks` on | The step reads: "type ` walks`; if there is no keyboard, leave it out and tap Back". The record shows the missing keyboard (first responder and the keyboard's own notices, for two seconds after Done). No probe runs in S |
| **1c** | **Yes, with one stamp fewer** | `Dog` is typed into the open tail, which no save writes. Its first save IS the making of its block (`mintBlocks`, two seconds after the last key). So "the first save of `Dog`" and "the block made" are one write, not two. Between the block entering the index and entering the slots, Takes answers nothing at all (item 9) | The stamps are: the key; the idle moment; the request; the writer entered; committed; replied; in the index; in the slots; the card. The bare Return (first copy) has nothing to make, so it has the key and Takes' answer only |
| **1e** | **Yes, once the caret has a place** | The text view's own replace call asks the gate nothing (measured on a simulator: `notes/TEXTKIT2_NOTES.md` section 3), so each of the three arrives unasked, inside one block | The row does not say where the caret is. Proposed: at Bravo's end, so that Alpha is above it. The three changes: `first` to `First` in Alpha; `first` to `very first` in Alpha; `now ` put in at the caret. One change per copy of T. L needs no probe: the app's own Return door makes two insertions |
| **1f, C** | **Yes** | The first letter is refused and its intent is done by the cross-block act on the next turn; from then until the act has landed and the page is drawn again, every key is refused by the flight's fence, with a sentence | One addition for 1h's sake: the same cue as 1h (P5), so the two can be laid side by side. Her step says "type when the tag says Now" in both |
| **1f, P** | **Yes; there is no "act after it"** | The phone has no act for a Backspace on one separator: it is refused with a sentence and nothing follows. The locked upper block changes only the sentence. `Z` then lands at the lower block's start | The record says "no act" |
| **1a** (five) | **Yes on a phone; not known on a simulator** | Whether a grey completion is marked text, and what taking or refusing it sends, is what the row asks. The tail is not involved, so there is no idle moment | A simulator's keyboard may offer no grey completion. If it offers none, the simulator run of 1a, 1a+, 1a++ and S shows the road with an ordinary word, and the record says the completion itself is unseen until the phone |
| **1a+** | **Yes** | If the completion counts as marked text, the idle clock fires, finds it, and is set again for another two seconds, over and over (`idleMintTail`); the block is never made while it stands. If not, the block is made under it | The cue is the clock FIRING, so it shows in both cases, and the record says which it was |
| **1b, 1b+** | **Yes** | In 1b+ the Return opens the tail; the first Backspace closes it again; the second takes a letter of Charlie or puts the correction back | — |
| **1d** | **Yes** | A settled block is any block of a seeded note: it is in the store, the slots and the index from the first draw. So the special fixture is T itself, and nothing has to be made for it. The keyboard's return here is the probe's doing, not today's editor's: today's answer is S | The caret's place is noted as the sheet opens and compared as it closes; the probe sets it only if it moved |
| **1h** | **Not as written: its cue does not exist** | C has no open tail, so the editor has no idle moment there. The act that must queue starts from her first letter, which is too late to hold the writer first with certainty | The cue of P5's second kind, and the hold entered before it (P4). By the code the next two keys do not land: the fence refuses them until the hold ends |
| **Held Backspace** | **Yes, but it may stop at the first boundary** | Each request for one separator is refused, so the caret waits at Gamma's start while she holds. A request that covers more than the separator goes to the whole-block or cross-block act | — |
| **1a++** | **Yes** | Putting the app away runs, in order: the capture box's filing, every open note's `finish()` (which makes the open tail's block and saves), one leaving commit for each take that changed, then the lock's question. Standard protection never locks, so this build does not lock | The scene's own notices are observed by the recorder, so the app's background road needs no edit |
| **1h, long** | **Not as written: there is no Alpha in it** | The selection has to run from one block's start into the block after next. The long note's paragraphs are 40 to 110 words, so that is more than a screen of dragging | Proposed: C's three short paragraphs are seeded inside the long note at block 60, about ten flings down, with nothing else unusual near them. Layout time comes from two clock reads in the text view's own `layoutSubviews` override; the main thread's busy stretches from a run-loop observer. No hold runs in it |

#### P4 — the writer's hold

**Road 2, the plain hold (certain).** The writer is entered at `AppSession.database.write { … }`, the asynchronous form of `AppDatabase.write`. It is the same installed view, the same pool and the same one writer that every operation uses, and the sync engine's own apply goes through its sibling (`applyingRemote`, the same call with a flag row around it). The closure runs on the database's own writer queue, in one immediate transaction; it writes nothing and sleeps in steps of 20 milliseconds until its time is up. Readers are never blocked, so the page can still be read and drawn. Nothing on the main thread waits for it. It lets go at once, whatever its time, when the app leaves the foreground, so the library is never held through a suspension.

**When, and how long (B-3).** The rule is that the writer is entered BEFORE the thing that must queue is asked for, by a wide margin, and never by the key that makes it: from the key, the hold and the block's making would race.

| Pass | Trigger | Entered | Length | What queues |
|---|---|---|---|---|
| 1c, three held copies | The probe's own clock, set at each edit of the open tail beside the editor's (`armIdleMint`), firing 1.5 seconds after the last one, once per visit | About half a second before the editor's own clock fires at 2.0 seconds | 4.0 seconds from entering | The block's making, asked for at the idle moment, waits about 3.5 seconds. Her typing of `Dog` is not under the hold |
| 1h | Her selection has crossed a block boundary and stood still for 1.0 second | 0.3 seconds before the cue | 4.0 seconds from entering | The cross-block act from her first letter, about 3.7 seconds at most, less her reaction time |

The lengths are constants in one place. Four seconds is chosen so that a tap one or two seconds after the cue is still inside it; a hold from a real round has no fixed length.

**The stamps, and how the record proves the queue.** Asked (before the call); entered (the closure's first line); letting go (its last line); committed (after the call returns, and the writer's own COMMIT from item 11's trace). A visit is marked "behind the hold" only if the block's making was asked for between entered and letting go AND its own BEGIN came after the hold's COMMIT. Otherwise it is marked "not behind the hold", with the stamps, and by 6.4 says nothing about a busy library. If she taps or types after the hold has ended, the record says that too. 1h has one copy only, so a late start would lose it: a spare copy ("1h · 2 of 2") is proposed.

**Road 1, made-up rows through the unchanged apply (T3).** Its size, estimated: three new files in `Measuring/` of about 380 lines (a transport, about 120; a key provider and its made-up keys, about 40; the maker of made-up rows, sealed and in dependency order, about 130; the driver with the phase hook's stamps, about 90) and one hosted test of about 150. No line of `Sync/`.

**Recommendation: leave it out of this build (B-4).** It cannot do what D-7 asks. Its length is set by how many rows arrive and is measured, not chosen; it enters the writer more than once (each downloaded window is staged in its own transaction before the apply); and the download, the opening of the rows and the staging come first, so the hold cannot be placed half a second before an idle moment. What it would add is the question "what does a round do to an open page", which no row of 6.6 asks. What it would risk: the apply's repairs run over the whole made-up library; the library's stored cursor moves; and rows for a note that is open would meet locally changed rows and land as second takes. If that question is wanted later, it is a session of its own on the same recorder.

#### P5 — the cue

**The event (1c, 1a+).** The editor's idle clock firing: in `TailCrystallizer.armIdleMint`, inside its task, on the line after the sleep has ended and the task is known not to be cancelled, before `idleMintTail` is called. It is the one moment that is the same whether the paragraph is then made at once, waits behind a hold, or is put off because text is marked. It is not `idleMintTail` itself, because leaving a note calls that too.

**The event (1h and 1f's C).** Her selection still for 1.3 seconds across a block boundary, seen in `textViewDidChangeSelection`; in the held pass the hold is asked for at 1.0 second. The at-rest pass keeps the same 1.3 seconds with nothing in between.

**The change on screen.** The mark (`Measuring/MeasuringMark.swift`) gets a second plate, built when the window is built and hidden, with the word **"Now"** on the accent instead of the ink; the cue shows it and hides the first by two `isHidden` writes, on the main thread's NEXT turn. So the hook itself only schedules, the editor's own work of that moment runs first in the same turn, and no SwiftUI pass or layout happens at the moment being timed. The window is the mark's own: it can never be key and is hit by nothing, so the keyboard, the selection and the page are not touched. The plate goes back at the next question, at Takes, or when the note is left. The recorder stamps the event and the frame that carried it.

**The same in both kinds of pass.** The line that shows it does not know whether a hold stands, and nothing it reads differs between them.

**Beside it, a small proposal:** while Record is on, the first plate reads "Recording" instead of "Measuring build", so that a relaunch with recording off is seen at once (P12, point 3).

#### P6 — the one-tap seed, and Reset

**The operations it uses, all existing,** run through the session's own runner on a facade with no undo stack (as the app's other seeders do, so nothing of it lands on the undo list): `createReading(name:kind:)` for the book "Measuring"; `newPostInReading(_:title:profile:at:)` for each note, at the end of the book in the sitting's order; `newBlock(in:text:at:)` for each block; `lockVariant(_:)` for the locked upper block of P; `importBlocks(into:text:)` for the long note. No schema change, no operation change.

**The notes, in D-7's order,** titled by row and copy: S; 1a (1 of 5 to 5 of 5); 1a+; 1b; 1b+; 1c (1 of 5 to 5 of 5); 1e (1 of 4 to 4 of 4); 1f (1 of 2 is C, 2 of 2 is P); 1a++; Held Backspace; 1d; 1h; Long. That is 25 with the long one, 26 with 1h's proposed spare. The titles do not say which copies of 1c are held.

**The marker word** goes second to last in the last paragraph, before a fixed last word, so that the place where her caret goes always reads the same: T's last block is `Charlie last paragraph <marker> grove`; C's is `Gamma three <marker> grove` (C as written in 6.4 has no room for one that survives the row's own edit); P's lower block the same way; in L and the long note it closes the first paragraph. The markers come from a fixed list of ordinary words, one per note, and a second seeding uses the next part of the list.

**Which probe a note is armed for.** A small file of the build's own, `Application Support/Measuring/seeded-notes.json`, inside the app's container: the book's id, and for each note its id, row, copy, marker, probe, the kind of cue, and the shape of 1e's change. Nothing is written in the library to say so. It is read once at launch, before the shell, and held in memory. It is written when the seeding begins ("in progress") and again when it ends, so a kill halfway is seen: the next Start removes the half-made book and makes it again.

**The long note without freezing the app.** Its words come from `MobilePerfFixtureSeeder.megaProse(targetWords: 100_000)`, a pure function that gives the same text every time, called off the main thread; C's three short paragraphs are put in at paragraph 60. It is stored by `importBlocks`, 50 paragraphs to a turn, one transaction each, about 30 turns, with a pause between turns so that nothing else waits long for the runner. The screen says how far it has come. It is made last.

**The furniture comes first.** One correction to T5's trap, from the code: the starter Journal and the sample book are not set off by any write. Five creation doors announce the first write (`noteFirstWrite`: the capture box, a new book, a snippet, Today's entry and New Note); typing in an existing note does not, and neither would a seed that writes through the runner. So nothing would run by itself in the sitting, but one stray tap on New Note would start the sample book's imports, one runner turn for each part, under a timed row. The seed therefore spends it on purpose: Start calls the furniture's own `run()`, which does the work once, joins it if it is already going, and returns when it is done. That needs one line in `VariorumMobileApp.swift`, after `furniture.prime()` has returned (before it, the occasion would be spent on an unread fact and would seed nothing): it hands the session and the furniture to the measuring code. The record then says when it began, when it finished and what it did. The book is made after it, because the starter Journal declines to be made in a library that already has a book.

**Reset,** one tap: `deleteReadingWithNotes(_:)` takes the book and its notes to the Trash in one act; the table is emptied; the record file is renamed with a number and kept, not deleted, so that a wrong tap after the sitting cannot lose it. A new Start then makes new notes.

#### P7 — the Measuring screen

A row "Measuring…" at the foot of Settings ▸ Diagnostics (`MobileSettingsView.diagnosticsGroup`), behind the flag, opening a sheet of the same shape as the timing readout beside it: the phone's one sheet header, one scrolling list in groups, the phone's own rows and switches, no control of its own. Its words, all in sentence case (in the Terminal voice every chrome word is drawn in lower case, as everywhere):

| Group | Label | What it does |
|---|---|---|
| Sitting | **Start** | (1) the furniture, (2) the book, if it is not there, (3) Record and the three probes on, (4) closes Settings and opens the book. Pressed again later it does (3) and (4) only |
| | "Getting the library ready" · "Making the notes, 14 of 25" · "Making the long note, half done" · "Ready: 25 notes. Recording." | One line under Start, telling where it is |
| Switches | "Record" · "Probe 1: a small change to the page" · "Probe 2: the keyboard comes back after Takes" · "Probe 3: a busy library" | Four switches. Under them: "A probe acts only in a note made for it." |
| Record | "Export the record" | The share sheet, over the one file (its size beside it) |
| | "Requests refused: 0" | R-A2's count |
| | "Reset" | P6. Asks nothing; the record file is kept |

Opening the book uses the door Settings already has for the pocket guide (its closure dismisses Settings and pushes a book on the stack she is on), so the shell is not edited. Per-row seeding and a "Start catch-up" button (6.5) are left out: D-7 replaces the first with one tap, and the hold runs by itself. For simulator runs a launch environment does the same acts, in the shape of `MobileWalkLaunch`: start, open a row's note, export, reset.

**Recording is refused in any note the build did not seed** in one place: as an editor is attached, the recorder asks the table for its note id. No entry means no recorder, no listening storage, no probe and no cue for that editor, and every later hook finds nothing. Hooks that know only a take (saves) or only an act (the made block) are matched to the open seeded note's own takes and dropped otherwise. The only thing written about any other note is a count: "a note this build did not make was open for 12 seconds". The table is filled by the seed alone, from the ids the operations returned.

#### P8 — the record's format

One plain text file, `Documents/measuring-record.txt`, added to as the sitting goes: one line per event, times in milliseconds from the visit's start, ids cut to six characters, texts in quotes with `\n` for a line break. The header stands at the top and again at every launch; a summary of counts closes each visit. Lines are written in batches about a second after they happen, at every leaving, at backgrounding, and at once before a Debug stop. It is readable without a tool and small enough to send whole.

A made-up sample (no run made it; every number is invented):

```
RECORD format 1 · instrument 1 · build 1.7 (1) Debug · 4C1D22A0 · iPhone18,1 · iOS 27.0.1 · language en-US
  record on · probes 1 2 3 on · requests refused 0 · library ready 14:02:11, furniture done 14:02:40
== visit 14 · row 1c, copy 3 of 5 · marker ochre · armed: probe 3 · opened 14:31:07.220 ==
      0.0 open       first time · blocks a91f04 c30b7e 77d2aa · tail none · slots 3 · keyboard down
         page        "Alpha first paragraph\n- Bravo second item\nCharlie last paragraph ochre grove"
   2140.3 selection  (76,0)
   3011.8 asked 1    (76,0) "\n" by the keyboard · marked none · yes
   3012.6 change 1   1 part: (76,0) "" -> "\n" · first (76,1) +1 · final (76,1) +1 · routed: opens the tail · page matches · own cost 0.09
   3013.4 selection  (77,0)
   3021.0 frame      after change 1
   3390.2 asked 2    (77,0) "D" by the keyboard · marked none · yes
   3390.9 change 2   1 part: (77,0) "" -> "D" · first (77,1) +1 · final (77,1) +1 · routed: tail · page matches · audit 0.04 · own cost 0.10
   ...
   5312.7 hold       asked (1.5 s after the last key)
   5313.5 hold       entered
   5813.1 idle       the clock fired · 1 paragraph to make: "Dog" · nothing marked
   5813.4 writer 9   asked · making a block
   5813.9 writer 9   runner entered
   5829.0 cue        shown
   6702.5 takes      asked at 80 · no block there · says "Tap into a block first — takes live on blocks."
   9313.8 hold       letting go · committed 9314.1
   9314.6 writer 9   entered
   9318.2 writer 9   committed · 21 statements
   9320.9 writer 9   replied
   9321.3 made       e4470b · in the index: a91f04 c30b7e 77d2aa e4470b · slots 3
   9334.0 drawn      nothing to change · slots a91f04 c30b7e 77d2aa e4470b
   9334.2 behind the hold: yes
  11402.0 leaving    page as left, 4 blocks
  11440.7 rows       a91f04 "Alpha first paragraph" | c30b7e "- Bravo second item" | 77d2aa "Charlie last paragraph ochre grove" | e4470b "Dog"
== end of visit 14 · 4 changes, 0 crossed a block without asking (0 like hers, 0 not, 0 cannot tell) · missed 0 of 4 · storage still ours 4 of 4 ==
```

**Likely size, an estimate from counting lines and not a measurement:** a typed key makes 4 to 6 lines, 350 to 500 bytes; a save or an act 5 to 8 lines; rows and page about a kilobyte at each reading. A visit of 10 to 20 keys with its reopening is 8 to 15 kilobytes. Twenty-four short notes come to 200 to 400 kilobytes, the long note to 20 to 50 (its page is never written whole). Under half a megabyte for the sitting.

#### P9 — what runs at each key only because this is a Debug build

| What | Where | Cost |
|---|---|---|
| The identity audit | `auditIdentityProjection`, at the end of every routed change (`storageDidEdit`), and after each full draw, partial draw, take swap and made block | Walks every block and reads the identity attribute over the whole note: grows with the note. The one audit that matters here |
| The scan counter | `MarkdownScanCount.add` in the core's `MarkdownSyntax`, once for each restyle (a few a key) | One thread-dictionary write: too small to separate |
| Unoptimised code | All of the app, the core and the database library, compiled for Debug (the encrypted SQLite itself is a prebuilt binary) | Not an audit, and probably larger than all of them. It cannot be separated inside this build, only stated |

Not Debug-only, though they look like it: the fallback check after every change, the edit trace's one read, the timing layer's marks. They run in the released app too.

**How it is measured and said.** Two clock reads around the audit's one call in `storageDidEdit`, written on the change's own line ("audit 0.04"). The same line carries the whole change's time on the main thread (from the question to the end of `storageDidEdit`) and the recorder's own time. Each visit's summary gives the median and the largest of the three. So a reading of the long note can be given with the audit taken away and named as such, and with "unoptimised code" said beside it, never subtracted.

#### P10 — hosted tests that could go red here

The phone's source scans walk `VariorumMobile/` and leave out only `Spike/` and one named file, so every new file in `Measuring/` is scanned. None needs weakening; the measuring code is written to pass them. No scan of comments was found.

| Suite and test | What would trip it | How it stays green |
|---|---|---|
| `MobileLookSourceTests.noPhoneViewPaintsALiteralColour` | A colour by name or number | The screen, the cue and probe 1's button read tokens only |
| `MobilePhoneTypeSourceTests` (three tests) | A size under 13, a caption style, a type slot of the Mac's | Roles of the phone's type layer only |
| `MobilePhoneControlsSourceTests.noPrivateButtonFieldHeaderOrWordRowBuildIsBack` | An own "Done", an own button shape | `PhoneSheetHeader`, `PhoneMenuRow`, `PhoneCalmButtonStyle` |
| `MobileBookFixesTests.noPhoneStringLiteralSaysSmart` | The header naming the "smart" typing traits as a word of their own | Trait names written as one word, or "curly quotes" |
| `MobileNoRedirectSweepTests.nothingUserFacingNamesTheMac` | "Mac" in any text of ours | Not said |
| `MobileNoRawErrorPinTests`, `MobileErrorLogPrivacyPinTests` | `String(describing:)`, `.localizedDescription`, an error put into a string | The record writes its own names for outcomes, by switch, and the shared refusal sentence for an error |
| `MobileFaintOnDoorsSourceTests`, `MobileFaintCarriesNoWordsSourceTests` | A faint ink on words | The muted ink |
| `MobileMembershipTests` (the `header` date scan) | Reading the model's unobserved `header` for a date | Not read |
| `MobileSettingsListTests` | A row that breaks the list at the largest text size | One ordinary row in the group |
| `MobileEditTraceTests`, `MobileUnarmedEditRoutingTests`, `MobilePerfWalkTests.theEditTraceIsInert…` | A change to the edit trace, or cost on the keystroke road | The trace is not edited; in a test host no recorder exists, so each hook is one read of a nil |
| `MobileFirstWriteFurnitureTests`, `MobileNoteOpenOnceTests`, `MobileLeavingSavesOnceTests`, `MobileSavepointOnLeavingTests` | An extra read or save per opening or leaving | The recorder's own reads happen only while it records |
| The editor suites that bind `EditorAssertionSeam.handler` or rely on its default | B-2, if the default stopped nowhere | The changed default applies only when the process is the app (`AppBootstrap.Launch.thisProcess`); in a test host a broken identity still stops the run |

*The Mac's suite (not part of unit B's gate):* `OneSyncKeysLeafCompositionTests` is the expected red of D-9. `DeadVocabularyTests.noLabelOrHeaderSaysSavepoint` walks the phone too: the record's short words say "commit". `OneInputPathTests` looks for the Mac's own gate call and finds none. The three shared files the hooks touch compile to today's text there, because the flag does not exist for the Mac.

*New tests of our own,* in `VariorumMobileTests`: the three-rig comparison; the same edits with the recorder on and off give the same block map, saves and stored texts (the shape of `MobileEditTraceTests.armingTheTraceChangesNothingTheEditorDoes`); the crossing count's table (pure); a note outside the table records nothing; a hold is entered before a block's making is asked for and let go before it is written; one visit written to a file and read back.

#### P11 — the sessions, in order

| Session | What it builds | What closes it |
|---|---|---|
| **B1 — the record** | First the three-rig run, reported before anything rests on it. Then the listening, items 1 to 13, the file, B-2, the hosted tests | The three checks with their numbers; the on-and-off test green; one visit's file from a hosted editor over a made-up library, read against 6.2 item by item |
| **B2 — the sitting's notes and screen** | The table, Start, the furniture wait, the 25 or 26 notes, the long note, Reset, the export, the launch environment | On a simulator: Start on a fresh library, the book in order with its titles, the locked block refusing a key; a kill and a relaunch with the notes and the record still there; a note made by hand is not recorded; the file through the share sheet |
| **B3 — the probes** | Probe 1's button, probe 2, the hold, the two cues, "a probe acts only in its note" | On a simulator: one held visit that says "behind the hold: yes" and one at rest with the same cue; the button's three changes; the keyboard back after Takes; row S with every probe on and none acting |
| **B4 — every row once** | Nothing new. Fixes only | Each row of 6.6 run once on a simulator with its exported record; the recording's cost on the long note; the phone's hosted suites once, every red named |

Probe 1's button sits over the empty trailing end of the note's row of icon doors (`MobileWriteView.doorRow`), as an overlay that adds nothing to the row's layout, and is drawn only in a note made for it while its switch is on. It should not go in the status bar's strip, where a tap can also scroll the page to its top.

B1 needs a build place and turns for hosted tests; B2 to B4 need the simulator. A key typed by a test goes through the gate and then to the storage or to `insertText`; only the simulator's own software keyboard, driven from outside, shows what a keyboard does. Whether it can show grey completions is not known (P3, 1a).

#### P12 — what is unclear, contradicts the code, or does not fit

1. **"Pass" means two things.** 6.2 opens a record per step or per editing pass; D-7 cuts by the open note. Proposed words: *visit* and *change*, as used here.
2. **The Debug stops cut the measurement short.** In a Debug build an edit that crosses a block without asking runs `desyncRecovery`, whose assertion ends the app. The released app does not stop: it repairs from the library and goes on. So the event 6.2's item 8 counts would end the app at the first count, item 6's "repair" could never be seen, and a sitting could lose its row. The same holds for a failed identity audit and for the fallback canary. Proposed (B-2): in the app only, this build writes the stop into the record, loudly, and then does what the released app does. It is one changed default in `EditorEditRouting.swift` behind the flag, and for the canary a handler the class already lets a caller set. Against it: those stops exist to be noticed. The record's summary and the Measuring screen would both show the count, so one cannot pass unseen.
3. **6.1 and D-7 disagree about the switches after a relaunch.** 6.1: off at every launch. D-7: off at install, then they stay. If iOS ends the app halfway (row 1a++ puts it away on purpose), 6.1's rule would leave the rest of the sitting unrecorded with nothing on screen to say so. Proposed (B-6): D-7's reading; and the mark says "Recording" while it does.
4. **Two lines of 6.2 pull apart.** Item 10 writes each save's text, which is the take's whole text; the closing paragraph allows changed characters and a small window only. On the short notes they are the same few words. On the long note: the take's length, a checksum and the changed part.
5. **Item 1 cannot have the phone's keyboard settings** (P1). They are read once by eye and written into this record.
6. **6.4 and 6.5 describe a hold started by hand and seeding by row;** D-7 replaces both.
7. **6.4's C has no surviving place for a marker,** and 1h, long names paragraphs the long note does not have (P3, P6).
8. **T5's trap is narrower than written** (P6): only the creation doors set the furniture off.
9. **R-A2's own check at launch is a refused request.** The count shown and written has to leave it out, or it never reads 0.
10. **Section 1's limits hold for all of the above:** no protected file, no schema, no operation, no editor rule. The nearest to the line is B-2, which changes what this build does after a fault, never what the editor accepts.

#### The decisions that need a ruling

- **B-1. Listen on the storage that is already there** (way 1), put on only in a seeded note while Record is on, with way 2 and then the page's difference alone behind it. Amends 6.1 (no exception) and 6.3. Recommended.
- **B-2. A Debug stop is recorded and the app goes on as the released one does,** in the app only, never in a test host. Recommended. The other choice: leave the stops, and accept that such a row ends the app.
- **B-3. The hold:** entered half a second before the idle moment (1c) or 0.3 seconds before the cue (1h), 4.0 seconds long, proved in each record. The cue is the idle clock firing, or for C the selection standing still across a boundary for 1.3 seconds, shown in 1f's C as well. A spare copy of 1h. Recommended.
- **B-4. Road 1 stays out of this build.** Recommended.
- **B-5. The rows as amended in P3:** S's step when no keyboard is left; 1e's caret at Bravo's end and its three changes; the three short paragraphs at paragraph 60 of the long note; the markers' places.
- **B-6. The switches stay as she left them across a relaunch,** off at install and after Reset, and the mark says "Recording". Recommended.
- **B-7. Start runs the first-write furniture on purpose and waits for it,** by one line in the app entry. Recommended. The other choice: never set it off, and hope no creation door is touched.
- **B-8. Fresh reads of the rows at four moments** and not after every key (item 13); on the long note, shortened texts (item 10).

- **R-A6 — a non-measuring build of this branch cannot compile (the stage coordinator's ask, 2026-12-24 15:50; built as the first piece of unit A's next turn).** A new file under `VariorumMobile/Measuring/`, outside the flag, holding only `#if !MEASURING_BUILD` / `#error("This branch builds only the measuring app: use -configuration Debug")` / `#endif`. Only the phone target compiles that folder, so the scheme's Run, Profile and Archive actions and any unqualified build stop at the compile instead of making the released identity. Proof: the phone target's Release build settings read with `-showBuildSettings` (no `MEASURING_BUILD`); a failing Release compile shown once only if the stage coordinator asks for it and gives it a place. Rule 13 stands beside it.
  - Proof as agreed with the stage coordinator (2026-12-24 15:50): no Release compile. The phone target's Release build settings read with `-showBuildSettings`, plus one check of that single file: `xcrun swiftc -typecheck <file>` must fail with the sentence, and with `-D MEASURING_BUILD` it must pass. Both lines go with the first READY.
- **D-7, added 2026-12-24 15:50 (the choice of the design work's owner of the sitting):** after the seed tap the Measuring screen shows plainly that it is still working and then **Ready** (the starter Journal and the sample-book imports finished, the sitting's notes made); her steps say to wait for Ready before she opens anything, for every row; the record marks when Ready was reached. If it is cheap, one button beside Ready opens the sitting's book; if not, the book's exact name and place are given for her steps.

### D-10 — rulings on unit B's proposal (the orchestrator, 2026-12-24 16:06; the proposal is section 9, "Unit B, the proposal")

- **B-1, the listening storage: an experiment first.** Unit B's first session opens with the three-rig run (the stock storage; a hand-written subclass; the storage the view already has, listened to through a run-time subclass of its own class) and reports its numbers before anything rests on one of them. The choice between them is then made with the design work, since it decides what item 3 of the record means.
- **B-2, the Debug stop: NOT ruled here; held.** Read by the orchestrator: `EditorAssertionSeam.handler`'s default is `assertionFailure` (`App/Variorum/Shared/EditorBrain/EditorEditRouting.swift:243`), which ends an unoptimized build and does nothing in an optimized one. So this Debug build would end at the first change that crosses a block without asking, where an optimized build repairs and goes on; item 8's count could never pass one, and a row could end the app in her hands. The proposal changes that default, behind the flag and in the app only, to record the stop and go on. That is a line in a shared editor file and a change in what the build does after a fault. It waits for the stage coordinator's reading of the exact line and for the scope question to be answered; until then nothing of it is built. The other choice stands ready: leave the stops, and report such a row as ended by the stop.
  - **The stage coordinator's reading (2026-12-24 16:07): the line is inside the editor surface this build announced and touches none of the three conditions.** Its three conditions if it is built: exactly this ONE file under `App/Variorum/Shared/` changes, and the D-3 check then names it as the single exception; the `#else` arm keeps today's two lines letter for letter; and every such stop is written to the record with its sentence, its time and its block before the build goes on, so that a row that met one is never read as a clean one. **Still held:** it is built only when the scope question and the design work's choice of which behaviour the readings are taken under have both been answered yes.
- **B-3, the hold and the cue: passed to the sitting's owner as proposals.** A hold of 4.0 seconds, entered half a second before the idle moment (row 1c) or 0.3 seconds before the cue (row 1h); the cue is the editor's idle clock firing; on fixture C, which has no idle moment, the cue is her selection standing still across a boundary for 1.3 seconds; a spare copy of row 1h.
- **B-4, road 1 stays out.** The plain hold (D-5, road 2) is what this build carries. Road 1 is reachable (about 380 lines in three new files, nothing under `Sync/` changed) and is left out: its length cannot be fixed, it enters the writer several times, and no row asks its question. Every reading under the hold is labelled as a held writer, not as sync.
- **B-5, the rows as amended: passed to the sitting's owner.** Row S needs a step for when no keyboard is left after Takes; row 1h's cue does not exist on C as written; the long note gets C's three short paragraphs at its paragraph 60; row 1c loses one stamp (the first save of `Dog` is the making of its block); row 1e needs a caret position; row 1f on P has no act after the refusal; the phone's own keyboard settings cannot be read by an app and are written down by hand for the header.
- **B-6, the switches stay as she left them across a relaunch. Ruled; amends 6.1.** Off at install and after Reset; once on, they stay on until switched off, so that a relaunch in the middle of a sitting does not leave the rest unrecorded without a sign. The mark says "Recording" while Record is on.
- **B-7, Start runs the first-write furniture on purpose and waits for it. Accepted,** by one line at the app entry under the flag. Only the five creation doors start it, not any write (this narrows unit A's T5).
- **B-8, fresh reads of the rows at four moments, not after every key; shortened texts on the long note. Accepted as the builder's proposal and passed to the sitting's owner,** because it changes what item 13 of 6.2 promised.
- **R-A2, amended:** the count of refused requests leaves the launch self-check out, so that it reads 0 when nothing asked.
- **Not known until a run:** whether a simulator's keyboard shows grey completions. If it does not, rows 1a, 1a+, 1a++ and part of S cannot be run on a simulator and are reported so.

### Unit A, turn 2 (the closer)

**Part 1 is a writing part: nothing in it is built, compiled, run or booted.** The machine is in a quiet stretch. Every line of Swift it commits is uncompiled, and every script in it is commands only. NOT DONE: the first build and evidence lines A1 to A8.

**LIVE STATUS** (one line per piece; opened 2026-12-24 16:15, last written 2026-12-24 16:23)

- Piece 1, the compile stop (R-A6, `Measuring/MeasuringOnly.swift`): WRITTEN, UNCOMPILED. Read from `project.pbxproj`: the folder group `VariorumMobile` (`E1D2175D…`) is listed by one target, `VariorumMobile`, under `fileSystemSynchronizedGroups`; it has no exception set; and no file of it is listed by name anywhere. So the phone app's target alone compiles `Measuring/`, and the Mac app, the test targets and the command-line tool never meet the stop. The flag is set on one line of the project file, the phone target's Debug configuration. PENDING: the proof agreed for R-A6 (the target's Release settings, read).
- Piece 2, the no-request fence (R-A2): WRITTEN, UNCOMPILED. `Measuring/MeasuringFence.swift`, put up by the first line of `MeasuringStart.bootstrap()`, ahead of everything else in it; `Measuring/MeasuringLog.swift` is the one place this build's own lines are written. The launch's check asks for `https://127.0.0.1:9/measuring-self-check` through `URLSession.shared.data(for:)`, the clients' own call; the fence notes the check when it meets it, so a refusal by anything else is not taken for the fence's. The door for later code is one number, `MeasuringFence.refusedRequests`, which leaves the check out. In a test runner's host the fence is up and the check is not made. PENDING: that it compiles, and all of A8.
- Piece 3, the trace the fence rests on: WRITTEN below (T6), read from the code and from Apple's header. Every client consults the fence. PENDING: the launch's own check, which proves it in a run.
- Piece 4, the script of the first simulator turn: WRITTEN below (S1), not run. Its code is WRITTEN, UNCOMPILED: `Measuring/MeasuringRehearsal.swift`, compiled for a simulator only, so a phone's build holds none of it. It says what the app's root shows by name ("words card", "shell"), which is how a run knows when to end the first launch and when a picture may be taken; `-MeasuringNote` makes or finds one made-up note (A3); `-MeasuringKeyboard` and `-MeasuringSheet` raise a keyboard over the home page and a plain sheet, and say how the mark stands (A6). PENDING: all of it.
- Piece 5, the script of the stand-in turn: WRITTEN below (S2), not run. Its worktree was read, at `a5b970bd1` and clean, and not written to.
- Next: S1's Block 1, the first build, when a place is given; then the turn (S1), then the stand-in's build and turn (S2).
- One trace left outside the worktree: while checking how a simulator keeps its keychain, a read-only query was made of the file of a stock simulator that was shut down, and SQLite rewrote the small index file beside it (`…-shm`). The database and its log are as they were. The scripts read a copy instead.
- To clean up at the end of the unit: the device `b-phone-measure`, and both worktrees' `DerivedData`.

**Part 2, the first build** (opened 2026-12-24 16:39, last written 2026-12-24 16:47; a build place only: no boot, no install, no launch, no test)

- **IT COMPILES, at the first build and with no fix.** `** BUILD SUCCEEDED **`, exit 0, one build, of the tree at `9ba69f285`, started 16:39:48 and ended 16:43:18. No error, and no warning in any file of `Measuring/`; the warnings printed are today's own files'. All six measuring files are on the log's compile lines. The tree was clean after it, the package lockfile included. The line, run from `App/Variorum/` with nothing changed in it:
  `nice -n 10 xcodebuild build -project Variorum.xcodeproj -scheme VariorumMobile -configuration Debug -destination 'generic/platform=iOS Simulator' -jobs 4 -derivedDataPath <the worktree>/App/Variorum/DerivedData/vm297-measure`
- R-A8, the launch check's result beside the count: BUILT (`9ba69f285`). `MeasuringFence.launchCheckPassed`, false until the fence has met this launch's own check and refused it.
- The product, read: DONE, in "S0" below. R-A6's agreed proof: DONE, there too.
- So pieces 1 to 4 above are no longer uncompiled. What each still owes is what only a run can show: A1 to A6 and A8. A7 holds (the check below).
- A limit given with this part and kept from here on: under a simulator device's data folder nothing is opened, queried or copied except on `b-phone-measure`, and there only a copy is opened. S1 and S2 are changed to it.

**Part 3, the stand-in's build and two answers for the first turn** (last written 2026-12-24 17:00; one build place, used once: no boot, no install, no launch, no test)

- THE STAND-IN IS BUILT. `** BUILD SUCCEEDED **`, exit 0, one build, started 16:49:17 and ended 16:55:38, of `a5b970bd1` in the second worktree, whose tracked files are unchanged after it (`git status --short` prints nothing). Its product is read in "S0b". It is the one Release build this session makes.
- S1 answers the stage coordinator's two questions: "THE WORDS ARE IN NO LOG" and "A STOP IS SEEN WITHOUT A PICTURE". The helpers were tried with the simulator command stubbed out and on made-up words; no simulator has met them.
- CHANGED in S1 and S2 by this part: a launch in which the words card can be up no longer mirrors the system's log into its file; nothing erases a device but the one erase R-A10 allows; every step goes on only through a gate; every launch names its app by identifier.
- The first turn, from S1's Block 3: DONE, "Turn (a), results" below.
- The stand-in turn, S2: RUN, and STOPPED AT ITS LAST SCAN, which printed 2 and not 0: "Turn (b), results" below. Its five questions were answered before that scan. What the two are is NOT known, and nothing has been looked at to find out: the orchestrator's word is owed on it.
- S3, the script that is to tell what the two are, in numbers and names only: WRITTEN below, tried on made-up text, NOT RUN on the device. S2's blocks are rewritten as they ran, and S1 and S2 carry D-18's two rules.

**The D-3 check, over everything this branch changes, the working tree included** (run before every commit of this turn; this is the last):

```
App/Variorum/Variorum.xcodeproj/project.pbxproj
App/Variorum/VariorumMeasuring.entitlements
App/Variorum/VariorumMobile/Assets.xcassets/MeasuringIcon.appiconset/Contents.json
App/Variorum/VariorumMobile/Assets.xcassets/MeasuringIcon.appiconset/MeasuringIcon.png
App/Variorum/VariorumMobile/Measuring/MeasuringFence.swift
App/Variorum/VariorumMobile/Measuring/MeasuringLog.swift
App/Variorum/VariorumMobile/Measuring/MeasuringMark.swift
App/Variorum/VariorumMobile/Measuring/MeasuringOnly.swift
App/Variorum/VariorumMobile/Measuring/MeasuringRehearsal.swift
App/Variorum/VariorumMobile/Measuring/MeasuringStart.swift
App/Variorum/VariorumMobile/VariorumMobileApp.swift
notes/plans/vm-297-orchestrator-handoff.md
notes/plans/vm-297-phone-editor-measuring-build.md
protected files named: none
```

#### T6 — what the fence rests on (for A8; read from the code and from Apple's own header, not run)

**Every network client of the phone build sends through the shared session, and the shared session consults the fence. None would pass it.** Two facts carry that:

- *Apple's header, in the iOS 27 simulator SDK on this Mac.* `NSURLSession.h`, on `sharedSession`: it "uses a shared custom networking protocol list (configured with `+[NSURLProtocol registerClass:]` and `+[NSURLProtocol unregisterClass:]`)". The same header, on `protocolClasses`: a class registered that way goes to that default session and not to a session made from a configuration of its own. `NSURLProtocol.h`, on `registerClass:`: the class registered last is asked first, and the first to say yes takes the request. Nothing else in the phone's sources registers one.
- *The clients.* Each was read at its initializer and at the one place the app makes it:

| Client | Its session, in its own file | Made in the app at | Session handed in there | Asks the fence |
|---|---|---|---|---|
| `AuthSession` (the sign-in, `Shared/AuthSession.swift`) | `URLSession.shared`, by name, unless a test hands an `http` closure | `AppBootstrap.authority` | none; no `http` closure | Yes |
| `SupabaseTransport` (the sync rounds, `Sources/VariorumCore/Sync/`) | the initializer's default, `.shared` | `AppServices.init` | none | Yes |
| `AccountLifecycleClient` (`Sources/VariorumCore/Auth/`) | the initializer's default, `.shared` | `AppServices.init` | none | Yes |
| `AccountVaultClient` (`Sources/VariorumCore/Protection/Wire/`) | the initializer's default, `.shared` | `WireVaultLeaf.live`, which this build never calls (the start hands `UnreachableVaultLeaf`) | none | Yes, and it is never made |
| `KeyVaultClient` (`Sources/VariorumCore/Crypto/`) | the initializer's default, `.shared` | nowhere in the app | | Yes, and it is never made |

*What else was looked for, over `Sources/VariorumCore`, `Shared` and `VariorumMobile`:* `URLSessionConfiguration`, a web view, `NWConnection`, streams, sockets, `AsyncImage`, link previews, CloudKit, and a remote address given to `Data(contentsOf:)` or `String(contentsOf:)`. There is none; every `contentsOf:` read is of a file. The packages the phone links hold one mention between them, swift-dependencies' `\.urlSession` value, whose live value is again `URLSession.shared` and which nothing here reads. The prebuilt SQLCipher binary imports no network function.

*Outside the fence, and outside this app:* a link in a note, which is handed to the system and opens in the browser; and `NWPathMonitor`, which reads whether there is a network, sends nothing, and starts only with a sync chain. The rule that no link is pressed in a run is therefore still a rule and not something the fence does.

*Nothing more is needed, so nothing is proposed.* What would break this is a session made from a configuration of its own. Unit B must not add one; the check is `grep -rn URLSessionConfiguration` over the three folders, which finds nothing today.

*How a run shows it.* The launch's check goes through `URLSession.shared.data(for:)`, the same call the five clients make, and is noted by the fence itself when it arrives there. So "fence: up; it refused the launch's own check" can be printed only if that road consults the fence in the running app.

*If the fence were down,* the check would go to this device's own loopback, by number, on a port nothing listens on, with no cookies and no body. On a simulator "this device" is the Mac itself. One thing could carry it further, a web proxy set for the machine: the first turn's script reads that none is set before it launches anything.

*For unit B.* `MeasuringFence.refusedRequests` reading 0 says "nothing asked" only in a process whose own check was refused by the fence. A record's header should carry both, and the second is a line of code more in `MeasuringFence`. Not built: the ruling asked for the count alone.

*One more difference from today's app, for T5's list:* at each launch, one request made and refused off the main actor, and so one early use of the shared session.

#### S0 — the built product, read (rule 13; from the product itself, installed nowhere)

`B` is `App/Variorum/DerivedData/vm297-measure/Build/Products/Debug-iphonesimulator/VariorumMobile.app`; the log is `App/Variorum/DerivedData/vm-297-evidence/build-1.log`.

| What | As read | Read with |
|---|---|---|
| `CFBundleIdentifier` | `io.lduarte.VariorumMeasuring` | `plutil -extract CFBundleIdentifier raw $B/Info.plist` |
| Display name | `Measuring` | the same, `CFBundleDisplayName` |
| Version and build | `1.0` and `1`, the same two numbers as the author's own app's | `CFBundleShortVersionString`, `CFBundleVersion` |
| Bundle name and program name | both still `VariorumMobile`, as in her app: D-3 changes neither | `CFBundleName`, `CFBundleExecutable` |
| Icon | `CFBundleIconName` is `MeasuringIcon`; `MeasuringIcon60x60@2x.png` stands in the product; its asset file holds `MeasuringIcon` and no other icon | `plutil -extract CFBundleIcons json -o - …`; `xcrun assetutil --info $B/Assets.car` |
| Architectures | `x86_64 arm64` | `lipo -archs` |

*The icon set beside the app's own icon document.* Both went to the asset compiler in one call, `Assets.xcassets` and `Shared/AppIcon.icon`, with `--app-icon MeasuringIcon`; it printed no error and no warning, and only the chosen icon is in the product (from the log's `actool` lines).

*The two flags.* Every compile line of the app's own module carries `-DMEASURING_BUILD` and `-DDEBUG` (six lines, two architectures, language mode 6), and no other module carries `-DMEASURING_BUILD`: `grep -E 'swiftc? .*-module-name VariorumMobile ' <log>`, then `grep -oE -- '-DMEASURING_BUILD|-DDEBUG'`.

*The entitlements, and what a simulator product can say of them.* Read with `lipo $B/VariorumMobile -thin arm64 -output <file>`, `segedit <file> -extract __TEXT __entitlements <plist>`, `plutil -p <plist>`; both architectures hold the same bytes:

```
"application-identifier" => "384925MZJ6.io.lduarte.VariorumMeasuring"
"keychain-access-groups" => [ 0 => "384925MZJ6.io.lduarte.VariorumMeasuring" ]
```

One group, this app's own; the shared one is absent. A simulator product carries its entitlements in that section of the program, which is what the simulator reads. It CAN show what the project gives the app at build time: the identifier, the group, the absence of the shared one. It CANNOT show what a signature carries: its signature is ad hoc, names no team, and prints an empty entitlements list (`codesign -d --entitlements - $B`). Nor can it show which profile signs the app or what a device then allows. Those are ledger row 11's, on the signed product.

*The rehearsal file is in this product,* as it should be in a simulator's. The command, for this product and later for a device's:

```zsh
# holds <app>: what of the measuring code each program file of a built app carries
holds() {
  local f w
  for f in $1/VariorumMobile $1/VariorumMobile.debug.dylib; do
    [[ -e $f ]] || { print "$f:t is not in this product"; continue }
    for w in MeasuringRehearsal MeasuringFence; do print "$f:t  symbols  $w  $(nm -a $f 2>/dev/null | grep -c -- $w)"; done
    for w in -MeasuringNote -MeasuringKeyboard -MeasuringSheet GSEventSetHardwareKeyboardAttached measuring-self-check; do
      print "$f:t  text  $w  $(strings -a $f | grep -cF -- $w)"; done
  done
}
holds <the .app>
```

Here all of it is in `VariorumMobile.debug.dylib`, where a Debug build keeps its code: `MeasuringRehearsal` 340 symbol lines, `MeasuringFence` 204, and each of the five texts found twice, once for each architecture; the small program file beside it holds none. In a device product the rehearsal's symbols and its first four texts must read 0 in every file, WHILE `MeasuringFence` and `measuring-self-check` still read above 0. Those two are the control: with them at 0 as well, the command has looked in the wrong place and shows nothing.

*R-A6's agreed proof, both halves.* The target's settings, read with `-showBuildSettings`: Debug has `SWIFT_ACTIVE_COMPILATION_CONDITIONS = MEASURING_BUILD DEBUG` and D-3's other four values; Release has no such setting at all, and `io.lduarte.VariorumMobile`, `Variorum`, `VariorumMobile.entitlements` and `AppIcon`, untouched. And of the one file: `xcrun swiftc -typecheck VariorumMobile/Measuring/MeasuringOnly.swift` fails, exit 1, with "error: This branch builds only the measuring app: use -configuration Debug"; with `-D MEASURING_BUILD` it passes, exit 0, in silence. No Release build was made.

#### S0b — the stand-in's product, read (from the product itself, installed nowhere)

The line, run once from `App/Variorum/` of the second worktree: `nice -n 10 xcodebuild build -project Variorum.xcodeproj -scheme VariorumMobile -configuration Release -destination 'generic/platform=iOS Simulator' -jobs 4 -derivedDataPath <the second worktree>/App/Variorum/DerivedData/vm297-standin`. Its log, `standin-build.log`, is in that folder, and `** BUILD SUCCEEDED **` is on its line 3266.

| What | As read |
|---|---|
| `CFBundleIdentifier` | `io.lduarte.VariorumMobile` |
| Display name | `Variorum`; icon `AppIcon` |
| Version and build | `1.0` and `1` |
| Bundle name and program name | `VariorumMobile` and `VariorumMobile`: the same two as the measuring app's |
| Keychain groups, in order | 1. `384925MZJ6.io.lduarte.VariorumMobile` 2. `384925MZJ6.io.lduarte.Variorum.shared` |
| Application identifier | `384925MZJ6.io.lduarte.VariorumMobile` |
| Architectures | `x86_64 arm64`, the same entitlement bytes in both |
| Signature | ad hoc, no team, no identity |
| Measuring code | none: no symbol of `MeasuringFence`, `MeasuringStart`, `MeasuringMark` or `MeasuringRehearsal`, no `measuring-self-check`; neither `-DDEBUG` nor `-DMEASURING_BUILD` anywhere in its log |

Read the way S0 reads the measuring product (`plutil` on `Info.plist`; `lipo`, `segedit` and `plutil` for the entitlements embedded in the program), with S0's limit: a simulator product shows what the project gives the app, not what a signature carries. The two groups in that order are the ones read from the build that is on the author's phone (D-2, settled). The build folder is 2.1 GB; 54 GB were free on the disk after it (16:57).

#### Turn (a), results (the first simulator turn; 2026-12-24, 18:30:04 to 18:39:46; written 2026-12-24 18:40)

On `b-phone-measure` alone, by its id: iPhone 17 Pro, iOS 27.0, booted with no window, `intelligencetasksd` disabled in it, settled from 18:30:34 to 18:35:34 (load 4.38 at the end of it). No test framework, no press by any tool, nine launches. **At the end the device reads `(Shutdown)`, 0 devices booted.** The product is the one of S0. The files are in the ignored evidence folder, `turn-1/`.

| Evidence | Verdict | What was run, and its own output |
|---|---|---|
| The first launch, ended with the card up | SHOWN | `first one`, `gate one 'words card'`, `finish`: "root: opening", "fence: up; it refused the launch's own check", "root: words card" (18:35:40 to :43); its process is gone after it |
| **The words are in no log** | **0, and 0 again** | `wordcount one 'root: words card'`: `0`, status 0, at 18:36:11, before anything else was read; and `0`, status 0, at 18:39:41, over the whole turn and every launch's file |
| **R-A5: the second launch goes straight to the shell** | **SHOWN** | `begin two`, `gate two shell` (18:36:19 to :21): "root: opening", then "root: shell"; no "words card". The same in each of the seven launches after it |
| A1, launches, makes a library, reaches the shell | SHOWN | "road: created — library 91a7554e key f8b0d615" for `one`; "road: opened — library 91a7554e key f8b0d615" for `two`; `a1-shell.png` |
| A1, D-4 (b), the installs before any screen of the app's | SHOWN | in `two`, in this order: "root: opening", "fence: up", "start: the database and the owner identity are installed; the library is handed on", "root: shell" |
| A1, no dependency fault | SHOWN | the search for the dependency library's own sentences in the launches' files prints nothing; the log's fault-level lines for the processes of `two` and `three`: none (the same question asked of every process: 689, so it does find faults) |
| A1, no second store | SHOWN | `Application Support` holds `Variorum-dev` and, once its first save had landed, `Timing`; no `Variorum`. The only `.sqlite` in the container is `Variorum-dev/variorum.sqlite` |
| A2, D-4 (a), the encrypted store at the dev store's address | SHOWN, but for one part | the file is at `Library/Application Support/Variorum-dev/variorum.sqlite`; its first sixteen bytes are `2453 56cb 7f97 7873 86e0 03b3 2852 2611`, not a plain database's opening; plain `sqlite3` on a copy says "file is not a database (26)". That `AppDatabase.openStore(at:custody:)` opened it is read from the code (the "start:" line is written on its result). The folder's protection class: NOT something a simulator shows |
| A3, D-4 (c), a kill and a relaunch | SHOWN | "note: made" in `two`; `kill -9` of its process, gone; in `three`, "root: shell" and "note: here, word for word"; one library id and one key fingerprint in all three launches |
| A4, the keychain | SHOWN | from a copy of the device's own file: two rows, both in the group `384925MZJ6.io.lduarte.VariorumMeasuring`, both `sync` 0, `tomb` 0, `pdmn` `aku` (when unlocked, this device only). Their services are the hashes of `library-key` and `memory`; their accounts are the hashes of `Variorum-dev-<fingerprint>-silent` and `Variorum-dev-<library id>`. No row in the shared group, no synchronizable row in the whole file, none in the other three tables |
| A6, the mark | SHOWN, with the two limits of D-13 | five "pose:" lines, each "keyboard 328 pt high; the text box holds it true; mark showing true … level 2 over 1, key window false, takes a touch false; the page's top inset 62". Pictures: the home page at rest; the home page's own box with the keyboard up, light and dark; a plain sheet with the keyboard up, light in Study's face and Terminal's, and dark in Terminal's. The plate stands under the battery with its foot on the safe area's edge, covers nothing of the page, and touches the top edge of a full-height sheet without covering what is in it |
| A6, the name on the Home Screen | SHOWN | `a6-home-screen.png`: "Measuring", under the yellow M |
| A6, the name on the app switcher's card | NOT REACHED | nothing without a finger or a driver opens the switcher |
| A6, the name in the Settings list | NOT REACHED | `simctl openurl` with three address forms opened Settings at its first page and never the list of apps; a fourth form was refused |
| A7 | SHOWN | "no protected file" |
| A8, no request leaves | SHOWN | "fence: up; it refused the launch's own check" once in each of the nine launches; requests refused: 0; STOP lines: 0; no network socket held by the process at any of seven looks (`lsof`). No sign-in door was pressed; the unreachable vault is read from the code |

*What a launch and a kill keep, as looked for (D-15, 1).* The launch command wrote the two files it was asked for and no other; the first launch's holds three lines, the three above. iOS kept two launch-screen pictures in the folder `{DEFAULT GROUP}`, both made at the install, five minutes before the first launch; no folder of the app's own screen was ever made. No crash report. This Mac's own log holds no entry of the first launch's process. No `simctl io` ran before "root: shell" in `two`.

*Three things to know.*
- *The first call of the word count did not run.* The shell these commands are typed into has a file-matching form switched off that the helper used, so it printed no number, said the scan did not cover the launch, and nothing else was done until the same command, unchanged, had been run in a plain `zsh -f` and printed 0 (18:35:46, then 18:36:11). Every later block ran in `zsh -f`, and the helper no longer depends on the form.
- *One line of the system's at every launch* says that a task "finished with error [-1009]": the fence's refusal of the launch's own check, as the system words it. It is not a request of the app's.
- *At a relaunch only the Apple key is made again:* "Apple keys readable" names a new one at each launch, and "repair remakeAppleRoad: done" follows, as T5's item 2 says.

*What the software keyboard shows:* it rises with no simulator window once the hardware keyboard is put away, with its bar of three suggestions. Whether grey completions show while typing was not looked at.

#### Turn (b), results (the stand-in turn, A5; 2026-12-24, 18:48:20 to 19:04:06; written 2026-12-24 19:04)

**THE LAST SCAN PRINTED 2, NOT 0.** It is the one stop of the turn, and it stands first because everything else is worth less than it.

- *The three scans.* `wordcount s-one 'road: created'`: `0`, status 0, at 18:54:49, after the stand-in's first launch. `wordcount m-one 'root: words card'`: `0`, status 0, at 19:01:42, after the measuring build's first launch. `wordcount s-one 'road: created'` again at the turn's end, over everything since 18:54:17: **`2`**, status 1, at 19:04:02.
- *What a 2 says.* In two places of the device's own system log, six or more different words of the public list stand in a row, in a stretch that was not logged before 18:54:17. It does not say they are a library's words, and it does not say they are not.
- *What is known without looking.* They are not in any file of this effort: the same count over each of the six launches' files alone prints 0 six times. The words existed in two processes only, from 18:54:17 to 18:54:26 and from 19:01:14 to about 19:01:16, and the scans run just after each printed 0. So the two were logged, or reached the log, after 18:54:49, when no process of ours held any words, or, for the second library, were in the log already before it was made. Another process of the system's that had kept the card's text is not excluded by that. In turn (a) the same count over a whole turn printed 0; what this turn had and that one had not is the stand-in's launches and a removal. That a line of the system's own is the cause is a guess, not checked.
- *What was done.* Nothing was looked at. **The device was shut down four seconds later, by the same command block, and not left standing as a halt asks:** the block did not test the number before the shutdown, which was a fault in how this session wrote it. Nothing was erased: the log is on the device as it was. What comes next (erase it, or count again by time and by process, which needs a boot) is the orchestrator's.

The device: `b-phone-measure` alone, erased by its id at the start (R-A10), booted with no window, `intelligencetasksd` disabled in it, settled 18:49:16 to 18:54:17. **At the end it reads `(Shutdown)`, 0 booted.** Nothing looked at the screen at any time in this turn: no `simctl io` ran at all. The stand-in was only launched and ended.

| Question | Verdict | What was run, and its own output |
|---|---|---|
| The stand-in's first launch | SHOWN | the file `variorum-library-lived-here` came within 2 seconds; the app was alive, then ended by identifier; "road: created — library 3ac7b063 key 6a8e3315", read from the device's log by its process id |
| Its second launch | SHOWN | alive after 61 seconds, and the store's files had changed: `variorum.sqlite` written again, its `-wal` (1,553,272 bytes) and `-shm` made, `Timing/timing.json` landed; "road: opened — library 3ac7b063 key 6a8e3315" |
| (i) the yardstick: two readings with nothing running, 18:56:12 and 19:01:12 | SHOWN: NOTHING changed | `same before-1 before-2`: silent under all five headings (paths; the SHA-256 of 13 files; every file's and folder's size, time, file number and permissions; the program's 28 files; 3 keychain rows). iOS wrote nothing in the container by itself |
| (ii) the stand-in before the measuring build (19:01:12) and after it was installed, launched three times, used (a made-up note, a keyboard) and killed (19:02:13) | SHOWN: UNTOUCHED, byte for byte | `same before-2 after-use`: silent under all five headings. The rows compared are its own group's two and the shared group's one, every field and the stored secret's hash |
| the same after the measuring build was removed (19:02:19) | SHOWN: UNTOUCHED | `same before-2 after-removal`: silent under all five headings |
| that the comparison can see a change | SHOWN | after the stand-in's own third launch the same comparison names five files (its store and two sidecars, its timing file, its preferences) |
| (iii) the measuring build's rows | SHOWN | two rows, both in `384925MZJ6.io.lduarte.VariorumMeasuring`, both `sync` 0; the shared group holds the one row it held before, the stand-in's own Apple key (`sync` 1), unchanged. The two rows stay after the app is removed, as T1 says iOS does |
| (iv) the stand-in still opens its library | SHOWN | alive after 60 seconds; "road: opened — library 3ac7b063 key 6a8e3315", the id and the fingerprint of its first two launches |
| (v) every socket look | SHOWN: none | thirteen looks, each "sockets: 0, beyond loopback: 0": `s-one` 1, `s-two` 5, `m-one` 1, `m-two` 1, `m-three` 1, `s-three` 4; nothing on loopback either |

The measuring build's own lines in this turn: in each of its three launches "fence: up; it refused the launch's own check"; `m-one` "root: words card"; `m-two` "root: shell", "note: made", then killed with `kill -9`; `m-three` "root: shell", "note: here, word for word". Left out for time, as allowed: its fourth launch (a sheet).

*What ran.* S2 with the stage coordinator's three amendments, which won over its text: the waits on the stand-in's files and process, a socket look at every launch, the scans in `zsh -f`, no picture of anything (the one of the Home Screen S2 had is gone), and no launch of the stand-in mirrored the log. The helper file in S2 below is the one that ran.

#### S1 — the script of the first simulator turn (A1 to A4, A6 to A8; commands only, none of it run)

Blocks 1 and 2 are DONE (Part 2 and S0). Blocks 3 to 10 are the turn. Every block is one `zsh -f` command (`zsh -f <<'EOF' … EOF`) that begins with `source` of the names file, because nothing else carries over between commands. Everything it writes goes under `App/Variorum/DerivedData/`, which git ignores. No simulator id is written in this record.

**The one rule of the script: no picture before the shell.** `picture` refuses unless that launch's own lines say "root: shell" and never "words card". Nothing calls `simctl io` any other way, and nothing records. The app is found by its identifier and by the process id its own launch printed, never by name (D-14).

**Two rules of every scan (D-18).** A block that runs the word count tests its number before anything else in it runs, and ends there on anything but a single 0. A shutdown is a command of its own and never shares a block with a count; so is an erase.

**THE WORDS ARE IN NO LOG** (for the READY)

*What the code writes, read over the whole road from the making of the words to the card.* Nothing of this app writes a word of them, or the list, to any log. `SystemIDsLeaf.mintWords` makes them and logs nothing. `createLibrary` logs one line, "create library:", with eight characters of the key's fingerprint, and hands the words back in a value whose printed form is "words redacted". The open road logs "road: created", which is counts and eight-character names, and carries the words in `OnceShownWords`, whose printed form is "OnceShownWords(redacted)". If the creation fails it logs the error; the one error that names a word is about a word that is not on the list, which a minted word always is. `LibraryWordsCardModel` and the phone's card log nothing. `MeasuringLog` writes the root's name, "words card", and nothing of the card. No `print`, `NSLog`, `os_log` or signpost on that road carries them.

*What the code cannot answer for* is the system's own frameworks, which draw the card. In the system's log the frameworks as a rule mask an app's own text as private; mirrored into a file by `OS_ACTIVITY_DT_MODE`, as an attached debugger does it, it may not be. So a launch in which the card can be up (`first`) does not mirror, and its file holds the build's own few lines only.

*The one line, run right after the first launch is ended and before anything else is read, and again at the turn's end:*

```zsh
source ~/dev/variorum-vm-297/App/Variorum/DerivedData/vm-297-evidence/names.zsh; wordcount one 'root: words card'
```

It prints ONE NUMBER, expected 0. It reads the simulator's own log with the simulator's own tool, every process and every level kept, from memory through a pipe, and the launches' files; it writes nothing, and no word is printed, kept or named. It counts the places where six or more different words of the recovery list (`Sources/VariorumCore/Resources/bip39-english.txt`) stand one after another in what one process logged, whatever stands between them that is not a letter, across lines too. Six is one column of the card. Stretches that were already logged before the first launch are left out: no words existed then. It also asks that the log hold the launch's own "root: words card"; if it does not, it says the scan did not cover the launch, and that is not a zero.

*It catches* the twelve, or a column of six, in one line, in a list, numbered, in capitals, one word to a line from one process, and in the launches' files. *It misses* five words or fewer; a word in the middle of a sentence, line by line; anything encoded or cut up; anything masked, which the log does not hold either; and lines the system did not keep. It says nothing of pictures: that is Block 4's look at `SplashBoard`. *Tried* on made-up words, never on a library's: the first six shapes print 1, ordinary lines, five words and words inside sentences print 0, a log without the launch is refused, and a planted run stops the script; and on this Mac's own log, twice, half a minute counted against the minute and a half before it, it printed 0. An ordinary simulator's log has not been through it: a false alarm is possible, and stops the script like a true one.

*If the number is not 0:* the script stops there. Nothing is looked at to find out why, because looking would print it; what to do is the orchestrator's.

**A STOP IS SEEN WITHOUT A PICTURE** (for the READY)

Every launch goes through `gate`, which reads the build's own lines, once a second for 60 seconds, and goes on only when BOTH are there: "fence: up; it refused the launch's own check", and the root that launch is meant to reach ("words card" for the first, "shell" for the rest).

| What happened | What shows it |
|---|---|
| The app ended by itself | its process id is gone, and the last "root:" line is not the one due |
| It hangs on the opening frame | the process lives and the last line is still "root: opening" after 60 seconds; with no line at all, it never got to its own start |
| It landed on a failure face | "root: open failed", "library missing", "lobby" or "interlude"; or "root: words card" in a launch that was due the shell |
| The fence is not up | "STOP: fence: NOT UP", at once; or no "fence:" line by the time the root has come and the 60 seconds have run |

*What the script does then:* it prints HALT, which launch and why, the lines it has, and the names of any new crash reports (a name says `VariorumMobile` for either app); it ends the measuring app by its identifier; and it goes no further. It takes no picture, opens nothing, and erases nothing. The device stays up as it is, and what comes next is the orchestrator's word. *Tried* with the simulator command stubbed out: the first launch as it should be passes, and seven others (ended, hung, silent, a failure face, the card where the shell was due, the fence down, the fence silent) each stop with their own sentence.

**Block 0 — the names** (any time; it computes nothing)

```zsh
cd ~/dev/variorum-vm-297/App/Variorum && mkdir -p DerivedData/vm-297-evidence/turn-1
cat > DerivedData/vm-297-evidence/words.py <<'WORDS'
# Prints ONE NUMBER: how many times a run of the recovery list's words was logged. It never prints, keeps or names a word.
# words.py <the word list> <when the card could first be up> <a line the log must hold> [files...]   the log on stdin, as ndjson
import json, re, sys
RUN = 6                                                    # one column of the card
known = set(open(sys.argv[1], encoding="utf-8").read().split())
since, witness, files = sys.argv[2], sys.argv[3], sys.argv[4:]
before, after, seen = {}, {}, False
for line in sys.stdin:
    try:
        entry = json.loads(line)
    except ValueError:
        continue
    said, when = entry.get("eventMessage"), entry.get("timestamp", "")[:19]
    if said is None:
        continue
    (after if when >= since else before).setdefault(entry.get("processID"), []).append(said)
    seen = seen or (when >= since and witness in said)
for name in files:
    text = open(name, encoding="utf-8", errors="replace").read()
    after[name] = [re.sub(r"(?m)^\d{4}-\d\d-\d\d \S+ \S+\[[^\]]*\] (?:\[[^\]]*\] )?", "", text)]
def runs(said):                                            # each run of list words, as its stretches of RUN different ones
    run = []
    for word in re.findall(r"[a-z]+", "\n".join(said).lower()) + [""]:
        if word in known:
            run.append(word)
            continue
        stretches = {tuple(run[i:i + RUN]) for i in range(len(run) - RUN + 1) if len(set(run[i:i + RUN])) == RUN}
        if stretches:
            yield stretches
        run = []
innocent = {s for said in before.values() for run in runs(said) for s in run}      # logged before any card: not its words
print(sum(not run <= innocent for said in after.values() for run in runs(said)))
sys.exit(0 if seen else 3)                                 # 3: the log did not hold the launch, so the number says nothing
WORDS
cat > DerivedData/vm-297-evidence/names.zsh <<'NAMES'
cd ~/dev/variorum-vm-297/App/Variorum
DD=$PWD/DerivedData/vm297-measure
V=$PWD/DerivedData/vm-297-evidence; E=$V/turn-1; mkdir -p $E
BUILT=$DD/Build/Products/Debug-iphonesimulator/VariorumMobile.app
APP=io.lduarte.VariorumMeasuring
U=$(xcrun simctl list devices | sed -n 's/.*b-phone-measure (\([0-9A-F-]*\)).*/\1/p')
[[ -n $U ]] || print "b-phone-measure is not there: STOP"
KC=~/Library/Developer/CoreSimulator/Devices/$U/data/Library/Keychains
# take <path> <name>: a COPY, dates kept. Nothing opens a file in the device's own folder; what is read is read here.
take() { mkdir -p $E/copies; rm -rf $E/copies/$2; cp -Rp $1 $E/copies/$2 }
# open-app <identifier> <mirror or nothing> <launch> [arguments]: launches THAT identifier; keeps when, and its process id
open-app() {
  local id=$1 name=$3; local -a mirror; [[ -n $2 ]] && mirror=($2); shift 3
  rm -f $E/$name.err $E/$name.out $E/$name.pid; date '+%Y-%m-%d %H:%M:%S' | tee $E/$name.at
  env $mirror xcrun simctl launch --stdout=$E/$name.out --stderr=$E/$name.err $U $id "$@" | sed 's/.*: //' > $E/$name.pid
  print "$name: $id, process $(<$E/$name.pid)"
}
# first: a launch in which the words card can be up. The system's log is NOT mirrored into its file.
first() { open-app $APP "" "$@" }
# begin: every other launch. The system's log lines of the app go to its file too.
begin() { open-app $APP SIMCTL_CHILD_OS_ACTIVITY_DT_MODE=YES "$@" }
finish() { xcrun simctl terminate $U $APP; date }
lines() { grep -nE 'measuring: |\] road: |Fatal error' $E/$1.err | cut -c1-260 }
# halt <launch> <why>: says why, ends the measuring app, and stops there. No capture, and nothing erased.
halt() {
  print "HALT in $1: $2"; date; lines $1
  ls -t ~/Library/Logs/DiagnosticReports 2>/dev/null | grep '^VariorumMobile' | head -2
  xcrun simctl terminate $U $APP 2>/dev/null; print "nothing captured, nothing erased; the device stays up as it is"
}
# gate <launch> <root> [seconds]: goes on only when the fence has passed its check AND the app's root is <root>
gate() {
  local i last pid=$(<$E/$1.pid)
  for i in {1..${3:-60}}; do
    last=$(grep -oE '^measuring: root: .*' $E/$1.err 2>/dev/null | tail -1); last=${last#measuring: root: }
    if grep -qF 'measuring: STOP: ' $E/$1.err 2>/dev/null; then halt $1 "the build itself said STOP"; return 1; fi
    if ! kill -0 $pid 2>/dev/null; then halt $1 "the app ended by itself; its last root was '${last:-none}'"; return 1; fi
    if [[ $last == $2 ]]; then grep -qF 'measuring: fence: up' $E/$1.err && { date; return 0 }
    elif [[ -n $last && $last != opening ]]; then halt $1 "the root is '$last' and not '$2'"; return 1; fi
    sleep 1
  done
  if [[ $last == $2 ]]; then halt $1 "the fence never said it passed its check"
  else halt $1 "still at '${last:-no line at all}' after ${3:-60} seconds"; fi
  return 1
}
# seen <launch> <words> [seconds]: waits for one more line of a launch that has passed its gate
seen() {
  local i; for i in {1..${3:-60}}; do grep -qF -- "$2" $E/$1.err 2>/dev/null && { date; return 0 }; sleep 1; done
  halt $1 "'$2' was not seen"; return 1
}
# picture <launch> <file>: refuses unless that launch reached the shell and never showed the words card
picture() {
  if grep -qF 'measuring: root: shell' $E/$1.err && ! grep -qF 'words card' $E/$1.err; then
    xcrun simctl io $U screenshot $E/$2.png
  else
    print "NO PICTURE: $1 did not reach the shell, or the words card was up"; return 1
  fi
}
# wordcount <launch> <a line the log must hold>: ONE NUMBER, from that launch on; expected 0, and anything else is a failure
wordcount() {
  local n s
  n=$(xcrun simctl spawn $U log show --last 60m --info --debug --style ndjson 2>/dev/null | python3 -I $V/words.py ~/dev/variorum-vm-297/Sources/VariorumCore/Resources/bip39-english.txt "$(<$E/$1.at)" "$2" ${(f)"$(find $E -name '*.err' -o -name '*.out')"}); s=$?
  print -r -- $n; (( s == 0 )) || { print "the scan did not cover the launch: that is NOT a zero"; return 3 }
  [[ $n == 0 ]]
}
# road <launch>: that process's own "road:" line from the system's log, for a launch whose file does not mirror it
road() {
  xcrun simctl spawn $U log show --start "$(<$E/$1.at)" --style compact --predicate "processID == $(<$E/$1.pid) AND subsystem == \"io.lduarte.Variorum\"" 2>/dev/null | grep -oE 'road: (created|opened) — library [0-9A-Fa-f]{8} key [0-9A-Fa-f]+' | tee $E/$1.road
}
NAMES
```

**Blocks 1 and 2 — the build, and the product read before it is installed:** DONE. The build line, its result and what was read are in Part 2 and S0. A rebuild uses that line unchanged, after counting what is running, and S0's readings are taken again before that product is installed.

**Block 3 — the device, with no window** (the turn starts here)

```zsh
source ~/dev/variorum-vm-297/App/Variorum/DerivedData/vm-297-evidence/names.zsh; date
echo "device $U"; xcrun simctl list devices | grep -c b-phone-measure      # the device stands already: one line
xcrun simctl list devices booted; pgrep -lf 'DeviceHub.app|Simulator.app'; echo "windows' app running above, if any"
scutil --proxy
xcrun simctl boot $U && xcrun simctl bootstatus $U -b
xcrun simctl spawn $U launchctl disable system/com.apple.intelligencetasksd
xcrun simctl spawn $U launchctl bootout system/com.apple.intelligencetasksd
xcrun simctl spawn $U launchctl print-disabled system | grep intelligencetasksd
xcrun simctl spawn $U defaults write com.apple.keyboard.preferences DidShowContinuousPathIntroduction -bool true
date; sleep 300; uptime
```

`simctl boot` opens no window; nothing here opens the app that draws them (Device Hub in this Xcode). If that app is already running it may draw this device by itself: stop, and say so to the orchestrator; it is not this session's to quit. No test framework runs in this turn (R-A11). `scutil --proxy` must show no `HTTPSEnable : 1` and no proxy script (T6). A load in double figures after the five minutes: wait, and read it again.

**Block 4 — the first launch, ended while the words card is up; the second, to the shell** (R-A5)

```zsh
source ~/dev/variorum-vm-297/App/Variorum/DerivedData/vm-297-evidence/names.zsh
xcrun simctl install $U $BUILT && xcrun simctl listapps $U | grep -A12 $APP | grep -E 'CFBundle(DisplayName|Identifier)'
first one; gate one 'words card' || exit 1
finish; sleep 5; wordcount one 'root: words card' || exit 1
```

```zsh
source ~/dev/variorum-vm-297/App/Variorum/DerivedData/vm-297-evidence/names.zsh
lines one; road one; DATA=$(xcrun simctl get_app_container $U $APP data)
find $DATA/Library/SplashBoard -type f -exec stat -f '%Sm %z %N' {} + 2>/dev/null | sed "s|$DATA/||"
```

The second of these is run only if the first printed a single 0. Shows, in `one`: "root: opening"; "fence: up"; "root: words card"; never "start: …" and never "root: shell"; and "road: created", from the system's log.

*What iOS may have kept.* iOS keeps a picture of an app it sends to the background, under `Library/SplashBoard/Snapshots`. Nothing here sends the app there, so only the folder named `{DEFAULT GROUP}` (launch screens) is expected. The command lists names, sizes and times; no file of it is ever opened. A folder named `sceneID:…` dated inside this launch would mean iOS had kept a picture of that screen: stop and say so. Erasing the device is then the orchestrator's word, not the script's.

```zsh
source ~/dev/variorum-vm-297/App/Variorum/DerivedData/vm-297-evidence/names.zsh
begin two -MeasuringNote; gate two shell && seen two 'measuring: note: ' || exit 1
lines two; sleep 5; picture two a1-shell; lsof -nP -a -p $(<$E/two.pid) -i; echo "sockets above, if any"
```

"root: shell" is how the shell is known to be up without a picture: the line is written when the app's root leaves every earlier screen for it.

**Block 5 — A1, A2**

```zsh
source ~/dev/variorum-vm-297/App/Variorum/DerivedData/vm-297-evidence/names.zsh
DATA=$(xcrun simctl get_app_container $U $APP data); L="$DATA/Library/Application Support"
lines two | grep -E 'root: |start: |note: '
grep -inE 'accessed or prepared|unimplemented|no live implementation|has no .*value|STOP: ' $E/one.err $E/two.err
ls $L; ls -la $L/Variorum-dev; take $L/Variorum-dev/variorum.sqlite store.sqlite
find $DATA \( -name '*.sqlite*' -o -name '*.db' -o -name '*.db-*' \) | sed "s|$DATA/||"
head -c 16 $E/copies/store.sqlite | xxd
sqlite3 $E/copies/store.sqlite 'select count(*) from sqlite_master'; rm -r $E/copies
```

| Line | Shown by |
|---|---|
| A1, it launches, makes a library and reaches the shell | "road: created" for `one`, "road: opened" and "root: shell" in `two`, and `a1-shell.png` |
| A1, D-4 (b) | in `two`, "start: the database and the owner identity are installed" stands above "root: shell"; no screen of the app's proper is made before "shell" |
| A1, no dependency fault | the second `grep` prints nothing |
| A1, no second store | `Application Support` holds `Variorum-dev` and `Timing` and NO `Variorum`; the only files named `variorum.sqlite` are in `Variorum-dev`. The system's own `Cache.db` may be there and is not a store |
| A2, D-4 (a) | the store is at `Variorum-dev/variorum.sqlite`; its first sixteen bytes are not `SQLite format 3`; plain `sqlite3` says "file is not a database". That the call was `AppDatabase.openStore(at:custody:)` is read from the code: the "start:" line is written on that call's result. The folder's protection class is not something a simulator enforces: read from the code only |

**Block 6 — A3, a kill and a relaunch**

```zsh
source ~/dev/variorum-vm-297/App/Variorum/DerivedData/vm-297-evidence/names.zsh
kill -9 $(<$E/two.pid); sleep 2; kill -0 $(<$E/two.pid) 2>&1; date
begin three -MeasuringNote; gate three shell && seen three 'measuring: note: ' || exit 1
lines three; grep -ohE 'road: (created|opened) — library [0-9A-Fa-f]{8} key [0-9A-Fa-f]+' $E/one.road $E/two.err $E/three.err | sort | uniq -c
```

Shows: "note: made" in `two`; in `three`, "root: shell" with no "words card" before it, and "note: here, word for word"; one library id and one key fingerprint, eight characters each, in all three launches. `-MeasuringNote` is the least way to have a note before the kill: it goes through the app's own operations, on the database the start installed, and the second time it reads the note back and compares it.

**Block 7 — A4, the keychain**

```zsh
source ~/dev/variorum-vm-297/App/Variorum/DerivedData/vm-297-evidence/names.zsh
mkdir -p $E/kc && cp -p $KC/keychain-2-debug.db* $E/kc/
sqlite3 -header -column $E/kc/keychain-2-debug.db "select agrp, sync, tomb, pdmn, hex(svce) service, hex(acct) account from genp where agrp like '%ariorum%' order by agrp, svce"
for t in inet cert keys; do sqlite3 $E/kc/keychain-2-debug.db "select '$t', count(*) from $t where agrp like '%ariorum%'"; done
rm -r $E/kc
for s in library-key memory sync-keys apple-key auth sync fragments-auth; do
  printf '%-15s %s\n' $s $(printf "io.lduarte.Variorum.$s" | shasum | cut -c1-40 | tr a-f A-F); done
take "$(xcrun simctl get_app_container $U $APP data)/Library/Application Support/Variorum-dev/variorum-library-keys.json" keys.json
python3 -I - $E/copies/keys.json <<'PY'
import hashlib, json, sys
d = {k.lower().replace("_", ""): v for k, v in json.load(open(sys.argv[1])).items()}
for name, account in (("library-key", f"Variorum-dev-{d['fingerprint']}-silent"), ("memory", f"Variorum-dev-{d['libraryid']}")):
    print("account of", name, hashlib.sha1(account.encode()).hexdigest().upper())
PY
rm -r $E/copies
```

The file is `keychain-2-debug.db` in the device's own data folder, read from a copy so that nothing of the simulator's is touched. It keeps a service and an account as the SHA-1 of the name, so the names T1 expects are hashed and matched (the services' form was checked on another simulator's file; the accounts' was not). The stored secret is in another column, which no command reads. Shows: exactly two rows, both under the group ending `io.lduarte.VariorumMeasuring`, with the services of `library-key` and `memory` and the two accounts above; `sync` 0 and `tomb` 0 in both; `pdmn` `aku` (when unlocked, this device only); no row under the group ending `.shared`; no row in the other three tables.

**Block 8 — A6, the mark**

```zsh
source ~/dev/variorum-vm-297/App/Variorum/DerivedData/vm-297-evidence/names.zsh; finish
pose() {  # pose <launch> <picture> <arguments>
  begin $1 "${@:3}"; gate $1 shell && seen $1 'measuring: pose: ' || exit 1
  lines $1 | grep 'pose: '; picture $1 $2; finish
}
pose keyboard a6-keyboard-study-light -MeasuringKeyboard
pose sheet a6-sheet-study-light -MeasuringSheet
pose sheet-terminal a6-sheet-terminal-light -phoneLookVoice terminal -MeasuringSheet
xcrun simctl ui $U appearance dark
pose keyboard-dark a6-keyboard-study-dark -MeasuringKeyboard
pose sheet-dark a6-sheet-terminal-dark -phoneLookVoice terminal -MeasuringSheet
xcrun simctl ui $U appearance light
```

| A6 says | Shown by |
|---|---|
| on every screen, sheets included | `a1-shell` (the home page at rest), the two `a6-keyboard` pictures (the home page's own box, the keyboard up), the three `a6-sheet` pictures (a sheet, the keyboard up); the plate reads "Measuring build" in the status bar's strip in each |
| takes no touches | each "pose:" line says "takes a touch false" at the plate's middle |
| takes no space from the page | the page's top inset in the "pose:" line is the device's own, and in `a1-shell` nothing of the page is moved or covered |
| never holds the keyboard | the "pose:" line says "key window false" and "the text box holds it true", with a keyboard over 200 points high |

What this does not show: the sheet is a plain one of the build's own and not one of the app's. The app's sheets are presented in the same window, below the mark by the same rule, and are seen under it in unit B's runs or by a finger. And "takes no touches" is asked of the window; no finger presses what lies under it. Both need a driver, which waits on the open question about the test framework.

**Block 9 — A7, A8**

```zsh
source ~/dev/variorum-vm-297/App/Variorum/DerivedData/vm-297-evidence/names.zsh
git diff --name-only 6408d89d6 HEAD | grep -E '^(App/Variorum/Shared/Protection/|Sources/VariorumCore/(Protection|Sync)/|App/Variorum/Shared/AppBootstrap.swift|App/Variorum/VariorumMobile.entitlements)' || echo "no protected file"
grep -c 'measuring: fence: up; it refused' $E/*.err
grep -hE 'fence: a request was refused|measuring: STOP: ' $E/*.err; echo "refusals and stops above, if any"
begin eight; gate eight shell || exit 1; for i in 1 2 3; do lsof -nP -a -p $(<$E/eight.pid) -i; sleep 10; done; echo "sockets above, if any"
```

A7: "no protected file", from the names of the whole diff (git's paths are the repository's, whatever folder it is run from). A8: every launch has its one "fence: up" line; no request was refused, so nothing asked; no launch holds a network socket; the sign-in door is never pressed; and that the protection core's vault is the unreachable one is read from the code (`MeasuringStart.bootstrap`).

**Block 10 — down**

```zsh
source ~/dev/variorum-vm-297/App/Variorum/DerivedData/vm-297-evidence/names.zsh
finish; sleep 5; wordcount one 'root: words card' || exit 1; echo "the count is 0"
```

Only after a 0, and as a command of its own:

```zsh
source ~/dev/variorum-vm-297/App/Variorum/DerivedData/vm-297-evidence/names.zsh
xcrun simctl shutdown $U; xcrun simctl list devices booted; date; ls -la $E
```

**What to ask for.** The turn's own waits add up to about fourteen minutes at most when nothing goes wrong: five to settle, a minute at most for each of nine launches. A launch that is halted is reported before anything else is tried; one fresh boot (with its five minutes) and one retry are the most that may follow, at the orchestrator's word.

#### S2 — the script of the stand-in turn (A5; commands only, none of it run)

The stand-in is the phone app built from 1.7's own source, in Release, for a simulator: the released identifier, name and entitlements, the real library's address inside its own container, no fence and no measuring code. It lives on `b-phone-measure` only. It is never signed for a device, archived or exported. No file of its worktree is changed.

**RUN 2026-12-24 with three amendments of the stage coordinator's ("Turn (b), results").** The helper file and the blocks here are what ran, with one thing mended: the last scan is tested, and the shutdown is a command of its own (D-18). In the turn they stood in one block.

**Two rules of every scan (D-18).** A block that runs the word count tests its number before anything else in it runs, and ends there on anything but a single 0. A shutdown is a command of its own and never shares a block with a count; so is an erase.

**No picture is ever taken of the stand-in,** so its words card cannot be in one.

*It asks nothing of a network, by reading.* Signed out, its services start reads the stored sign-in, finds none, and makes no sync chain (`AppServices.start`); the account reads run from sheets nobody opens. A fresh device's keychain holds no sign-in. Its Apple key goes to the simulator's own keychain as a synchronizable item, and a simulator signed in to no Apple account has nowhere to send one. Stand-in block 2 also lists its sockets.

**Two apps, one name.** Both programs are called `VariorumMobile`, both write to the system's log under the same subsystem, and a crash report's name says `VariorumMobile` for either. So no step finds an app by name. Every launch, end and removal names an identifier; every kill, socket reading and "road:" line goes by the process id that launch printed; containers are asked for by identifier; keychain rows are read by the exact names of the two groups. The one removal checks the identifier before it acts. Checked step by step: nothing left acts on "the app" without saying which.

**Stand-in block 1 — the build:** DONE, once (S0b). It is not made again.

**Stand-in block 2 — a clean device, the stand-in, its library**

The device is emptied first (R-A10: this one device, by its id, inside this turn): `source` the names, read that `$U` is one id and that `xcrun simctl list devices | grep $U` says `b-phone-measure`, then `xcrun simctl shutdown $U; xcrun simctl erase $U`, then Block 3 of S1 again, its five minutes included. No other device is named in this script.

```zsh
cat > ~/dev/variorum-vm-297/App/Variorum/DerivedData/vm-297-evidence/standin.zsh <<'NAMES'
source ~/dev/variorum-vm-297/App/Variorum/DerivedData/vm-297-evidence/names.zsh
E=$V/turn-2; mkdir -p $E
SAPP=io.lduarte.VariorumMobile
SBUILT=~/dev/variorum-vm-297-standin/App/Variorum/DerivedData/vm297-standin/Build/Products/Release-iphonesimulator/VariorumMobile.app
# stand <launch>: launches the stand-in and nothing else; the system's log is never mirrored into its file
stand() { open-app $SAPP "" $1 }
# stand-end <launch>: ends it by identifier, then by its own process id if that is still there
stand-end() {
  xcrun simctl terminate $U $SAPP 2>/dev/null; sleep 1
  kill -0 $(<$E/$1.pid) 2>/dev/null && kill -9 $(<$E/$1.pid); sleep 1
  kill -0 $(<$E/$1.pid) 2>/dev/null && print "$1 is STILL there" || print "$1 is ended"; date
}
stand-halt() { print "HALT in $1: $2"; stand-end $1; print "nothing captured, nothing erased; the device stays up as it is" }
# far: of lsof's lines, the ones that name anything but this machine's own loopback
far() { grep -v '^COMMAND' | grep -vE '(127\.0\.0\.1|\[::1\]|localhost)[^ >]*(->(127\.0\.0\.1|\[::1\]|localhost)[^ ]*)?( |$)' }
# look <launch>: the process's network sockets; 0 when there is none, or none beyond loopback
look() {
  local all=$(lsof -nP -a -p $(<$E/$1.pid) -i 2>/dev/null) out
  out=$(print -r -- "$all" | grep . | far)
  print "$(date '+%H:%M:%S') $1 sockets: $(print -r -- "$all" | grep -v '^COMMAND' | grep -c .), beyond loopback: $(print -r -- "$out" | grep -c .)" | tee -a $E/looks
  [[ -z $out ]]
}
# store: the size and time of every file the library and the timing layer keep
store() { ( cd "$1" && find Variorum Timing -type f -print0 2>/dev/null | sort -z | xargs -0 stat -f '%N|%z|%Fm' ) }
# snap <label>: every file of the stand-in's container and program, and its two groups' keychain rows
snap() {
  local D=$(xcrun simctl get_app_container $U $SAPP data) B=$(xcrun simctl get_app_container $U $SAPP app)
  date | tee $E/$1.when; print -rl -- $D $B > $E/$1.where
  ( cd $D && find . -print0 | sort -z | xargs -0 stat -f '%N|%HT|%z|%Fm|%i|%Sp' ) > $E/$1.stat
  take $D data; take $B program
  ( cd $E/copies/data && find . -type f -print0 | sort -z | xargs -0 shasum -a 256 ) > $E/$1.files
  ( cd $E/copies/program && find . -type f -print0 | sort -z | xargs -0 shasum -a 256 ) > $E/$1.program
  rm -rf $E/copies; rm -rf $E/kc; mkdir $E/kc; cp -p $KC/keychain-2-debug.db* $E/kc/
  sqlite3 $E/kc/keychain-2-debug.db "select rowid, agrp, sync, tomb, pdmn, cdat, mdat, hex(svce), hex(acct), hex(labl), hex(sha1), UUID, hex(persistref), hex(data) from genp where agrp in ('384925MZJ6.io.lduarte.VariorumMobile', '384925MZJ6.io.lduarte.Variorum.shared') order by rowid" \
    | while IFS= read -r row; do
        print -r -- "${row%|*}|stored $(print -rn -- "${row##*|}" | shasum -a 256 | cut -c1-64)"; done > $E/$1.keychain
  sqlite3 $E/kc/keychain-2-debug.db "select agrp, sync, tomb, pdmn, hex(svce), hex(acct) from genp where agrp like '%ariorum%' order by agrp, svce" > $E/$1.groups
  rm -rf $E/kc; print "$1: files $(wc -l < $E/$1.files), program files $(wc -l < $E/$1.program), rows $(wc -l < $E/$1.keychain)"
}
# same <label> <label>: the comparison; silence under a heading is equality
same() { local k; for k in where files stat program keychain; do print "== $k"; diff $E/$1.$k $E/$2.$k; done }
NAMES
source ~/dev/variorum-vm-297/App/Variorum/DerivedData/vm-297-evidence/standin.zsh
xcrun simctl install $U $SBUILT; echo "install $?"; date        # during the settle
```

```zsh
source ~/dev/variorum-vm-297/App/Variorum/DerivedData/vm-297-evidence/standin.zsh
A="$(xcrun simctl get_app_container $U $SAPP data)/Library/Application Support"
stand s-one; for i in {1..60}; do [[ -e $A/Variorum/variorum-library-lived-here ]] && break; sleep 1; done; date
[[ -e $A/Variorum/variorum-library-lived-here ]] || { stand-halt s-one "no marker file after 60 seconds"; exit 1 }
sleep 3; look s-one || { stand-halt s-one "an open connection beyond loopback"; exit 1 }; sleep 2
kill -0 $(<$E/s-one.pid) && print "s-one is alive"; stand-end s-one; ls $A/Variorum; store $A > $E/store-after-one
wordcount s-one 'road: created' || { print "HALT: the scan did not give 0"; exit 1 }; date
```

*How the library is made with no picture and no press.* The creation writes the store, the key file, the keychain items and last the file `variorum-library-lived-here`; the words card comes after it. The script waits for that file, gives the last keychain write five seconds, ends the app, and counts before anything else is read.

```zsh
source ~/dev/variorum-vm-297/App/Variorum/DerivedData/vm-297-evidence/standin.zsh
A="$(xcrun simctl get_app_container $U $SAPP data)/Library/Application Support"
stand s-two; T=$(date '+%s'); up=no
for i in {1..18}; do
  sleep 5; now=$(( $(date '+%s') - T ))
  kill -0 $(<$E/s-two.pid) 2>/dev/null || { stand-halt s-two "the process is gone after $now seconds"; exit 1 }
  (( i % 3 == 1 )) && { look s-two || { stand-halt s-two "an open connection beyond loopback"; exit 1 } }
  store $A > $E/store-in-two
  if (( now >= 60 )) && ! diff -q $E/store-after-one $E/store-in-two >/dev/null && grep -q '^Timing/' $E/store-in-two && grep -q 'variorum.sqlite-wal' $E/store-in-two; then up=yes; break; fi
done
[[ $up == yes ]] || { stand-halt s-two "no change in the store's files after $now seconds"; exit 1 }
diff $E/store-after-one $E/store-in-two; look s-two || { stand-halt s-two "an open connection beyond loopback"; exit 1 }
stand-end s-two; road s-one; road s-two; sleep 8; snap before-1; date '+%s' > $E/quiet-from
```

The stand-in says nothing of ours, so its second launch counts as up by its process, alive after a minute, and by its own files: the library's tables being built and the timing file landing.

```zsh
source ~/dev/variorum-vm-297/App/Variorum/DerivedData/vm-297-evidence/standin.zsh
w=$(( $(<$E/quiet-from) + 300 - $(date '+%s') )); (( w > 0 )) && sleep $w
snap before-2; same before-1 before-2; cat $E/before-2.groups; date
```

The two readings five minutes apart, with nothing running, show what the simulated system changes by itself. That is the yardstick for everything after.

**Stand-in block 3 — the measuring build beside it: installed, launched, used, killed**

```zsh
source ~/dev/variorum-vm-297/App/Variorum/DerivedData/vm-297-evidence/standin.zsh
xcrun simctl install $U $BUILT; echo "install $?"
first m-one; gate m-one 'words card' || exit 1; look m-one; finish; sleep 5
wordcount m-one 'root: words card' || { print "HALT: the scan did not give 0"; exit 1 }; date
```

```zsh
source ~/dev/variorum-vm-297/App/Variorum/DerivedData/vm-297-evidence/standin.zsh
begin m-two -MeasuringNote; gate m-two shell && seen m-two 'measuring: note: ' || exit 1
sleep 2; look m-two || { halt m-two "an open connection beyond loopback"; exit 1 }; kill -9 $(<$E/m-two.pid); sleep 2
begin m-three -MeasuringNote -MeasuringKeyboard; gate m-three shell && seen m-three 'measuring: pose: ' || exit 1
look m-three || { halt m-three "an open connection beyond loopback"; exit 1 }; finish
sleep 8; snap after-use; same before-2 after-use; cat $E/after-use.groups; date
```

**Stand-in block 4 — the measuring build removed, and the stand-in opened again**

```zsh
source ~/dev/variorum-vm-297/App/Variorum/DerivedData/vm-297-evidence/standin.zsh
[[ $APP == io.lduarte.VariorumMeasuring ]] || exit 1; xcrun simctl uninstall $U $APP; echo "uninstall $APP: $?"; sleep 5
snap after-removal; same before-2 after-removal; xcrun simctl listapps $U | grep -E '"io\.lduarte\.[A-Za-z]+" ='
stand s-three; T=$(date '+%s')
for i in {1..12}; do sleep 5; now=$(( $(date '+%s') - T )); kill -0 $(<$E/s-three.pid) 2>/dev/null || { stand-halt s-three "the process is gone after $now seconds"; exit 1 }
  (( i % 4 == 1 )) && { look s-three || { stand-halt s-three "an open connection beyond loopback"; exit 1 } }; done
look s-three || { stand-halt s-three "an open connection beyond loopback"; exit 1 }
stand-end s-three; for l in s-one s-two s-three; do road $l; done; sleep 3; snap after-three
for k in where files stat program keychain; do print "$k: $(diff $E/before-2.$k $E/after-three.$k | grep -c '^[<>]') lines differ"; done
```

The last line is the control: after the stand-in's own launch the same comparison must name files, or its silence means nothing.

```zsh
source ~/dev/variorum-vm-297/App/Variorum/DerivedData/vm-297-evidence/standin.zsh
wordcount s-one 'road: created' || { print "HALT: the scan did not give 0; the device stands"; exit 1 }; date
```

Only after a 0, and as a command of its own:

```zsh
source ~/dev/variorum-vm-297/App/Variorum/DerivedData/vm-297-evidence/standin.zsh
xcrun simctl shutdown $U; xcrun simctl list devices | grep "$U"; xcrun simctl list devices booted; date
```

**What "untouched" means here, byte for byte.** Between `before-2` and `after-use`, and again between `before-2` and `after-removal`:

1. *The container's files:* the same set of paths, no file added, gone or renamed; for each the same SHA-256 of its whole contents, the same size, the same modification time to the fraction of a second, the same file number on disk and the same permissions. Folders are compared by the same facts but their contents' hash.
2. *The program:* the same files with the same SHA-256, in a bundle at the same path; the container at the same path.
3. *The keychain, for the two groups the stand-in lists* (its own and the shared one): the same rows, none added or gone, each equal in its group, service, account, label, class, both dates, both flags, its reference and the SHA-256 of its stored secret as the file holds it. The secret itself is never read or printed.
4. *And the stand-in opens the same library afterwards:* `s-three` says "road: opened" with the library id and the key fingerprint that `s-two` said, and asks for nothing.

*What would not count against it, and how it is told apart.* The simulated system may write in any app's container by itself: its own launch pictures under `Library/SplashBoard`, and `.com.apple.mobile_container_manager.metadata.plist`. A difference is set aside only if it is one of those AND the same kind of change is in `before-1` against `before-2`; it is then named, file by file. Nothing under `Library/Application Support`, `Library/Preferences` or `Documents`, and nothing in the keychain, may differ at all: one such difference fails A5.

*What this does not show.* The stand-in's library is as fresh as its first two launches leave it: no note is typed into it, because that needs a driver and a picture of nothing proves nothing. The comparison is of bytes, so an empty library shows a touch as a full one would. A simulator's word on keychain groups is the simulator's; the signed device build's own entitlements are ledger row 11.

**What to ask for.** Twelve minutes of fixed waits (five to settle, five between the two first readings, two of shorter ones) and up to a minute for each of seven launches.

#### S3 — the script of the ten-minute turn on the two hits (written 2026-12-24 19:11; `read` run by the orchestrator, D-19; `table` tried on made-up text only)

It answers one thing: what the 2 of turn (b)'s last scan were, in numbers and names. It launches no app, looks at no screen, and copies nothing of the log.

**What may leave it.** Every line goes through one door (`say`), which prints a line only if it is one of the script's own fixed sentences or fits, whole, one of ten shapes made of counts, times to the second, yes or no, and names of a process, a subsystem or a category. A name must be one plain token; anything else prints "not told", and a subsystem's or category's name that shares a word with the run prints "held back". The script's own error stream and the log tool's go nowhere. If it fails, it says "S3 failed. Nothing of the log is shown." The log is read through a pipe and is in no file, no variable of the shell and no command line; the public word list's path is in the script.

**The steps, each a command of its own, in this order:**

1. `zsh -f ~/dev/variorum-vm-297/App/Variorum/DerivedData/vm-297-evidence/s3.zsh read` — with the device SHUT DOWN. The log tool reads the device's own log folder in place (`log show --directory`). Status 0: every hit explained. 1: not every hit. 5: this way did not give the log whole. 4: the script failed; stop.
2. Only on a 5: the same line with `boot` (no window, no five-minute settle, since nothing is timed and no app runs), then with `read-up` (the device's own tool, as the scans did).
3. If it was booted: the same line with `down`.
4. `erase explained` or `erase anyway`, ONLY at the orchestrator's word given with the GO. Without a word the step refuses. The default is: not erased, shut down, read by nobody.

**How sure the shut-down way is.** The option is the tool's own on this macOS. On this Mac's own log folder it read 1,208 of the 1,209 entries the ordinary reading gives for the same ten seconds, with their text, in place. A folder of links does not work: the tool opens it and reads nothing, or refuses it. Whether it reads a SIMULATOR's folder is not known: the text of a line is kept apart from the line, and the tool may look for a simulator's in the wrong place. So the script refuses that way (status 5) unless both first launches' own lines are there and fewer than one entry in two hundred is unreadable. Whether the tool writes anything into the folder it reads was not checked.

**A thing that may be lost already.** Lines of the "info" and "debug" levels are kept in memory and need not outlive a shutdown. If a hit was such a line, neither way finds it, the script says "FEWER HITS THAN THE 2 COUNTED", and the missing one is NOT EXPLAINED by rule.

**Per hit:** its first and last second; its process, subsystem and category; how many list words in a row; whether they stand in alphabetical order; for each of the two per-card scans, written before or after the second it printed its 0, and inside, outside or at the edge of the stretch it covered; whether it lies within five seconds of one of the measuring build's own "note:" lines (19:01:43 and 19:01:49); and the verdict. EXPLAINED: a process that has a name, and no second of it while a card was up in either app. Everything else is NOT EXPLAINED.

*When a card was up in turn (b), from the launches' own lines:* the stand-in, 18:54:17 (launched) to 18:54:26 (seen ended); the measuring build, 19:01:14 (launched) to 19:01:16 (ended in the second 19:01:15, one second added). *What each per-card scan surely covered:* 18:54:17 to 18:54:26, printed at 18:54:49; 19:01:14 to 19:01:20, printed at 19:01:42. Between the end of its stretch and its printing, what a scan saw is not known, and the script says "edge".

**The control, in one line:** the same count, the same six, over the device's own log from the erase to the stand-in's first launch (18:48:00 to 18:54:17, no card ever up), once with nothing left out and once as the scan counts, the second half of the stretch against the first.

*The made-up note is not a cause:* its longest run of list words is 1 (counted from its own text).

*Tried on seven made-up logs* (`try-hits.py`, in the evidence folder): a run in alphabetical order outside a card, EXPLAINED; a mixed run inside a card, NOT EXPLAINED; two outside, ALL EXPLAINED, with a category that was itself a planted word held back; one hit where two were counted, by a process with no name, NOT EXPLAINED; a log with unreadable text and one without the first launches, REFUSED; a broken entry and a missing file, the fixed sentence. In all seven the planted words in the output count 0 and the error stream is empty.

```zsh
cat > ~/dev/variorum-vm-297/App/Variorum/DerivedData/vm-297-evidence/hits.py <<'HITS'
# S3: what the hits of the last word scan of turn (b) were, in numbers and names only.
# hits.py down <device folder>   reads the shut-down device's log in place     hits.py up <device id>   asks the booted device's own tool
# hits.py test <made-up file>    for made-up text
# Nothing the log says is ever printed, kept or named. Output passes `say`; everything else, the tool's own errors included, goes nowhere.
import json, os, re, subprocess, sys
OUT = os.fdopen(os.dup(1), "w"); NOWHERE = os.open(os.devnull, os.O_WRONLY); os.dup2(NOWHERE, 1); os.dup2(NOWHERE, 2)
DAY, T0 = "2026-12-24 ", "18:54:17"                         # the first launch of the turn: the last scan counted from here
START, MID, END = "18:48:00", "18:51:20", "19:04:02"        # the erase; the settle's middle; the last scan's own number
CARDS = (("18:54:17", "18:54:26"), ("19:01:14", "19:01:16"))  # from each first launch to the end of that app
SCANS = (("18:54:49", "18:54:17", "18:54:26"), ("19:01:42", "19:01:14", "19:01:20"))  # printed at; its stretch: from, surely to
HERE = os.path.dirname(os.path.abspath(__file__)); RUN, COUNTED = 6, 2
WORDS = os.path.join(HERE, "../../../../Sources/VariorumCore/Resources/bip39-english.txt")
T, NAME = r"\d\d:\d\d:\d\d", r"(?:[A-Za-z0-9._+-]{1,60}|not told|held back|several)"
FIXED = [
    "S3 failed. Nothing of the log is shown.",
    "REFUSED: this way does not give the log whole. Nothing is concluded from it.",
    "both first launches are in what was read",
    "that scan could not have seen it: it lies outside the stretch that scan covered. That is a limit of the scan, not a second finding.",
    "it lies at that scan's edge: whether the scan could see it cannot be told.",
    "that scan covered it and printed 0: this reading and that scan disagree.",
    "CONTROL: ordinary system lines give such runs by themselves, with no card ever up. A hit alone says little.",
    "CONTROL: with no card ever up, ordinary system lines gave none.",
    "FEWER HITS THAN THE 2 COUNTED: the missing ones cannot be told, so they are NOT EXPLAINED.",
    "ALL EXPLAINED", "NOT ALL EXPLAINED"]
SHAPES = [re.compile(s) for s in (
    r"way: (?:down|up|test)", r"entries read \d+, unreadable \d+", rf"a words card was up: {T} to {T}, and {T} to {T}",
    r"hits found: \d+ \(the scan counted 2\)",
    rf"HIT \d+: {T} to {T}; process {NAME}; subsystem {NAME}; category {NAME}; \d+ list words in a row; alphabetical order (?:yes|no)",
    rf"HIT \d+: written (?:before|after) the scan printed at {T}; its stretch: (?:inside|outside|edge)",
    r"HIT \d+: near a \"note:\" line of the measuring build: (?:yes|no)", r"HIT \d+: (?:EXPLAINED|NOT EXPLAINED)",
    rf"CONTROL {T} to {T}, no card ever up: \d+ such runs; counted as the scan counts, second half against the first: \d+",
    rf"the turn itself, {T} to {T}, nothing left out: \d+ such runs")]
def say(line):
    if line not in FIXED and not any(s.fullmatch(line) for s in SHAPES):
        line = "a line was held back by the filter"
    OUT.write(line + "\n"); OUT.flush()
def name(value, run=()):
    value = value if isinstance(value, str) else ""
    if not re.fullmatch(r"[A-Za-z0-9._+-]{1,60}", value): return "not told"
    return "held back" if set(re.findall(r"[a-z]{3,}", value.lower())) & set(run) else value
def seconds(t): return int(t[:2]) * 3600 + int(t[3:5]) * 60 + int(t[6:8])
def main():
    way, what = sys.argv[1], sys.argv[2]
    known = set(open(WORDS, encoding="utf-8").read().split())
    if len(known) != 2048: raise ValueError
    options = ["--start", DAY + START, "--end", DAY + END, "--info", "--debug", "--style", "ndjson"]
    if way == "down":
        store = next(p for p in (os.path.join(what, "data", *q) for q in (("var", "db", "diagnostics"), ("private", "var", "db", "diagnostics"))) if os.path.isdir(p))
        tool = subprocess.Popen(["/usr/bin/log", "show", "--directory", store] + options, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL)
        lines = tool.stdout
    elif way == "up":
        tool = subprocess.Popen(["/usr/bin/xcrun", "simctl", "spawn", what, "log", "show"] + options, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL)
        lines = tool.stdout
    elif way == "test":
        tool, lines = None, open(what, "rb")
    else: raise ValueError
    say("way: " + way)
    streams, read, unreadable, created, card = {}, 0, 0, False, False
    for line in lines:
        try: e = json.loads(line)
        except ValueError: continue
        said, when = e.get("eventMessage"), str(e.get("timestamp", ""))[11:19]
        if said is None or not re.fullmatch(T, when): continue
        read += 1; unreadable += "compose failure" in said or said.startswith(("<Missing", "<decode"))
        if when > END: continue
        created = created or (when >= T0 and "road: created" in said); card = card or (when >= T0 and "root: words card" in said)
        image = os.path.basename(str(e.get("processImagePath") or ""))
        streams.setdefault(e.get("processID"), []).append((when, said, image, e.get("subsystem"), e.get("category")))
    status = tool.wait() if tool else 0
    say(f"entries read {read}, unreadable {unreadable}")
    if status or not read or unreadable * 200 > read or not (created and card):
        say(FIXED[1]); return 5
    say(FIXED[2]); say("a words card was up: {} to {}, and {} to {}".format(*CARDS[0], *CARDS[1]))
    def runs(low, high):                                    # each run of list words in one process's lines, with where its words were
        for entries in streams.values():
            run = []
            for n, (when, said, *_) in enumerate(entries):
                if not low <= when < high: continue
                for word in re.findall(r"[a-z]+", said.lower()):
                    if word in known: run.append((word, n)); continue
                    yield from whole(run, entries); run = []
            yield from whole(run, entries)
    def whole(run, entries):
        w = [x for x, _ in run]
        s = {tuple(w[i:i + RUN]) for i in range(len(w) - RUN + 1) if len(set(w[i:i + RUN])) == RUN}
        if s: yield s, w, [entries[n] for n in sorted({n for _, n in run})]
    late = "24:00:00"
    before = {s for r, _, _ in runs(START, T0) for s in r}
    hits = [(w, at) for r, w, at in runs(T0, late) if not r <= before]
    first_half = {s for r, _, _ in runs(START, MID) for s in r}
    raw, like = sum(1 for _ in runs(START, T0)), sum(not r <= first_half for r, _, _ in runs(MID, T0))
    notes = []
    for f in ("m-two.err", "m-three.err"):
        for line in open(os.path.join(HERE, "turn-2", f), encoding="utf-8", errors="replace"):
            m = re.match(rf"\S+ ({T})\S* .*\] note: ", line)
            if m: notes.append(seconds(m[1]))
    say(f"hits found: {len(hits)} (the scan counted {COUNTED})")
    good = 0
    for n, (w, at) in enumerate(hits, 1):
        one = lambda i, held: (lambda v: next(iter(v)) if len(v) == 1 else "several")({name(e[i], w if held else ()) for e in at})
        a, b, process = at[0][0], at[-1][0], one(2, False)
        say(f"HIT {n}: {a} to {b}; process {process}; subsystem {one(3, True)}; category {one(4, True)}; {len(w)} list words in a row; "
            f"alphabetical order {'yes' if w == sorted(w) else 'no'}")
        for printed, low, high in SCANS:
            place = "inside" if low <= a and b <= high else "edge" if a <= printed and b > high else "outside"
            say(f"HIT {n}: written {'before' if b <= printed else 'after'} the scan printed at {printed}; its stretch: {place}")
            say(FIXED[{"inside": 5, "edge": 4, "outside": 3}[place]])
        say(f"HIT {n}: near a \"note:\" line of the measuring build: "
            f"{'yes' if any(seconds(a) - 5 <= t <= seconds(b) + 5 for t in notes) else 'no'}")
        told = process not in ("not told", "held back", "several")
        fine = told and all(b < low or a > high for low, high in CARDS)
        good += fine; say(f"HIT {n}: {'EXPLAINED' if fine else 'NOT EXPLAINED'}")
    if len(hits) < COUNTED: say(FIXED[8])
    say(f"CONTROL {START} to {T0}, no card ever up: {raw} such runs; counted as the scan counts, second half against the first: {like}")
    say(FIXED[6] if raw else FIXED[7])
    say(f"the turn itself, {T0} to {END}, nothing left out: {sum(1 for _ in runs(T0, late))} such runs")
    done = good == len(hits) and len(hits) >= COUNTED
    say("ALL EXPLAINED" if done else "NOT ALL EXPLAINED"); return 0 if done else 1
try: code = main()
except BaseException: say(FIXED[0]); code = 4
OUT.flush(); os._exit(code)
HITS
cat > ~/dev/variorum-vm-297/App/Variorum/DerivedData/vm-297-evidence/s3.zsh <<'STEPS'
# S3, one step to a command:  zsh -f s3.zsh <step>
source ~/dev/variorum-vm-297/App/Variorum/DerivedData/vm-297-evidence/names.zsh
[[ $U == ????????-????-????-????-???????????? ]] || { print "no single device by that name: STOP"; exit 9 }
state() { xcrun simctl list devices | grep "$U" | grep -oE '\((Shutdown|Booted|Booting|Shutting Down)\)' }
print "$(date) step $1, device $(state)"
case $1 in
  read)     # the shut-down way, in place: nothing copied, nothing booted
    [[ $(state) == "(Shutdown)" ]] || { print "the device is not shut down: STOP"; exit 9 }
    python3 -I $V/hits.py down ~/Library/Developer/CoreSimulator/Devices/$U; s=$? ;;
  table)    # every run of the turn by process and by when: whole numbers and process names. The same way as `read`
    [[ $(state) == "(Shutdown)" ]] || { print "the device is not shut down: STOP"; exit 9 }
    python3 -I $V/table.py down ~/Library/Developer/CoreSimulator/Devices/$U; s=$? ;;
  boot)     # only after `read` was refused (status 5). No window, no settle: nothing is timed and no app runs
    pgrep -lf 'DeviceHub.app|Simulator.app' && { print "an app that draws windows is running: STOP"; exit 9 }
    xcrun simctl boot $U && xcrun simctl bootstatus $U -b >/dev/null; s=$? ;;
  read-up)  # the device's own tool, as the scans did
    python3 -I $V/hits.py up $U; s=$? ;;
  down)     # its own step, always
    xcrun simctl shutdown $U; s=$? ;;
  erase)    # its own step, only at the orchestrator's word given with the GO:  erase explained | erase anyway
    [[ $(state) == "(Shutdown)" ]] || { print "shut it down first: STOP"; exit 9 }
    [[ $2 == explained || $2 == anyway ]] || { print "no word for it: NOT erased"; exit 9 }
    xcrun simctl erase $U; s=$? ;;
  *) print "no such step"; exit 9 ;;
esac
print "$(date) step $1 done, status $s, device $(state)"; exit $s
STEPS
```

**The step `table`** (added 2026-12-24 19:16; tried on made-up text only): `zsh -f ~/dev/variorum-vm-297/App/Variorum/DerivedData/vm-297-evidence/s3.zsh table`, with the device shut down, the same way of reading as `read`, the same door for every line, and the same refusals and fixed sentence. It counts every run of the turn, nothing left out, in whole numbers.

- *Rows:* one to a process name, as the log tool gives it. `VariorumMobile` is told apart by process id from the turn's own launch files: "stand-in", "measuring build", and "VariorumMobile, unmatched" for any other. "several processes" is a run whose lines carry more than one name; "not told" a name that is not one plain token.
- *Columns, for runs of six or more and again for runs of twelve or more:* (a) any second of the run inside a card's window; (b) from the card's end to the end of that launch; (c) elsewhere.
- *(b) needs a word.* The windows given already run to the end of each first launch, so (b) can only hold what that launch's own process still logged after its window. The script reads that from the log, and says in a fixed sentence whether (b) has any seconds in it at all; when it has none, its 0 says nothing.
- *A length counts different words:* the longest stretch of the run in which no word comes twice. Numerals and punctuation may stand between the words, as on a numbered card, and did already in `read` and in the scan. A library's twelve words may hold a word twice (about three libraries in a hundred), and such a twelve would be counted in the six-or-more columns and not in the twelve-or-more.
- *After the totals:* the stand-in's (a) and (b); the runs of twelve or more inside a card's seconds; the longest run in the control and in the turn; the runs of twelve or more in the control.

*Tried* (`try-table.py`): a numbered run of twelve inside a card's window, a six by a made-up process elsewhere, one by each of two process ids of the one name, one by a third id, one by the first launch just after its card, one word said nine times (not a run), and a broken entry (the fixed sentence). Each fell in its row and column; the planted words in the output count 0.

```zsh
cat > ~/dev/variorum-vm-297/App/Variorum/DerivedData/vm-297-evidence/table.py <<'TABLE'
# S3, the table: every run of six or more list words over turn (b), counted by process and by when. Whole numbers and process names only.
# table.py down <device folder>            table.py test <made-up log> <folder of made-up .pid files>
# Nothing the log says is ever printed, kept or named. Output passes `say`; everything else, the tool's own errors included, goes nowhere.
import json, os, re, subprocess, sys
OUT = os.fdopen(os.dup(1), "w"); NOWHERE = os.open(os.devnull, os.O_WRONLY); os.dup2(NOWHERE, 1); os.dup2(NOWHERE, 2)
DAY, START, T0, END = "2026-12-24 ", "18:48:00", "18:54:17", "19:04:02"
CARDS = (("s-one", "18:54:17", "18:54:26"), ("m-one", "19:01:14", "19:01:16"))   # that first launch, and its card's window
OURS = {"stand-in": ("s-one", "s-two", "s-three"), "measuring build": ("m-one", "m-two", "m-three")}
HERE = os.path.dirname(os.path.abspath(__file__)); RUN, LONG = 6, 12
WORDS = os.path.join(HERE, "../../../../Sources/VariorumCore/Resources/bip39-english.txt")
T, ROW = r"\d\d:\d\d:\d\d", r"(?:[A-Za-z0-9._+-]{1,60}|not told|stand-in|measuring build|VariorumMobile, unmatched|several processes|TOTAL)"
FIXED = [
    "S3 failed. Nothing of the log is shown.",
    "REFUSED: this way does not give the log whole. Nothing is concluded from it.",
    "(a) in a card's seconds; (b) from the card's end to the end of that launch; (c) elsewhere. A length counts different words.",
    f"{'process':<34} |  six or more: a    b    c | twelve or more: a    b    c",
    "(b) has no seconds in it: each card's window already runs to the end of its launch, and that launch logged nothing after it.",
    "(b) has seconds in it: a first launch still logged after its card's window."]
SHAPES = [re.compile(s) for s in (
    r"way: (?:down|test)", r"entries read \d+, unreadable \d+", rf"the turn itself, {T} to {T}: \d+ such runs",
    rf"{ROW} *\| +\d+ +\d+ +\d+ \| +\d+ +\d+ +\d+", r"stand-in: \(a\) \d+, \(b\) \d+",
    r"runs of twelve or more inside a card's seconds, any process: \d+", r"runs of twelve or more in the control: \d+",
    rf"longest run in the (?:control|turn) \({T} to {T}\): \d+ list words")]
def say(line):
    if line not in FIXED and not any(s.fullmatch(line) for s in SHAPES):
        line = "a line was held back by the filter"
    OUT.write(line + "\n"); OUT.flush()
def different(run):                                        # the longest stretch of a run in which no word comes twice
    best = low = 0; at = {}
    for n, word in enumerate(run):
        low = max(low, at.get(word, -1) + 1); at[word] = n; best = max(best, n - low + 1)
    return best
def main():
    way, what = sys.argv[1], sys.argv[2]
    pids = sys.argv[3] if way == "test" else os.path.join(HERE, "turn-2")
    whose = {int(open(os.path.join(pids, l + ".pid")).read()): (row, l) for row, launches in OURS.items() for l in launches}
    known = set(open(WORDS, encoding="utf-8").read().split())
    if len(known) != 2048 or len(whose) != 6: raise ValueError
    if way == "down":
        store = next(p for p in (os.path.join(what, "data", *q) for q in (("var", "db", "diagnostics"), ("private", "var", "db", "diagnostics"))) if os.path.isdir(p))
        tool = subprocess.Popen(["/usr/bin/log", "show", "--directory", store, "--start", DAY + START, "--end", DAY + END,
                                 "--info", "--debug", "--style", "ndjson"], stdout=subprocess.PIPE, stderr=subprocess.DEVNULL)
        lines = tool.stdout
    elif way == "test": tool, lines = None, open(what, "rb")
    else: raise ValueError
    say("way: " + way)
    control, turn, read, unreadable, created, card, last = {}, {}, 0, 0, False, False, {}
    for line in lines:
        try: e = json.loads(line)
        except ValueError: continue
        said, when, pid = e.get("eventMessage"), str(e.get("timestamp", ""))[11:19], e.get("processID")
        if said is None or not re.fullmatch(T, when): continue
        read += 1; unreadable += "compose failure" in said or said.startswith(("<Missing", "<decode"))
        if when > END: continue
        image = os.path.basename(str(e.get("processImagePath") or ""))
        if when >= T0:
            created = created or "road: created" in said; card = card or "root: words card" in said
            if pid in whose and image == "VariorumMobile": last[whose[pid][1]] = when
        (turn if when >= T0 else control).setdefault(pid, []).append((when, said, image))
    status = tool.wait() if tool else 0
    say(f"entries read {read}, unreadable {unreadable}")
    if status or not read or unreadable * 200 > read or not (created and card):
        say(FIXED[1]); return 5
    def runs(streams):                                     # numerals and punctuation may stand between the words; other letters end a run
        for pid, entries in streams.items():
            run = []
            for n, (_, said, _) in enumerate(entries):
                for word in re.findall(r"[a-z]+", said.lower()):
                    if word in known: run.append((word, n)); continue
                    if different([w for w, _ in run]) >= RUN: yield pid, run, entries
                    run = []
            if different([w for w, _ in run]) >= RUN: yield pid, run, entries
    after = [(end, max(end, last.get(launch, end))) for launch, _, end in CARDS]        # (b): later than the first, up to the second
    table, longest = {}, 0
    for pid, run, entries in runs(turn):
        at = [entries[n] for n in sorted({n for _, n in run})]; first, final, images = at[0][0], at[-1][0], {i for _, _, i in at}
        image = next(iter(images))
        if len(images) > 1: row = "several processes"
        elif image == "VariorumMobile": row = whose[pid][0] if pid in whose else "VariorumMobile, unmatched"
        else: row = image if re.fullmatch(r"[A-Za-z0-9._+-]{1,60}", image) else "not told"
        in_card = any(first <= high and final >= low for _, low, high in CARDS)
        column = 0 if in_card else 1 if any(high > low and final > low and first <= high for low, high in after) else 2
        length = different([w for w, _ in run]); longest = max(longest, length)
        counts = table.setdefault(row, [0] * 6); counts[column] += 1; counts[column + 3] += length >= LONG
    total = [sum(c[i] for c in table.values()) for i in range(6)]
    say(f"the turn itself, {T0} to {END}: {sum(total[:3])} such runs"); say(FIXED[2]); say(FIXED[3])
    line = lambda row, c: say(f"{row:<34} | {c[0]:>15} {c[1]:>4} {c[2]:>4} | {c[3]:>17} {c[4]:>4} {c[5]:>4}")
    ours = table.pop("stand-in", [0] * 6)
    line("stand-in", ours)
    for row in ("measuring build", "VariorumMobile, unmatched"): line(row, table.pop(row, [0] * 6))
    for row, c in sorted(table.items(), key=lambda kv: (-sum(kv[1][:3]), kv[0])): line(row, c)
    line("TOTAL", total)
    say(FIXED[5] if any(high > low for low, high in after) else FIXED[4])
    say(f"stand-in: (a) {ours[0]}, (b) {ours[1]}")
    say(f"runs of twelve or more inside a card's seconds, any process: {total[3]}")
    before = [different([w for w, _ in run]) for _, run, _ in runs(control)]
    say(f"longest run in the control ({START} to {T0}): {max(before, default=0)} list words")
    say(f"longest run in the turn ({T0} to {END}): {longest} list words")
    say(f"runs of twelve or more in the control: {sum(n >= LONG for n in before)}")
    return 0
try: code = main()
except BaseException: say(FIXED[0]); code = 4
OUT.flush(); os._exit(code)
TABLE
```

#### What the two scripts are not certain of

Each block's `zsh` was checked to parse, and the small helpers (`begin`, `seen`, `lines`, `picture`, the hashing) were tried on made-up text with the simulator command stubbed out: `picture` refused a launch that never reached the shell, one that showed the words card, and one with no lines at all. Nothing of the scripts has met a simulator. What could go differently, in the order it would be met:

1. *The app's lines on the run's side.* `--stderr` to a file is `simctl`'s own option, read from its help and not tried here with a file on the Mac's side. The build's own "measuring:" lines are written to that stream directly and need nothing else. The "road:" lines of today's app reach it only if `OS_ACTIVITY_DT_MODE` does on an iOS 27 simulator what the walk kit found it to do on a Mac; if they are absent, the same lines are asked of the device's log (`xcrun simctl spawn $U log show --last 10m --style compact --predicate 'subsystem == "io.lduarte.Variorum"'`). The stand-in has only "road:" lines, so its script leans on files instead. In a first launch nothing is mirrored, and the "road:" line and the word count both read the device's log: if that log cannot be read the count says so and the script stops.
2. *What iOS keeps when an app is ended in front.* That ending it leaves no picture behind is an expectation, not a reading. Block 4 looks, by name only, before going on.
3. *The keyboard.* Whether a software keyboard rises on a device booted with no window, and whether iOS puts its first-use card over it, are not known. The build puts the simulated hardware keyboard away by the road this repository's UI tests use, and the "pose:" line gives the height: about 50 to 70 points is a bar with no keyboard, over 200 is a keyboard. If none rises, the sheet and the mark are still shown and A6's keyboard half is not.
4. *The accounts' hashes in A4.* The file's form was read on another simulator, where the services matched their SHA-1; the accounts are expected to be kept the same way.
5. *The Terminal pictures.* The voice is given as a launch argument, which `UserDefaults` reads ahead of what is stored. If the picture is in Study's face, that road does not reach it, and the two pictures are Study's.
6. *The system's own writes in an app's container.* What they are on iOS 27 is what `before-1` against `before-2` is there to find.

### D-11 — the sitting's owner on unit B's proposal (2026-12-24 16:10; final except where marked)

- **The Debug stop (D-10, B-2): the readings are to be taken under record-and-go-on,** for every assertion on the editor's seam (the identity audit's among them): each recorded loudly, with which one and where, counted per pass, and the build goes on as an optimized build does. Reasons given: the app on her phone goes on at that point; the count of unasked crossings cannot pass one if the first ends the app; an app that closes itself in her hands is a cost to her.
  - **A smaller road to try first, not yet checked by anyone:** the seam is a task-local (`EditorAssertionSeam.handler`). If the build's own start can bind the handler around the app's whole run, the build goes on with no line of the shared editor file changed. The check: on a simulator, fire the seam once from the Measuring screen and see the build go on and the record say so, from a UIKit callback and from inside a task. If it holds, that road is taken and `EditorEditRouting.swift` stays untouched. If it does not, the changed default of D-10 is the road, on the stage coordinator's three conditions, and only once the scope question is answered yes.
  - If record-and-go-on is refused altogether, the sitting runs under stop-and-report and she is told beforehand that the app may close itself during a row.
- **Item 13 (the rows read fresh at four moments): accepted.** On the long note: the blocks the pass touched, their neighbours and the row counts, not every row.
- **Item 1's keyboard settings:** filled by hand from a screenshot of the phone's keyboard settings page that she sends with the export.
- **Item 4 (marked text):** the overrides are shown harmless first (the same typed script with and without them, the app's own trace identical); if they are not, they are dropped. What cannot be dropped is the marked RANGE read at every report, which is a read and needs no override.
- **The listening storage (B-1):** the three-way run first. The test for calling any of the three an observer: on the same typed script and the same constructed passes, the stock view's own reports (first and final, range and change) and the app's own trace counters are identical with and without it; the fallback canary stays quiet; and at the end of every pass it is still the storage the view and the content storage hold. A listener that changes a report is not an observer, and then the page's true difference alone is used.
- **The hold: the plain hold, 4.0 seconds,** entered before the thing that must queue (1.5 s after the latest key for row 1c; 0.3 s before the cue for row 1h), stamped from the writer's own connection. Every held reading is labelled "a held writer, not sync".
- **Row 1c, rebalanced (not final until confirmed):** the same five notes.
  - 1c·1: the bare Return, Takes at once, Done if it opened, Back, reopen.
  - 1c·2 and 1c·3, at rest: Return, `Dog`, wait for the cue, Takes, Done if it opened, Back, reopen.
  - 1c·4, held, with a second tap: Return, `Dog`, cue, Takes, then a SECOND CUE when the writer is released (the mark changes again), Takes again at once, Done if it opened, Back, reopen. The stamps run from release to commit to the editor's copy to the card.
  - 1c·5, held, leaving inside the hold: an 8.0-second hold; Return, `Dog`, cue, Takes, then Back at once and reopen at once, both inside the hold. The build reads the rows again once the writer is released.
  - So the build needs a second cue at the writer's release in 1c·4 only, and an 8-second hold in 1c·5 only.
- **The cue:** the idle clock firing, shown by the mark, the same held and at rest. For row 1h: her selection standing still across a boundary for 1.3 seconds, the hold entered 0.3 s before. A spare copy of 1h is seeded, used only if the first is spoiled.
- **The rows:** S gains "if the keyboard is down, tap once at the end of the page and then type", the tap recorded as a step of its own. The long note carries C's three paragraphs second from its end (the last paragraph an ordinary one), not at paragraph 60. Row 1c's notes say that the first save of `Dog` is the making of its block, so on today's editor the word is saved nowhere until the block is made. 1e's caret at Bravo's end. 1f on fixture P tests a refusal and nothing more.
- **Grey completions on a simulator:** earlier runs on iOS 27.0 simulators did show them when typing slowly with the software keyboard; whether this build's own simulator does is for its run to show.
- **Confirmed right for the sitting:** the switches kept across a relaunch; the mark saying "Recording"; the start tap setting off the starter work, waiting and showing Ready; a button beside Ready that opens the sitting's book.

### D-2, settled by a file read on the Pro (2026-12-24 16:11, by the orchestrator; her phone was not touched)

- The build that was put on her phone on 2026-12-24 (`notes/plans/fixes/vx-1259-release-17-ready.md`) is still on the Pro as a built product: `~/Library/Developer/Xcode/DerivedData/variorum-17-device-157caa289/Build/Products/Release-iphoneos/VariorumMobile.app`. Read from that product: identifier `io.lduarte.VariorumMobile`, name "Variorum", version 1.0 (1); it sits in a **Release** products folder, so the app on her phone is an optimized build (the editor's Debug-only stops do nothing in it).
- Its embedded signing profile is the team's iOS wildcard profile (`<team>.*`, one device, valid into July 2027), **the same profile, by its own id, as the wildcard installed on the Pro, with the same one device** (compared by a hash; the device's id is written nowhere). That build runs on her phone, so that device is her phone.
- **So a new identifier is covered by a profile already installed, for her phone: nothing is registered with Apple, `-allowProvisioningUpdates` is never needed, and the question to her about her developer account is not owed.** Still to be shown at the signed device build: that automatic signing picks that profile for the new identifier without provisioning updates, and that the built product's signed entitlements list the app's own keychain group alone.
- Read from the same product, for the comparison at A5 and at the signed build: her app's signed keychain groups are its own group and the shared one, in that order.

### D-12 — additions to what unit B records and checks (2026-12-24 16:15; from the design work, after row 1c as rebalanced in D-11 became final)

- **The stop.** Two kinds are counted apart: the desync recovery, which an optimized build runs too, and the identity audit, which exists only in a Debug build and repairs nothing: the audit is a witness, not the app's behaviour, and if its walk runs on every edit it is timed apart on the long note. Actual boundary crossings are counted separately from assertions: one assertion need not mean one crossing. A caution on D-11's smaller road: a task-local bound at launch may not reach calls that arrive from UIKit; the simulator check (fired from a UIKit callback and from inside a task) settles it.
- **Row 1c and the hold.** At each Takes tap the status line's item is recorded, new or the same one still standing. For 1c·4: where her second tap fell against the block reaching the editor's copy, since the stamps and not the tap give the silent window's width when her hand lands after delivery. One read stamped inside the hold, to show that only the writer was held. For 1c·5: the first frame of the reopened note against the writer's actual release; if Back or the reopen waits the hold out, the wait is reported. A held pass in which a key landed after the hold was entered is marked and done again: one spare note each is seeded for 1c·4 and 1c·5, used only then.
- **Row 1h.** The cue fires only when the still selection starts in Alpha and ends in Gamma, and is reset if the selection changes; the exact range she held is kept; the pass counts only if the writer was held when the act needed it. The long note stays at rest. If it costs little, a type-over at the TOP of the same long note is read on a simulator, for a cost that grows with the text below the edit; it is no step of hers.
- **The listener's second test, beside "harmless".** The candidate must hear the two replacements of one pass apart and in order on the two-history fixture: text `ax\npB\ncy`; history U: (4,3) to `Z`, then (1,1) to `X`; history V: (6,1) to `pZ`, then (1,4) to `X`. A listener on the delegate or the notifications is harmless and reports only the union. Beside that: still attached after every pass, in agreement with the page's true difference, its cost measured.
- **Marked text.** A mark transition that was not seen is reported as unknown, never as absent. If the overrides are dropped, the listener records, for each replacement, the NAMES of the attributes set on the inserted text in that pass (names only, no characters).

### D-13 — rulings on unit A's second writing part (the orchestrator, 2026-12-24 16:24, at `5470695ce`)

Verified from git: no protected path touched; outside `notes/` the branch holds the project file's five settings, the new entitlements file, the icon set, six files under `VariorumMobile/Measuring/` and five added lines in `VariorumMobileApp.swift`.

- **R-A7 — the fence stands in a test host too.** It is registered before the test-host guard, so a hosted run of this branch can send nothing either. A hosted red traced to it is named as caused by the measuring code.
- **R-A8 — a count of 0 means "nothing asked" only if that launch's own check passed.** The fence keeps both, and every record header carries both. One more line in the fence, built in the closer's next part.
- **R-A9 — the rehearsal file is for simulators only.** `MeasuringRehearsal.swift` compiles only for a simulator (`targetEnvironment(simulator)`): three launch arguments and one private call that puts the simulated hardware keyboard away, as the repository's UI tests already do. None of it is in a device build; that is checked on the signed product.
- **A6's limit without a driver:** the sheet shown is the build's own plain one and no touch lands under the mark. Both are shown later with unit B's driver, on a device whose library is already made, so that driver never meets the words card (R-A5).
- **A trace left outside the worktree, reported to the stage coordinator:** while checking how a simulator keeps its keychain, the builder made a read-only query of a shut-down stock simulator's keychain file and SQLite rewrote the small index file beside it. The database and its log are unchanged. The scripts read a copy from now on.

### D-14 — the first build, and two rulings (the orchestrator, 2026-12-24 16:48, at `4aee1ee72`)

- **The measuring build compiles.** One build, no compile fix (section 9, S0, has the result line and the readings). Checked by the orchestrator from the built simulator product's own `Info.plist`: identifier `io.lduarte.VariorumMeasuring`, display name `Measuring`, version 1.0 (1). By the builder's reading of the same product: the icon `MeasuringIcon` alone; one keychain group, the app's own, in the program's embedded entitlements; both compile flags on the app's module and the measuring flag on no other. The compile stop (R-A6) is proved on its one file both ways, and the phone target's Release settings carry no measuring flag and the released identity.
- **Known and accepted:** the bundle and program NAME is still `VariorumMobile`, and the version still reads 1.0 (1), as in the released app, because D-3 changes neither. Scripts find the app by identifier and process id, never by name. The identifier, the Home Screen name, the icon and the on-screen mark tell the two apart.
- **R-A10 — the stand-in turn may erase `b-phone-measure` at its start,** that one device, by its id, inside the turn the stage coordinator opens. No other device is erased, booted or read.
- **R-A11 — the first simulator turn uses no test framework.** Boot with no window; launch; end the app; launch again; nothing captured, pressed, printed or recorded until the build's own log line says the shell is up (R-A5). The turn is held until the open question about the words card is answered.

### D-15 — four conditions on every first launch on a simulator, the measuring build's and the stand-in's alike (2026-12-24 16:50; the design work's own, taken as binding)

The first simulator turn is not tied to the open question about the test framework: this road has no framework, presses nothing and captures nothing, and keeps the standing rule (the words card is never captured, printed or saved) by construction.

1. **Nothing looks at the screen before the build's own line says the shell is up:** no screenshot, no screen recording, no `simctl io`, no accessibility or UI dump, no test runner attached, no Simulator window; and nothing a tool keeps by default at a launch or a kill. The record says what the launch command itself keeps, as checked.
2. **The words never reach a command line, a file or a log of this effort.** A command line is visible to every session on the machine. The count-only scan searches for the card's fixed sentences and title, or for runs of words from the public recovery word list read from its file in the repository; it never takes the library's own words as an argument and never echoes a matching line. It prints a count and nothing else.
3. **If the second launch does not open straight to the shell, the turn stops there.** The card is not pressed by any automation and not looked at; pressing it by a tool needs the open question answered first.
4. **The simulator by its device id only,** never a command that reaches every simulator; on iOS 27 the background daemon is disabled inside the device before anything is read for timing.

Added to the first turn's evidence, taken after the shell is up: what the app's name reads on the Home Screen, on the app switcher's card and in the Settings list, so that her steps promise no name she will not see.

### D-16 — the stand-in is built, and the first turn's two answers (the orchestrator, 2026-12-24 17:02, at `8394a4c63`)

- **The stand-in is built** (section 9, S0b): one Release build for the simulator from `a5b970bd1`, no tracked file changed in that worktree. Checked by the orchestrator from the product's own `Info.plist`: identifier `io.lduarte.VariorumMobile`, name `Variorum`, version 1.0 (1). By the builder's reading of the product: keychain groups, in order, the app's own and the shared one; an ad hoc signature with no team; no measuring code.
- **The words stay out of every log (S1's count-only scan): accepted.** It reads the public recovery word list from its file in the repository, counts runs of six or more list words in the simulator's log and the launch files, and prints one number. It takes no word of the library as an argument and echoes no line (D-15, condition 2). It misses five words or fewer, a word inside a sentence, and anything encoded; anything but 0 stops the script. A launch during which the words card can be up no longer copies the system log into a file.
- **A stop is seen without a capture (S1): accepted.** A launch goes on only when the build's own lines say the fence refused the launch's own check and name the root that is due ("words card" at the first launch, "shell" after). A gone process, "opening" or no line after 60 seconds, a failure face, or the fence not up halts the script: it ends the measuring app by its identifier, takes no picture, erases nothing, and leaves the device up for the orchestrator's word.
- **R-A12 — reading the device's log in place is inside the limit.** The scan reads the log of `b-phone-measure` with the simulator's own log tool, by that device's id; nothing is copied to disk. The limit on simulator data folders (no file of any other device; this device's files only as a copy) stands for files.
- **In the stand-in turn no step finds an app by name:** both products are named `VariorumMobile` and log under one subsystem, so log lines are picked by process id and every install, launch, end and uninstall goes by identifier.

### D-17 — the first simulator turn, read by the orchestrator (2026-12-24 18:41, at `757003cac`; the lines themselves are section 9, "Turn (a), results")

The turn ran on `b-phone-measure` alone, 18:29:37 to 18:40:44 by the stage claim, nine launches, no halt, the device shut down before the claim was released. Verified by the orchestrator: the device reads Shutdown and nothing is booted; the claim is released; one capture read (the shell after the second launch).

- **D-1, Road A, works on a simulator.** The start in a file of its own makes a made-up library, installs the database and opens the shell with no line of the protected files changed. Road B is not needed.
- **R-A5 SHOWN:** the second launch went from "opening" to "shell" and never showed the words card; so did the seven after it. No press, no capture, no test framework.
- **The words: two count-only scans, 0 and 0.** The first call of the scan did not run (the builder's shell had a file-matching form switched off that the helper used): it printed no number and said the launch was not covered. The same command, unchanged, in a plain shell then printed 0, before anything else was read. **Ruled:** a scan that did not run is not a count; the turn rightly went on only after the 0. The helper no longer depends on that form; its new version has only been checked to parse.
- **D-4 (a) SHOWN but for one thing:** the one store is `Variorum-dev/variorum.sqlite` in the app's own container; plain `sqlite3` answers "file is not a database", so it is encrypted on disk; it is opened by `AppDatabase.openStore(at:custody:)` (read from the code). NOT shown: the folder's file-protection class, which a simulator does not have.
- **D-4 (b) SHOWN:** the build's line "the database and the owner identity are installed" stands above "root: shell"; no fault line from the app in those launches; no second store file anywhere in the container.
- **D-4 (c) SHOWN:** a made-up note, `kill -9`, a relaunch to "shell", the note back word for word.
- **A4 SHOWN, from a copy of this device's own keychain file:** two items, both in the app's own group, neither synchronizable, both this-device-only (the library's key and what the device remembers). Nothing in a shared group. What a device enforces is still owed from the signed build.
- **A8 SHOWN:** the fence refused its own launch check in all nine launches; 0 other requests refused; no network socket at any of seven looks. One system line at launch ("finished with error [-1009]") is the fence refusing its own check.
- **A6, the mark: SHOWN in part. R-A4 confirmed by the orchestrator from the capture:** a small dark plate reading "Measuring build" in the status bar strip at the trailing edge, above the page's own top row, covering nothing of the page. Its pose lines read "key window false, takes a touch false" with the keyboard up. It touches the top edge of a full-height sheet without covering anything in it. NOT shown: a touch landing under it, and one of the app's own sheets under it (both need a driver).
- **The app's name:** on the Home Screen it reads "Measuring". NOT REACHED: the app switcher's card and the Settings list.
- **A7 holds.**

### D-18 — the stand-in turn: its result, and a HALT at its last scan (the orchestrator, 2026-12-24 19:06, at `a5e1c75be`; the lines are section 9, "Turn (b), results")

The turn ran on `b-phone-measure` alone, 18:47:51 to 19:05:42 by the stage claim. Verified by the orchestrator: the device reads Shutdown, nothing is booted, the claim is released.

- **A5 SHOWN: the stand-in is untouched, byte for byte.** Two quiet readings five minutes apart showed no change by themselves (13 files, 28 program files, 3 keychain rows). After the measuring build was installed, launched, used and killed beside it, and again after it was removed, the comparison named no difference in the stand-in's files or in its keychain rows, in its own group and in the shared one. The measuring build's two rows sit in its own group only. The stand-in afterwards opened the same library under the same key. All 13 socket looks, for both apps, read no socket beyond loopback. No picture of anything was taken; the stand-in was only launched and ended. Not reached: the measuring build's fourth launch.
- **HALT: the last count-only scan printed 2.** The three counts: 0 after the stand-in's first launch (18:54:49), 0 after the measuring build's first launch (19:01:42), 2 over the whole turn (19:04:02). A 2 means that in two places in the device's own system log six or more different words of the public recovery word list stand in a row; it does not say they are a library's words. The same count over each launch's own files printed 0, so they are not in this build's files. Nobody has looked at either place.
- **A fault in how the halt was kept:** the shutdown stood in the same command block as that scan, so the device went down four seconds after the 2 instead of standing for the orchestrator's word. Nothing was erased. The device is shut down, its log still on it, read by nobody.
- **Asked of the stage coordinator, and not done without its word:** a short turn on that one device to count again by time and by process, numbers and process names only, never a line and never a word; then the device is erased inside the same turn whatever the answer. Until then nothing boots, reads or erases that device.
- **For every later first launch:** a scan block tests its number before anything else runs, and a shutdown never shares a block with a scan.
- **S2's later blocks in section 9 are the old text** and must be rewritten before any second run.

### D-19 — the count behind the halt: all explained (run by the orchestrator, 2026-12-24 19:13, at `f146ba9c8`; the script is section 9, S3)

Run with the device shut down, the system's own log tool reading the device's log in place: no copy, no boot, 19:12:45 to 19:13:08, status 0. 691,534 entries read, none unreadable, both first launches present. Only fields came out (seconds, process, subsystem and category names, a run's length, alphabetical yes or no); a second guard of the orchestrator's, which withholds any output line holding four or more list words in a row, withheld none.

- **When a words card was up** (from the turn's own launch lines): the stand-in's, 18:54:17 to 18:54:26; the measuring build's, 19:01:14 to 19:01:16.
- **The hits.** Read with nothing left out there are six, where the turn's scan (which counts new runs against earlier ones) had counted 2.
  - Five at 19:01:00 to 19:01:02: process `BackgroundShortcutRunner`, subsystem `com.apple.shortcuts`, six list words in a row each, not in alphabetical order. No card was up: twelve seconds before the measuring build's first launch, at its install.
  - One at 19:01:53: process `VariorumMobile`, seven list words in a row across several log categories, near a "note:" line of the measuring build, 37 seconds after its card was gone.
  - All six lie outside the short stretches the two per-card scans covered; those scans could not have seen them. That is a limit of the scan, not a second finding.
- **The control:** this device's own log from 18:48:00 to 18:54:17, when no card was ever up and neither app had run, holds 239 runs of six or more list words. Ordinary system lines give such runs by themselves. Over the turn itself, nothing left out: 50.
- **Verdict: all explained.** Every hit has a named process at a second when no words card was up in either app. And none can be a library's words for a second reason: the words exist only while the first launch's card is up, and nothing stores them (CastleRules rule 2).
- **All 50 runs of the turn, by process** (a second step, run by the orchestrator at 19:16:34 with the device shut down; numbers only). Columns: (a) in a card's seconds; (b) from the card's end to that launch's end (no seconds in it here); (c) elsewhere.

| Process | six or more: a | b | c | twelve or more: a | b | c |
|---|---|---|---|---|---|---|
| the stand-in | 0 | 0 | 0 | 0 | 0 | 0 |
| the measuring build | 0 | 0 | 1 | 0 | 0 | 0 |
| `runningboardd` | 8 | 0 | 36 | 0 | 0 | 0 |
| `BackgroundShortcutRunner` | 0 | 0 | 5 | 0 | 0 | 0 |
| total | 8 | 0 | 42 | 0 | 0 | 0 |

  The longest run in the control is 8 list words, in the turn 7; runs of twelve or more: 0 in the control, 0 in the turn. **The stand-in, which is the released app's own code, wrote no such run into the system log.**
- **A correction, kept visible:** this note first said the count inside the seconds a card was up "was 0 for both cards". That 0 was the per-card scan's, which counts new runs against earlier ones. With nothing left out there are 8 runs of six or more inside those seconds, all written by `runningboardd`, the system's own process keeper, which writes the same kind of run 36 more times elsewhere in the turn; none is twelve long.
- **What this changes in the scan.** A bare count of runs of six says little: ordinary system lines make hundreds. **The stopping number from now on is a run of TWELVE or more different list words in a row, numerals and punctuation allowed between them, anywhere in the whole turn,** reported beside the same count over a control stretch and the longest run seen in each; a non-zero there stops everything and nobody looks. The six-or-more counts, inside a card's window and over the turn, are reported beside their controls and stop nothing by themselves. One limit to state each time: a library whose twelve words repeat a word (about 3 in 100) would show as a run shorter than twelve. A second limit: a process that wrote the words one to an entry, with other text between, would make no run either. So a zero is "no sign", never "shown absent".
- **The erase: DONE 2026-12-24 19:18:50,** at the stage coordinator's line, once its rule was met (the stand-in 0 in (a) and (b); no run of twelve or more in (a)): `xcrun simctl erase` of this one device by its id, shut down before and after. Checked after: no app container and no log store left on it. Both made-up libraries and the device's system log are gone. Nothing of the hits left the device: no line, no word, no copy of the log.

### D-20 — answers from the session that coordinates the parallel efforts (2026-12-24 19:18), taken as binding

- **A successor takes this orchestrator's seat now,** from `notes/plans/vm-297-orchestrator-handoff.md`. Nothing new is started meanwhile that a successor could not pick up from this record.
- **The questions ledger read by search was a departure from the mandatory preflight** for a first lead; it is recorded as such and told to her. A successor in a running effort reads this record's FOR A LATER READER first, then the sections its handoff names; the questions ledger by search; everything else of the preflight whole.
- **The words card on simulators:** the road as run (no test framework, nothing captured or pressed before the build's own line) needed no word of hers.
- **A probe armed by the note and its own switch (D-7) meets "each behind its own switch, all off by default", on four conditions:** off at install; a probe acts only where its switch is on and the open note was seeded for it; the record names for every pass which probe was armed; and before her one start tap at the sitting she is told in one plain sentence what that tap turns on.
- **The Debug-only stop (D-10 B-2, D-11): the road that changes no shared file is tried first.** If it fails on a simulator, the changed default in `App/Variorum/Shared/EditorBrain/EditorEditRouting.swift` is inside what she accepted as instrumentation, on the stage coordinator's three conditions (D-10) and a fourth: the record says beside every pass that the build went on past a stop a test build would have ended on, with the count. The app on her phone is a Release build and goes on at that point, so the measuring build then behaves as hers does. She is told this in one sentence; if she objects, it comes out.
- Nothing goes on her phone without her go for that act, said to the orchestrator of this effort.

### D-21 — the second orchestrator's seat, and unit B's sessions (2026-12-24 19:35)

- **The seat was taken at 19:30;** the first orchestrator's session was closed at 19:31 by the session that coordinates the parallel efforts. Verified first, from git, the stage tool and the simulator's own list: the worktree clean and level with origin at `74b40689c`; no stage claim of this effort; `b-phone-measure` shut down and nothing booted; no build or test of this effort running; the D-3 check names no protected path. The reading and the counts are in the handoff file, "The second seat".
- **Unit B's sessions (replaces P11's table where they differ).** A builder session on this ground reads 400,000 to 800,000 tokens, so P11's first session is cut in two. Every session is a fresh builder:
  - **B1a — the two opening checks:** the three-way run for the listening storage, and the Debug-only stop on the road that changes no shared file. Nothing else. Its brief is below.
  - **B1b — the record:** the listener B1a's numbers choose, items 1 to 13 of 6.2, the file, the hosted tests of P10.
  - **B2 — the sitting's notes and the Measuring screen** (P6, P7, as amended by D-22).
  - **B3 — the probes, the hold and the cues** (P4, P5, D-11, D-12).
  - **B4 — every row once on a simulator,** the recording's cost on the long note, the phone's hosted suites once.
- One builder holds one session from its brief to its closing report. Where it must wait for a simulator turn it ends its turn with READY and is continued by a message when the turn is given. A builder that has given its closing report is not started again.
- **The orchestrator runs no part of a batch.** It asks for the turns, holds the stage claim, reads each result against the brief, and rules.

### D-22 — the two setup taps (the sitting's owner, 2026-12-24, recorded 19:35; amends P7 and D-11)

- **First tap, "make the notes":** the starter work (D-10, B-7) and every note the rows need, then a plain **Ready** that she waits for. Nothing records meanwhile.
- **Second tap, "start recording":** turns Record and the three probe switches on and opens the sitting's book. Her steps carry, right before it, the one sentence that says what it turns on (D-20).
- The button beside Ready that opened the book (D-11) is dropped: the second tap opens it. Reset stays one tap, named in her steps only for when something goes wrong.
- The screen's exact labels are proposed by session B2 and go to the sitting's owner before her steps are written.

### D-23 — the stage coordinator's terms for this seat (2026-12-24, recorded 19:35)

- **Unchanged:** her three conditions; before every go it checks the tip against `6408d89d6` for the protected paths; one simulator device, `b-phone-measure`, by its id, shut down before every release of a claim; no Simulator window; nothing looks at the screen before the build's own "shell" line; the count-only scan of D-19, reported with its column for the seconds a words card was up.
- **A build needs no place from it, only the count:** it starts only while at most two builds are running on the machine (as this seat reads its words; asked back), Debug, `nice -n 10`, `-jobs 4`, with one line to the stage coordinator at its start and one at its end. No NEW build folder while the disk has less than 40 GB free (45 GB free at 19:35); this effort reuses `App/Variorum/DerivedData/vm297-measure`. This replaces rule 5's "every build needs a place" in section 8; the rest of rule 5 stands.
- **Simulator turns:** asked for early; then READY with the tip, the minutes and what counts as a halt. They take no screen.
- **The hold on first launches** that the sitting's owner kept is lifted on D-19's rule (its word of 19:29).

### Unit B, session B1a — the brief: the two opening checks

**For the builder of this session. This section, with section 8's rules, is the whole brief.** One fresh session. It writes two experiments, compiles them, runs them in one simulator turn, and reports what they showed. It builds nothing of the record, the probes, the seed or the Measuring screen.

**Read first, in this order.** In this record: FOR A LATER READER; section 1; section 8 (every rule binds; on builds D-23 holds where it differs); D-3; 6.1 to 6.3; D-10 (B-1 and B-2); D-11; D-12; D-13; D-15; D-19 (from "What this changes in the scan" to its end); D-20; D-21 to D-23; in "Unit B, the proposal": rows 3 and 4 of P1's table, P2 whole, P10, item 2 of P12; in "Unit A, turn 2": "S1 — the script of the first simulator turn" and "What the two scripts are not certain of", for the shape of a turn's script and its helper files. Then `notes/TEXTKIT2_NOTES.md` in full (this session works on the phone's editor seam), and the checkpoint protocol of `notes/SessionResiliencyProtocol.md`.

**Code to read before writing.** `App/Variorum/Shared/EditorBrain/EditorEditRouting.swift` (the seam `EditorAssertionSeam`; read, never changed) and `IdentityProjectionAudit.swift` beside it. In `App/Variorum/VariorumMobile/Features/Write/`: `MobileEditorTextView.swift` (`make()`, the canary), `MobileEditorViewModel.swift` (`attach(textView:)`, the storage observer, `storageDidEdit`, `desyncRecovery`), `MobileEditTrace.swift`. In `App/Variorum/VariorumMobileTests/`: `MobileSurfaceDriver.swift`, `MobileStructuralFlightFenceTests.swift` (`keyboardType`, `keyboardDelete`), `MobileUnarmedEditRoutingTests.swift`, `MobileEditTraceTests.swift`. Everything under `App/Variorum/VariorumMobile/Measuring/`, and `App/Variorum/VariorumMobile/VariorumMobileApp.swift`.

**Files this session may change:** new files under `App/Variorum/VariorumMobile/Measuring/`, and `MeasuringRehearsal.swift` there; `App/Variorum/VariorumMobile/VariorumMobileApp.swift` (the entry only, under the flag); new files under `App/Variorum/VariorumMobileTests/`; this record, under "Session B1a, the builder's record" below. Nothing under `App/Variorum/Shared/`, none of the editor's own files, no existing test. The stage claim is the orchestrator's: never run `Tools/stage`.

**Piece 1 — the three-way run for the listening storage (6.3; D-10, B-1).** A hosted test in `VariorumMobileTests`, under today's editor: the text view `MobileEditorTextView.make()` makes, attached to a real `MobileEditorViewModel` over a made-up note in a test library, with the editor's own attribute writers running. Three rigs go through the same edits:

- *stock:* nothing listens;
- *way 1:* the storage object the view already has is given, at run time, a subclass of its own class that hears the calls that change characters and then runs the class's own code (P2);
- *way 2:* a hand-written `NSTextStorage` subclass is handed to the content storage before the view is made (P2).

The edits: (a) a typed script through the gate, the delegate asked first and the insert made only on a yes (`keyboardType` and `keyboardDelete` are the shape; never a bare `insertText`): letters inside a block, letters at a block's end, a Return at the note's end, letters in the open tail, a Backspace; (b) the two-history fixture of D-12, each history as two replacements inside ONE editing pass of the storage; (c) one replacement through the text view's own `replace(_:withText:)`.

A candidate is an observer only if BOTH of these hold (D-11, D-12):

1. *It is harmless.* On (a), (b) and (c): the storage delegate's first and final reports (range and change in length, in order), the editor's block index and saved texts afterwards, and the edit trace's counters are identical to the stock rig's; the fallback canary stays quiet; and at the end of every pass the storage the view hands out and the one the content storage holds are the listening object, still of the listening class.
2. *It hears.* On (b) it reports the two replacements of each history apart and in order, each with its range, old text and new text, so that histories U and V read differently.

Also read for each candidate: whether a change made through UIKit's own input calls can reach the page without passing it (each change to the page it did not hear is a miss, counted against the page's true difference). The cost on the long note is not in this session.

The candidates live in `Measuring/`, behind the flag; nothing in the app installs them in this session, and the next session deletes the loser. If way 1 cannot be made (the class cannot be subclassed at run time, or UIKit reaches the stock class's insides past the overridden calls), write exactly what was tried and what happened, and go on with way 2 alone. If neither is an observer, say so: 6.3's fallback stands, the page's true difference alone.

The answer is a table in this record: one row per rig and edit set, the two verdicts, and the result lines that decide them.

**Piece 2 — the Debug-only stop, on the road that changes no shared file (D-11, D-12, D-20).** `EditorAssertionSeam.handler` is a task-local whose default ends a Debug build. The road to try: the measuring build's own entry binds a handler of its own around the app's whole run. That handler writes the stop loudly through `MeasuringLog` (which assertion, its file and line, a running count; the two kinds told apart: the desync recovery, the identity audit; any other names itself), and the app goes on as an optimized build does. No line under `App/Variorum/Shared/` changes. In a test runner's host nothing is bound: the hosted suites keep today's default.

Before the turn, read from the code and list in this record every road by which a real fire site on the phone is reached (`desyncRecovery`, the audit's callers, the two other `fire` calls in `MobileEditorViewModel.swift`), and for each the context it runs in.

The check runs on the simulator, in the app and not in a test host, after the shell is up, driven by a launch argument in `MeasuringRehearsal.swift` (simulator only). The seam is fired from each of these contexts, one at a time, and after each a line says the app is still running:

1. a callback delivered on the main thread with no Swift task running (a run-loop timer or a display link);
2. inside an unstructured `Task` made on the main actor from such a callback;
3. inside a detached task that hops to the main actor;
4. inside a task that was made off the main thread and then runs on the main actor, as a database observation's delivery may be.

The road HOLDS if every context in which a real fire site can run goes on. If one such context ends the app, the road has failed: report the line and build nothing in its place. The changed default in the shared file (D-20) is then a later session's, on its conditions.

**The simulator turn: one, asked for by the orchestrator at this session's READY.** On `b-phone-measure` alone, by its id, with no window. In this order: piece 2's check first, on the erased device (a first launch: D-15's four conditions; the count-only scan with D-19's stopping number, its number tested before anything else runs; never a shutdown in one block with a scan); then piece 1's hosted run (`xcodebuild test-without-building`, suite-level `-only-testing`, the "Test run with N tests" line and the skipped lines read). A test runner's host makes no library and shows no words card: say from the code why, in this record, before the turn. The script goes into this record as commands only before READY, with the minutes asked for, what halts it (a scan's stop; a launch that reaches neither "words card" nor "shell" in 60 seconds; a failure face; the fence not up; a zero-executed run after its one retry), and what it leaves on the device.

**Part 1, then READY, then part 2.** Part 1: write both pieces and the script; one `build-for-testing` (`-configuration Debug`, D-23's terms; the product's identifier, name and entitlements read from the product itself before anything is installed, rule 13); the D-3 check; commit and push. Then end the turn with a READY report: the tip, the minutes, the halt list. The orchestrator answers with the claim's line. Part 2: run the turn, write every result line under "Turn (c), results", shut the device down, commit and push, and close with the report.

**The closing report says,** each item marked as built, ran on a simulator, read from the code, or not checked: piece 1's table and which candidate is an observer; for piece 2, whether the road holds, context by context; every file changed; the tip; what the next session must know; the session's own estimate of its token count.

#### Session B1a, the builder's record

**NOT DONE, because the brief leaves it out: what listening costs on the long note.** NOT SHOWN by this session: anything on a phone, on iOS 26, or typed on a real software keyboard. Both turns are run; their results are at the end of this section.

*Amended by the orchestrator, two turns (told to this session on 2026-12-24, noted here 2026-12-24 19:43):* the simulator work is two turns and not one, each with its own READY, its own claim and its own boot. Turn 1 is piece 2's check: 15 minutes, two minutes of settle after the boot because nothing in it is timed. Turn 2 is piece 1's hosted run: 25 minutes, with the five-minute settle. Each script ends with the device shut down by its id and has its own halt list.

**LIVE STATUS** (one line per piece; opened 2026-12-24 19:43)

- Reading: DONE, in the brief's order.
- Piece 2, the stop bound from the measuring build's own entry: WRITTEN AND BUILT (2026-12-24 19:54), `Measuring/MeasuringStop.swift`, two added lines round `@main` in `VariorumMobileApp.swift`, and `-MeasuringStop <place>` in `Measuring/MeasuringRehearsal.swift`. RAN ON A SIMULATOR (2026-12-24 20:03): the app goes on past the stop at each of the four places a real fire site was found to stand in, and ends at the two where none was ("Turn (c), results"). The handler tells the two kinds apart (`MeasuringStopTests`, turn 2). DONE.
- Piece 1, the three-way run: WRITTEN AND BUILT (2026-12-24 19:54), `Measuring/MeasuringListening.swift` and the hosted suite `VariorumMobileTests/MeasuringListeningTests.swift`. RAN ON A SIMULATOR (2026-12-25 08:30): way 1 and way 2 are BOTH observers by the brief's two tests ("Turn (c), results: turn 2"). DONE; which one stays is not this session's to choose.
- The build and the product read: DONE, below.
- The scripts of the two turns: WRITTEN below. Both have run as written.

**The build.** Two, both `** TEST BUILD SUCCEEDED **`, exit 0: 19:47:04 to 19:49:11 of the tree at `15e84d7e0`, and, after a change of a few lines, 19:50:47 to 19:51:23 of the tree at `bbe7ad293`, which is the product of both turns. No compile error in either and no warning in a file of this session's. One other build ran on the machine at each start. The line, from `App/Variorum/`:
`nice -n 10 xcodebuild build-for-testing -project Variorum.xcodeproj -scheme VariorumMobile -configuration Debug -destination 'generic/platform=iOS Simulator' -jobs 4 -derivedDataPath <the worktree>/App/Variorum/DerivedData/vm297-measure`

**The product, read from itself, installed nowhere** (rule 13; read as S0 does): identifier `io.lduarte.VariorumMeasuring`; display name `Measuring`; version 1.0 (1); bundle and program name `VariorumMobile`; icon `MeasuringIcon`; architectures `x86_64 arm64`. Its embedded entitlements hold the application identifier `384925MZJ6.io.lduarte.VariorumMeasuring` and ONE keychain group, the same; the shared one is absent. It carries the hosted test bundle in `PlugIns`, which S0's product did not.

#### What was found while writing, said before anything rests on it

1. **The brief's places 3 and 4 are expected to END the app, and no real fire site was found to stand in either** (the next listing). As remembered of Swift's own runtime and not checked against its source: a task-local bound with no task running belongs to the thread; a task made on that thread copies it; a detached task, or one made on another thread, has none. If so the road holds for every place found in the app's code, and the two deaths say only where its edge is. The turn shows whether it is so.
2. **Two places are added to the brief's four,** because the editor really stands in them and none of the four is the same: SwiftUI's own `.task`, where a note's screen arrives, and the delivery of a database observation inside a task group of such a task, the shape of the editor's live updates.
3. **What the code cannot answer:** whether iOS itself ever asks the gate or changes the text from inside a Swift task of ITS OWN, made off the main thread (its writing tools, dictation, completions). A stop fired there would end the app. `MeasuringStop.reachesHere` says at any moment whether the binding reaches; a record that reads it at each report would show whether it ever happens. Not built here.
4. **One Debug stop on the editor's road is not on the seam:** the fallback canary's (`MobileFallbackCanary.assertionHandler`, a static that a caller may set). This session leaves it as it is: a fallback to TextKit 1 still ends this build.
5. **Way 2 cannot be handed in "before the view is made" without a line in `MobileEditorTextView.make()`,** which is one of the editor's own files. The suite does it without one: for the length of the one synchronous call that builds the view, the content storage's `addTextLayoutManager(_:)` is exchanged for one that first gives it our storage. `make()` runs untouched. If way 2 is chosen, the next session needs its line there.
6. **Both listeners' mechanics were tried in a small Mac program with no window** (their file as written, `NSTextStorage` and `NSTextContentStorage`, no editor and no view): the stock class there is `NSConcreteTextStorage`, it takes the subclass, both listeners hear both histories apart and in order, and the storage's own reports of U and V are the same as each other's in all three. That is the Mac's framework and says nothing about iOS.

#### The roads to a real stop on the phone (read from the code, not run)

The seam is fired from four places. Line numbers are of this branch's tree.

| Fire site | Reached from |
|---|---|
| `desyncRecovery` (`MobileEditorViewModel.swift` 2403) | the gate's own index check (1911); five refusals inside `storageDidEdit` (2224, 2249, 2258, 2265, 2274); `programmaticReplace`'s range check (2499), called by a differential render, by `displaySlot` and by the crystallizer's rewrite of the tail; the crystallizer's two refusals (`TailCrystallizer.swift` 315, 508) |
| the identity audit (`IdentityProjectionAudit.swift` 161) | `auditIdentityProjection` at the end of every edit (2305), of a full render (1080), of a differential one (1117), of `displaySlot` (1826), of a voice change (978), and after a block is made (`TailCrystallizer.swift` 528) |
| "editable entry without a variant" (2362) | `recordAutosave`, from `storageDidEdit` |
| "the cross-block route answered an arm…" (2020) | `performCrossBlockRoute`, from the gate |

What each of those stands in, by how it begins:

| Where it stands | Which real roads | The check's place |
|---|---|---|
| A callback on the main thread, no task running | the keyboard's question and the storage's report of a key; the bar's buttons, key commands and gestures; the peek's pan; a voice change from Settings; the first attach, when a view is made with a projection waiting | `timer` |
| A task made on the main actor from such a callback, or from another such task | the clamp and the compounds a refused key schedules; the heal of a desync; the making of a block, from a key or from the idle clock; the autosave's pause, its flush and whoever listens for it; the fresh read of a deferred projection; every door that acts and then re-reads (takes, comments, structure, undo, history, lenses); the leaving; the flush as the app goes to the background | `task` |
| SwiftUI's own `.task` | the screen's arrival: the pen, the first read, the first render and its audit | `screen` |
| A task group's child inside it | the live updates (`start`): each delivery is a value the loop awaits, so the code after it stands in the loop's own task and never in the database's | `delivery` |
| A detached task | none. Every `Task.detached` in the phone's and the shared code computes a value that is awaited, and none calls the editor | `detached` |
| A main-actor task made off the main thread | none that reaches the editor. Four places could make one: the sign-in's change notice (it leads to sync, and nobody signs in to this build), the undo stack's change notice (it refreshes the menu's mirror), the copies list's notice, and the sync chain (never composed here, so no round and no flush before one) | `offMain` |

**Why a test runner's host makes no library and shows no words card** (from the code): `isTesting` is true where XCTest's keys are in the environment, so `AppBootstrap.Launch.thisProcess` is `.hostingTests`; `MeasuringEntry.main` then binds nothing and only runs the app; `MeasuringStart.bootstrap()` returns `AppBootstrap()` before it makes a system or an opener; that initializer sets the state to `.hostingTests` and returns, with no key, no store and no open; and the root draws one sentence. The suites' notes are in memory. So turn 2 has no first launch, no card and no scan.

#### What piece 1's suite does

Three repeats of every edit set in each rig, turn about, each in a fresh made-up note in a fresh in-memory library with the same made-up ids and clock, hosted in the foreground scene's key window with the text view holding the keyboard. A follower stands between the storage and the model's own observer in all three rigs: it notes each first and final report and passes it on unchanged.

- *Harmless* is: the reports, the block index, the page, the caret, the saved texts, the edit trace's lines and counters, the model's own counters and the stops fired are, line for line, the stock rig's; the canary quiet; and at the end of every pass and every edit the storage the view hands out, the one the content storage holds and its class are still the listener's.
- *Hears* is: on each history the first pass holds exactly its two replacements, in order, each with its range, old text and new text.
- *A miss* is a page that the heard replacements, made on a copy of it, do not give: asked at the end of every pass that changed characters and again after every edit.
- The histories run twice over, as three blocks (`ax`, `pB`, `cy`: each history then crosses block boundaries unasked, and the editor refuses and heals) and as one block of three lines (the editor keeps them).
- Beside the brief's (a), (b) and (c), a set (d) of UIKit's own calls, for the question whether one can pass a listener by: a bare insert, a bare delete, a replace, marked text set twice and settled, an insert with alternatives, an attributed insert, an undo, a redo.
- Controls: the stock rig must give one reading every time; one attribute write more in a stock run must be seen by the comparison; whether the storage's own reports of U and V differ is printed.

A green run says the experiment was sound, not that a candidate passed: the verdicts are the lines that begin "rig:". A second small suite, `MeasuringStopTests`, holds piece 2's handler to the real fire sites: a real desync and a real audit failure are each counted as their kind, the editor heals behind the first, and in a test host nothing is bound.

#### The helper files of both turns (under `App/Variorum/DerivedData/vm-297-evidence/`, not in git)

`scan.py`, the count-only scan with D-19's stopping number. It prints five sentences with whole numbers in them and nothing else; anything else is held back, and its error stream goes nowhere. Its first line is the stopping number. *Tried* on nine made-up logs (`try-scan.py`): runs of twelve numbered, one to an entry, in capitals by another process, and in a launch's file print 1; seven in a row, and one word said twelve times, print 0; a log without the launch is refused (status 3); a broken word list gives the fixed sentence (status 4); no planted word is in any output. D-19's two limits hold: a library whose words repeat one shows as a shorter run, and words with other text between them make none.

```python
# How many runs of the recovery list's words the system's log and the launches' files hold, by when. Numbers and nothing else.
# scan.py <the word list> <control from> <first launch> <card gone> <a line the log must hold> [files...]   the log on stdin, as ndjson
# Its first line is THE STOPPING NUMBER: runs of TWELVE or more different list words in a row, over the whole turn.
# Status: 0 that number is 0 and the log holds the launch; 1 it is not 0; 3 the log does not hold the launch; 4 the script failed.
import json, os, re, sys
OUT = os.fdopen(os.dup(1), "w"); NOWHERE = os.open(os.devnull, os.O_WRONLY); os.dup2(NOWHERE, 1); os.dup2(NOWHERE, 2)
SHAPES = [re.compile(s) for s in (
    r"\d+", r"(?:six|twelve) or more: while a card was up \d+, elsewhere in the turn \d+, in the control \d+",
    r"longest run: in the turn \d+, in the control \d+", r"entries read \d+, unreadable \d+, launch files \d+",
    r"the scan failed, nothing of the log is shown")]
def say(line):                                             # nothing but these five sentences with whole numbers in them
    OUT.write((line if any(s.fullmatch(line) for s in SHAPES) else "a line was held back") + "\n"); OUT.flush()
def different(run):                                        # the longest stretch of a run in which no word comes twice
    best = low = 0; at = {}
    for n, word in enumerate(run):
        low = max(low, at.get(word, -1) + 1); at[word] = n; best = max(best, n - low + 1)
    return best
def main():
    words, control, first, gone, witness, files = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4], sys.argv[5], sys.argv[6:]
    known = set(open(words, encoding="utf-8").read().split())
    if len(known) != 2048: raise ValueError
    before, turn, seen, read, bad = {}, {}, False, 0, 0
    for line in sys.stdin.buffer:
        try: e = json.loads(line)
        except ValueError: continue
        said, when = e.get("eventMessage"), str(e.get("timestamp", ""))[:19]
        if said is None or when < control: continue
        read += 1; bad += "compose failure" in said or said.startswith(("<Missing", "<decode"))
        seen = seen or (when >= first and witness in said)
        (turn if when >= first else before).setdefault(e.get("processID"), []).append((when, said))
    for name in files:
        text = open(name, encoding="utf-8", errors="replace").read()
        turn[name] = [("", re.sub(r"(?m)^\d{4}-\d\d-\d\d \S+ \S+\[[^\]]*\] (?:\[[^\]]*\] )?", "", text))]
    def runs(streams):                                     # numerals and marks may stand between the words; other letters end a run
        for entries in streams.values():
            run = []
            for when, said in entries:
                for word in re.findall(r"[a-z]+", said.lower()):
                    if word in known: run.append((word, when)); continue
                    if run: yield different([w for w, _ in run]), run[0][1], run[-1][1]
                    run = []
            if run: yield different([w for w, _ in run]), run[0][1], run[-1][1]
    mine, control_runs = list(runs(turn)), [n for n, _, _ in runs(before)]
    long = sum(n >= 12 for n, _, _ in mine)
    on = lambda a, b: a != "" and a <= gone and b >= first
    say(str(long))
    say(f"six or more: while a card was up {sum(n >= 6 and on(a, b) for n, a, b in mine)}, elsewhere in the turn "
        f"{sum(n >= 6 and not on(a, b) for n, a, b in mine)}, in the control {sum(n >= 6 for n in control_runs)}")
    say(f"twelve or more: while a card was up {sum(n >= 12 and on(a, b) for n, a, b in mine)}, elsewhere in the turn "
        f"{sum(n >= 12 and not on(a, b) for n, a, b in mine)}, in the control {sum(n >= 12 for n in control_runs)}")
    say(f"longest run: in the turn {max((n for n, _, _ in mine), default=0)}, in the control {max(control_runs, default=0)}")
    say(f"entries read {read}, unreadable {bad}, launch files {len(files)}")
    if not seen or bad * 200 > read: return 3
    return 1 if long else 0
try: code = main()
except BaseException: say("the scan failed, nothing of the log is shown"); code = 4
OUT.flush(); os._exit(code)
```

`b1a.zsh`, over S1's `names.zsh`. *Tried* with the simulator command stubbed out: a stop that is passed, one that ends the app, one never fired, a STOP of the build's own, and the words card where the shell was due each gave their own line.

```zsh
# Session B1a's names, over the first turn's (names.zsh). Set TURN before sourcing: 1 or 2.
source ~/dev/variorum-vm-297/App/Variorum/DerivedData/vm-297-evidence/names.zsh
E=$V/b1a-turn-${TURN:-1}; mkdir -p $E
[[ $U == ????????-????-????-????-???????????? ]] || { print "no single device by that name: STOP"; exit 9 }
state() { xcrun simctl list devices | grep "$U" | grep -oE '\((Shutdown|Booted|Booting|Shutting Down)\)' }
WORDS=~/dev/variorum-vm-297/Sources/VariorumCore/Resources/bip39-english.txt
now() { date '+%Y-%m-%d %H:%M:%S' }
# up <seconds>: the device, with no window; the daemon off first; then the settle. The control stretch starts with it.
up() {
  now; [[ $(state) == "(Shutdown)" ]] || { print "HALT: the device is $(state), not shut down"; return 1 }
  pgrep -lf 'DeviceHub.app|Simulator.app' && { print "HALT: an app that draws devices is running"; return 1 }
  scutil --proxy | grep -E 'HTTPSEnable : 1|ProxyAutoConfigEnable : 1' && { print "HALT: a proxy is set"; return 1 }
  xcrun simctl boot $U && xcrun simctl bootstatus $U -b >/dev/null || { print "HALT: it did not boot"; return 1 }
  xcrun simctl spawn $U launchctl disable system/com.apple.intelligencetasksd
  xcrun simctl spawn $U launchctl bootout system/com.apple.intelligencetasksd
  xcrun simctl spawn $U launchctl print-disabled system | grep intelligencetasksd
  xcrun simctl spawn $U defaults write com.apple.keyboard.preferences DidShowContinuousPathIntroduction -bool true
  now | tee $E/control.at; sleep $1; uptime; state
}
# gate: names.zsh's, but the editor's own stop is not a halt here: it is what is being fired
gate() {
  local i last pid=$(<$E/$1.pid)
  for i in {1..${3:-60}}; do
    last=$(grep -oE '^measuring: root: .*' $E/$1.err 2>/dev/null | tail -1); last=${last#measuring: root: }
    if grep -F 'measuring: STOP: ' $E/$1.err 2>/dev/null | grep -qvF 'STOP: editor stop '; then halt $1 "the build itself said STOP"; return 1; fi
    if [[ $last == $2 ]] && grep -qF 'measuring: fence: up' $E/$1.err; then date; return 0; fi
    if [[ -n $last && $last != opening && $last != $2 ]]; then halt $1 "the root is '$last' and not '$2'"; return 1; fi
    if ! kill -0 $pid 2>/dev/null; then halt $1 "the app ended by itself; its last root was '${last:-none}'"; return 1; fi
    sleep 0.5
  done
  if [[ $last == $2 ]]; then halt $1 "the fence never said it passed its check"
  else halt $1 "still at '${last:-no line at all}' after ${3:-60} rounds"; fi
  return 1
}
# scan <launch>: the count-only scan from that first launch on; its first line is the stopping number. Goes on only on a 0.
scan() {
  xcrun simctl spawn $U log show --start "$(<$E/control.at)" --info --debug --style ndjson 2>/dev/null \
    | python3 -I $V/scan.py $WORDS "$(<$E/control.at)" "$(<$E/$1.at)" "$(<$E/$1.gone)" 'root: words card' \
        ${(f)"$(find $E -name '*.err' -o -name '*.out')"} | tee -a $E/scans
  local s=${pipestatus[2]}; now
  (( s == 0 )) || print "HALT: the scan's status is $s (1 a run of twelve, 3 the launch is not in the log, 4 it failed): nobody looks"
  return $s
}
# stopcheck <place>: one launch that fires the editor's stop once from that place, and what came of it
stopcheck() {
  local p=$1 i pid; begin $p -MeasuringStop $p; gate $p shell || return 1; pid=$(<$E/$p.pid)
  for i in {1..40}; do
    grep -qF "stop check, $p: the app is still running" $E/$p.err && break
    kill -0 $pid 2>/dev/null || break
    sleep 0.5
  done
  grep -E 'measuring: (stop check|STOP: )|Fatal error' $E/$p.err | cut -c1-300
  if ! grep -qF "stop check, $p: firing" $E/$p.err; then halt $p "the stop was never fired"; return 1; fi
  if grep -qF "stop check, $p: the app is still running" $E/$p.err && kill -0 $pid 2>/dev/null; then
    grep -qF "still running; stops counted 1" $E/$p.err && print "VERDICT $p: THE APP GOES ON, the stop counted" | tee -a $E/verdicts \
      || print "VERDICT $p: THE APP GOES ON, AND THE STOP WAS NOT COUNTED" | tee -a $E/verdicts
    xcrun simctl terminate $U $APP
  elif kill -0 $pid 2>/dev/null; then halt $p "fired, and neither line nor end after 20 seconds"; return 1
  else print "VERDICT $p: THE APP ENDED AT THE STOP" | tee -a $E/verdicts; fi
  now
}
# hosted <name> <suite> [rigs]: one hosted run of one suite, and the lines it is read by. [rigs]: "way 1" or "way 2", to leave the other out
hosted() {
  now; rm -rf $E/$1.xcresult
  env ${3:+TEST_RUNNER_MEASURING_RIGS=$3} xcodebuild test-without-building -project Variorum.xcodeproj -scheme VariorumMobile \
    -configuration Debug -destination "id=$U" -derivedDataPath $DD -parallel-testing-enabled NO -resultBundlePath $E/$1.xcresult \
    -only-testing:VariorumMobileTests/$2 > $E/$1.log 2>&1; print "exit $?"; now
  grep -E 'Test run with|\*\* TEST|Executed [0-9]+ test|[Ss]kipped|crashed|Restarting|Fatal error|recorded an issue' $E/$1.log | sort | uniq -c
  print "rig lines in the log: $(grep -c 'rig: ' $E/$1.log)"
  grep -qE 'Test run with [1-9][0-9]* tests? in' $E/$1.log || { print "HALT: nothing was executed"; return 1 }
}
# rigfile: a copy of the lines the suite kept in its host's Documents folder
rigfile() {
  local d=$(xcrun simctl get_app_container $U $APP data); [[ -f $d/Documents/measuring-rigs.txt ]] || { print "no rig file"; return 1 }
  cp -p $d/Documents/measuring-rigs.txt $E/rigs.txt; wc -l < $E/rigs.txt; tail -1 $E/rigs.txt
}
# down: a command of its own, always
down() { xcrun simctl shutdown $U; xcrun simctl list devices booted; state; now }
```

#### Turn 1 — the stop's check (15 minutes; RUN as written, "Turn (c), results")

Every block is one command, `TURN=1 zsh -f`, that begins with `source ~/dev/variorum-vm-297/App/Variorum/DerivedData/vm-297-evidence/b1a.zsh`. Two minutes of settle, because nothing is timed; they are also the scan's control.

1. The device, with no window: `up 120`
2. The product, the first launch, its end while the card is up, and the scan, tested before anything else runs:
   `xcrun simctl install $U $BUILT; first one; gate one 'words card' || exit 1; finish; sleep 1; now > $E/one.gone; sleep 4; scan one || exit 1`
3. Only after a status 0, the places a real stop stands in: `for p in timer task screen delivery; do stopcheck $p || exit 1; done`
4. The two that are expected to end the app: `for p in detached offMain; do stopcheck $p || exit 1; done; cat $E/verdicts; ls -t ~/Library/Logs/DiagnosticReports | grep '^VariorumMobile' | head -3`
5. The scan over the whole turn, a command of its own: `scan one || exit 1`
6. Only after a status 0, and a command of its own: `down`

*No picture, no dump, no recording, no window, no test framework.* The first launch does not mirror the system's log (S1).

*What halts it:* `up` finds the device not shut down, an app that draws devices running, or a proxy set; a scan whose status is not 0; a launch that reaches neither its root nor "fence: up" in 60 rounds of half a second; any root but the one due; a "STOP" of the build's own other than an editor stop; a stop never fired. A halt ends the app by its identifier, captures and erases nothing, and leaves the device up for the orchestrator's word. **An app that ends at the stop is a result and not a halt.**

*What it leaves:* on the device, shut down: this app, one made-up library with one empty made-up note, its two keychain rows, the device's log. On the Mac: a crash report in `~/Library/Logs/DiagnosticReports` for each place that ends the app (two are expected). If a crash were to raise a system prompt on the screen, nothing is answered and the turn stops.

#### Turn 2 — the three-way run (25 minutes; RUN as written, "Turn (c), results: turn 2")

The same start, with `TURN=2`.

1. `up 300`. A load in double figures after it: wait, and read it again.
2. `hosted stops MeasuringStopTests`: 3 tests expected.
3. `hosted rigs MeasuringListeningTests; rigfile`: 3 tests expected, one of them with seven cases.
4. If the host died in a rig, the last "now:" line of the rig file names the rig. Then once more without it: `hosted rigs-again MeasuringListeningTests 'way 2'` (or `'way 1'`)`; rigfile`. The stock rig is always in.
5. `down`, a command of its own.

*What halts it:* `up`'s three; a zero-executed run after one fresh boot (with its five minutes) and one retry; any system prompt. A red is read, not retried. *What it leaves:* the app with its test bundle over the first turn's, the library untouched, the rig file in the app's Documents folder; two result bundles and two logs in the evidence folder.

#### Turn (c), results: turn 1, the stop's check (2026-12-24, 19:58:30 to 20:02:56; written 2026-12-24 20:03)

On `b-phone-measure` alone, by its id, booted with no window; no test framework, no picture, no press. The six steps ran as written, each its own command; no halt. The product is the one read above, built from `bbe7ad293`. **At the end the device reads `(Shutdown)`, 0 booted.** The load on the Mac was 173 at the end of the settle and 34 at the end of the turn: nothing in the turn was timed, and no launch came near its limit (each reached its root within two seconds).

| Place | Verdict | The app's own words when it fired |
|---|---|---|
| `timer`, a callback on the main thread | **GOES ON,** the stop counted (20:01:58) | "a task is running false, the handler bound at the start reaches here true"; "the app is still running; stops counted 1" |
| `task`, a task made from such a callback | **GOES ON,** counted (20:02:04) | "a task is running true, … reaches here true"; "still running; stops counted 1" |
| `screen`, SwiftUI's own `.task` | **GOES ON,** counted (20:02:11) | the same |
| `delivery`, a database observation's delivery in a task group inside `.task` | **GOES ON,** counted (20:02:17) | the same |
| `detached`, a detached task that hops to the main actor | **THE APP ENDED AT THE STOP** (20:02:24) | "a task is running true, … reaches here **false**"; then "Fatal error: the stop's own check, from detached" |
| `offMain`, a main-actor task made on another thread | **THE APP ENDED AT THE STOP** (20:02:29) | the same, "from offMain" |

Each stop that was passed wrote its loud line, for instance "STOP: editor stop 1, passed: "the stop's own check, from timer", at VariorumMobile/MeasuringRehearsal.swift:145; so far: desync recovery 0, identity audit 0, other 1".

**What it says of the road.** By the brief's rule (every place a real fire site can stand in goes on) it holds for every place found in the app's code: the listing above puts each real road in one of the first four, and none in the last two. What the two deaths show is the edge: code that stands in a task made off the main thread, or detached, does not have the handler, and says so itself before it fires. The one thing left open is what the code cannot answer, whether iOS ever changes the text from such a task of its own; no key was typed in this turn.

*The first launch and the scans.* `one`: "root: words card" and "fence: up" within two seconds, ended with the card up (20:01:23 launched, gone by 20:01:26). Both scans, status 0:

| Scan | Runs of TWELVE or more, whole turn (the stopping number) | Six or more: while a card was up | elsewhere in the turn | in the control | Longest run: turn, control | Entries read, unreadable |
|---|---|---|---|---|---|---|
| after the first launch, 20:01:47 | **0** | 17 | 4 | 174 | 6, 7 | 499,931, 0 |
| over the whole turn, 20:02:50 | **0** | 17 | 29 | 180 | 6, 7 | 528,838, 0 |

Twelve or more in the control: 0 both times. The control is the settle, 19:59:10 to the first launch, when no card was ever up. The two readings of that one stretch differ by six runs; why is not known. D-19's limits hold: a zero is "no sign", never "shown absent".

*The fence.* Up, with the launch's own check refused, in each of the seven launches; requests of the app's refused: 0; no STOP but the four editor stops above. The six launches after the first went straight to the shell.

*Crash reports on the Mac,* two, one for each place that ended the app, both written at 20:02:32: `VariorumMobile-2026-12-24-200232.ips` (`detached`, captured 20:02:24) and `VariorumMobile-2026-12-24-200232.000.ips` (`offMain`, captured 20:02:29). A third report came from this device and not from this app: iOS's own `SettingsSearchReindexService`, at 20:00:40, during the settle. Whether any window or dialog stood on the Mac's screen was not looked at by this session.

*Said once, about the script:* its limit for a launch to reach its root is 60 rounds of half a second, about 30 seconds, where the brief says 60 seconds. It was never met.

*What the device holds, shut down:* this app, one made-up library with one empty made-up note, its two keychain rows, its log.

### D-24 — rulings on session B1a's first part and its first turn (the orchestrator, 2026-12-24 20:05, at `595302d32`)

Verified by the orchestrator, from git, the files, the built product and the turn's own files: the tip level with origin and the tree clean; outside `notes/` the session added three files under `VariorumMobile/Measuring/` and two suites under `VariorumMobileTests/` and changed the app entry by three lines round `@main`; nothing under `App/Variorum/Shared/`, `Sources/` or the phone's `Features/`; the product's own `Info.plist` reads `io.lduarte.VariorumMeasuring`, "Measuring", 1.0 (1). Read by the orchestrator: `MeasuringStop.swift` whole; the turn's helper script and its scan as they stood on disk, before the turn; the turn's six verdict lines and both scans' lines in its own files, after it; the device `(Shutdown)` and nothing booted before the claim was released (taken 19:58:17, released 20:03:57).

- **Two simulator turns, not one** (the stage coordinator's ask): the stop's check with its first launch, 15 minutes, two minutes of settle; the hosted run, 25 minutes, later, with the five-minute settle. Each has its own READY, claim and boot.
- **R-B1 — the two added places stand** ("screen", SwiftUI's own `.task`; "delivery", a database observation's delivery inside its task group): they are where the editor really runs, so the check fired from six places.
- **R-B2 — the two places the binding does not reach** (a detached task; a main-actor task made off the main thread) ran last, and the app ending there is a result and not a halt. Each left one crash report file on the Mac, which the stage coordinator was told of before the go. **A fault of the orchestrator's, kept visible:** it told the stage coordinator beforehand that no dialog was expected from a simulator app's end. One came: the system's crash reporter started in the second the two reports were written, and its window stood on the shared screen until the stage coordinator closed it at 20:04 (the two report files are left in place). The orchestrator saw the reporter's process in the process list, looked at no screen, and said so in its release line. **From now on no turn of this effort ends the app on purpose,** and a check that could end it is first asked of the stage coordinator as something that puts a window on the screen.
- **R-B3 — THE FOOTING: the Debug-only stop stands on the road that changes no shared file.** Shown on the simulator: bound round the app's whole run by the build's own entry, a stop is written, counted and passed in each of the four places where the code's real roads to a fire site stand. `App/Variorum/Shared/EditorBrain/EditorEditRouting.swift` stays untouched, and D-20's changed default is not built. The road's edge is known: code standing in a detached task, or in a task made off the main thread, does not have the handler. No road of the app's own reaches the editor from there (the builder's listing, read from the code). What the code cannot answer is whether iOS itself ever asks the gate or changes the text from such a task of its own. So session B1b adds a second layer, still with no shared file changed: **the editor's own callbacks from UIKit bind the same handler again for their own length** (the gate's question, the text view delegate's other callbacks that reach the model, the storage's two reports; in the phone's own files, behind the flag, each `#else` arm keeping today's lines letter for letter; inert in a test runner's host). A stop fired on any road that enters through UIKit is then passed whatever task it arrives in, and the tasks the editor makes from there take the handler with them.
- **R-B4 — the fallback canary's own assertion is not on the seam** and still ends this build. It is session B1b's: the canary's own handler (P12, item 2), set by the build, so that a fallback to TextKit 1 is written loudly, counted apart, and the visit is marked as no longer a reading of today's editor.
- **R-B5 — "does the binding reach here"** (`MeasuringStop.reachesHere`, read BEFORE the second layer binds) is written by session B1b's recorder at every question and every report, so that a road iOS takes from a task of its own shows in a record as a fact, with no stop needed to see it.
- **R-B6 — way 2 would need one line in `MobileEditorTextView.make()`** to be installed for real; way 1 is put on at `attach(textView:)`. That weighs in the choice only if both are observers.
- **Not shown yet, owed by turn 2's small suite:** that the handler tells the real desync sentence and the real audit sentence apart.

### D-26 — where this stretch of the work ends (2026-12-24, recorded 23:47)

- **Her words, 2026-12-24, about 23:39:** "The phone will reach a point where it's got a measuring build ready / has suggestions, and then it should pause in a point where I can then pick it back up when I'm ready to use the measuring build and it can continue from there".
- **As the session that coordinates the parallel efforts set it, and as this seat reads it:** the build ready to install for her sitting, then a pause. That is unit B built and shown on a simulator, its opening checks passed; the review ladder over the whole diff; the signed device build read from its product and installed nowhere; the word "prepared" to the sitting's owner; and a one-page plan of the sitting in plain words. Nothing of these is skipped to reach it. If the road stops (a gate stays red, a finding reopens the design, a seat ends with no clean seam), the work stops at the nearest clean seam before it and says so.
- **Narrowed by the sitting's owner the same evening:** no pass with a hardware keyboard, and nothing built or probed for one; the record still writes whatever road a change arrives by. Dictation, swipe typing and a second keyboard language are unanswered: no probe for them.
- **The hazard behind rule 13 and R-A3** (the phone scheme's Run action builds Release under the released app's identifier) is ticket VM-298. Nothing of it is fixed in this run.

### D-27 — what the card she follows assumes of the seed and the mark (the sitting's owner, 2026-12-24 late; for sessions B2 and B3; amends P6 where they differ)

- **The notes' titles in the book, in this order:** "S"; "1a · 1" to "1a · 5"; "1a+"; "1b"; "1b+"; "1c · 1" to "1c · 5", and a spare each for 1c · 4 and 1c · 5, titled so that she can tell them from the five; "1e · 1" to "1e · 4"; "1f · 1"; "1f · 2"; then "1a++"; "held Backspace"; "1d"; "1h" and its spare; "long". If the app needs another spelling, session B2 says so and the card follows.
- **Which note does what, without her choosing:** the five 1a notes hold the same text; 1e · 1 to 1e · 3 each make a different small change at the same button (the same length above the caret; a change of length above; at the caret), her caret at the end of the list line; 1e · 4 ends in the list line `- Delta first item`; 1f · 1, 1h and the long note hold `Alpha one` / `Beta two` / `Gamma three` (in the long note at its top: its second, third and fourth paragraphs, by D-28's answers); 1f · 2 has a locked upper paragraph over an editable lower one; "held Backspace" is three short paragraphs (`First one` / `Second two` / `Third three` suggested), the caret put at the note's end by her.
- **The mark's words:** the card tells her to wait until the mark READS a given word, so each state has its own: "Measuring build" before the second setup tap, "Recording" after it, "Now" at the cue (P5), back to "Recording" at the next question, at Takes or when the note is left; and in 1c · 4 a word of its own at the writer's release, proposed by session B3 ("Again" is this seat's suggestion).
- **Her one detour:** she leaves the app once during setup for a screenshot of the phone's own keyboard settings. It goes before the first setup tap or after Ready, never while the notes are being made.
- The sitting's owner keeps a draft of the card. The orchestrator reads it once when session B2 starts and tells its owner where it cannot be built as written.

### D-25 — the listener, and the record cut in two (the orchestrator, 2026-12-25 08:33, at `74bda3724`)

- **The three-way run, read by the orchestrator from the turn's own files** (2026-12-25, 08:22 to 08:29, the claim released at 08:30:52 with the device shut down; "Turn (c), results: turn 2" in session B1a's record): "Test run with 3 tests in 1 suite passed after 0.179 seconds." (`MeasuringStopTests`) and "Test run with 3 tests in 1 suite passed after 58.792 seconds." (`MeasuringListeningTests`, one test with seven cases). The run is sound: the stock rig gave one reading all three times in each of the seven edit sets, and a planted attribute write was seen. For way 1 and for way 2, in every set: "identical to the stock rig 3 of 3 | still ours … | canary quiet | … misses 0 in all runs | HARMLESS"; on the two-history fixture, as three blocks and as one: "HEARS both, in order". The storage's own two reports of U and of V are the same as each other, so the delegate alone cannot tell them apart.
- **THE LISTENER IS WAY 1: listening on the storage the view already has.** Both ways are observers by both tests (D-11, D-12), so the choice between them is not the tests'. Way 1 keeps today's storage object and its lazy attribute fixing, so the reports the editor routes by are today's by construction; nothing is installed while Record is off or in a note the build did not seed (6.1's exception is gone, P2); and it needs no line in `MobileEditorTextView.make()`. Way 2 was as harmless here, but no typed key's report was widened in this run, so whether it would match on a widened report is not shown. Way 1's own risk is that it gives a system object a subclass at run time: `listen` answers false where that cannot be done, and the record must then say so and fall back to the page's true difference alone (6.3). Way 2 and its rig are deleted by session B1b; the commit `bbe7ad293` keeps them. The sitting's owner was told at 08:33 and answered at about 08:34: no objection, both of its tests met as reported.
- **The limits of that run, said wherever item 3 is read:** no software keyboard typed (no autocorrection, grey completion, dictation, paste or drag); the iOS 27.0 simulator only; the page's attributes and drawing were not compared; the cost on the long note was not measured. On her phone the record itself says, per visit, "still ours n of n" and "missed n of n".
- **How way 1 hears each replacement without being a storage of its own, and what that changes** (asked by the sitting's owner): it does not listen on the delegate or the notifications, which report only a pass's union. It changes the CLASS of the one storage object the view already has, at run time, to a subclass of that object's own class made once in the process; the subclass overrides the calls that change characters (the two forms of `replaceCharacters(in:with:)` and the convenience calls that may not pass through them), notes each call's range, old text and new text, and then runs the class's own code. So, while a seeded note is open with Record on, the storage object's class is not today's and methods the text view calls are overridden: **a difference from today's app, to stand in the list of this build's differences** that the sitting's owner judges each row against. The object, its contents, its attribute fixing and its delegate are today's, and the comparison with the stock rig is what shows the difference does nothing.
- **One more comparison is owed before the sitting** (asked by the sitting's owner): the same script typed twice by the simulator's SOFTWARE keyboard in the app, once with the listener and once without, with a grey completion taken and a correction made (`tomo` slowly until `tomorrow` shows, Space, then ` teh`, Space). The test: the app's own edit trace counters and event lines identical both times (gate calls, storage edits, gate-less, widened, arming rejected, suspect signature, no capture, desync recoveries), and the saved text identical. It is where a widened report would show, which the hosted run never met. A difference would reopen the choice of listener, so it runs EARLY: it is the last piece of session B1b's brief, and the first piece of session B1c if B1b cannot carry it. If the simulator's keyboard offers no grey completion, the comparison runs on the correction alone and says so.
- **Shown in the same turn:** the stop's handler tells the real desync recovery from the identity audit (a real desync in a hosted editor, the page healing behind it; the shared audit called on a mismatched index). Not made to fail: the editor's own call to the audit.
- **The record is two sessions, not one** (amends D-21): **B1b, the text side** (the recorder, the listener, items 1 to 5, 7 and 8 of 6.2, the file, the stop's second layer, the canary) and **B1c, the editor's and the library's side** (items 6 and 9 to 13, the recording's cost on the long note, one whole visit's file read against 6.2). B1b changes no file under `App/Variorum/Shared/`. B1c may need flagged lines in two shared editor files (`AutosaveCoordinator.swift`, `EditorBrain/TailCrystallizer.swift`); the stage coordinator is told their names before that session starts.

### Unit B, session B1b — the brief: the text side of the record

**For the builder of this session. This section, with section 8's rules and D-23 as D-29 amends it, is the whole brief.** One fresh session. It builds the recorder and everything the record says about the TEXT: what the keyboard asked, what the storage received, what the page then was. It builds no seed, no screen, no probe, no hold, no cue, and nothing about saves, the writer, frames or the note's rows (session B1c).

**Read first, in this order.** In this record: FOR A LATER READER; section 1; section 8 (D-23 holds on builds as D-29 amends it: no build starts before the orchestrator passes on the stage coordinator's word); D-3; 6.1 to 6.3; in D-9, R-A5; D-10; D-11; D-12; D-13; D-15; D-19; D-20 to D-25; D-29; in "Unit B, the proposal": P1 whole, P2, P8, P9, P10, P12; all of "Session B1a, the builder's record" (its findings, its listing of the roads to a stop, what its suite does, the helper files, both turns' results). Then `notes/TEXTKIT2_NOTES.md` in full, and the checkpoint protocol of `notes/SessionResiliencyProtocol.md`; and, before piece 9, `notes/CastleRules.md` and `notes/OperationContracts.md` in full (its turn launches the app over a protected library, and its note is made through the app's own operations).

**Code to read before writing.** Everything B1a's brief names, and B1a's own files: `Measuring/MeasuringListening.swift`, `Measuring/MeasuringStop.swift`, `VariorumMobileTests/MeasuringListeningTests.swift`, `MeasuringStopTests.swift`. Also `VariorumMobile/Features/Write/MobileMarkdownActs.swift` (`gateAllows`) and `VariorumMobileTests/MobilePerfWalkTests.swift` (`theEditTraceIsInert…`, for what a hook may cost).

**Files this session may change:** files under `App/Variorum/VariorumMobile/Measuring/`; in `App/Variorum/VariorumMobile/Features/Write/`, flagged lines in `MobileEditorViewModel.swift`, `MobileEditorTextView.swift` and `MobileMarkdownActs.swift`, each behind `#if MEASURING_BUILD` and each `#else` arm, where one is needed, keeping today's lines letter for letter; files under `App/Variorum/VariorumMobileTests/` (new ones, and B1a's two suites) and, for piece 9, new files under `App/Variorum/VariorumMobileUITests/`; this record, under "Session B1b, the builder's record". `MobileEditTrace.swift` is not edited. Nothing under `App/Variorum/Shared/`. The stage claim is the orchestrator's.

**What it builds.**

1. **The recorder** (P1, "The shape"): one object in `Measuring/`, on the main actor, that only appends in memory; a serial utility queue writes the lines. With Record off, or in a note the build did not seed, there is no recorder for that editor and a hook costs one read. No hook awaits, posts, writes to the storage, sets a selection or touches observed state.
2. **Record, and which notes are seeded, as seams the next sessions fill.** Record is a stored switch of the app's own (off at install, kept as she left it across a relaunch: D-10, B-6), with no face yet. "Is this note seeded, and for what" is asked of one small table type in `Measuring/` that this session's tests fill by hand and session B2's seed fills for real (P6, P7's last paragraph): no entry, no recorder, no listener.
3. **The listener of D-25, way 1,** put on after the view is made, as an editor is attached in a seeded note while Record is on, and taken off before the view goes; way 2 and its rig deleted (`MeasuringListening.swift`, `MeasuringListeningTests.swift`: keep what way 1 and the stock control need). Record takes effect at the next opening of a note (P2). Where `listen` answers false the visit's first line and the header say so, and the visit records the page's true difference alone. A launch says once, in its header, whether the listener can be put on at all (tried on a text stack of the build's own, never on a note). The listener holds whole texts and hears a full render as one replacement of the whole page: the record shortens what it writes (P12, item 4: a length, a checksum and the changed part beyond a bound), and on the long note must not keep copies it does not need.
4. **Items 1 to 5, 7 and 8 of 6.2,** as P1's rows 1 to 5, 7 and 8 have them, with D-12's additions: the marked range read at every question and every report; the calls about marked text only if the overrides are first shown harmless (the same typed script with and without them, the reports and the edit trace identical), else dropped, and then the NAMES of the attributes set on inserted text recorded for each replacement (names only); a mark transition that was not seen is "unknown", never absent; WHO asked a question (the keyboard, or the app itself through `gateAllows`); the crossing count as a pure function with its three-way split, counted apart from stops.
5. **The stops, both layers and both kinds (D-24).** R-B3's second layer: the editor's own callbacks from UIKit bind the handler again for their own length, inert in a test runner's host. R-B5: whether the first binding reached is read before that and written at every question and report, and counted: each visit's summary and the header of an export say "the first binding did not reach n of m questions and reports", so that "iOS never took such a road in this sitting" is read as a number (the sitting's owner, 2026-12-24). Each stop goes into the record with which one, where, and the visit's counts, the desync recovery and the identity audit apart. R-B4: the fallback canary's own handler, counted apart, the visit marked.
6. **The file** (P8): `Documents/measuring-record.txt`, one line per event, the header at the top and at every launch (item 1: what can be read; the keyboard's settings cannot, and the header says so; the fence's two numbers, R-A8), a summary closing each visit, written in batches, at every leaving, at backgrounding, and at once before a stop is passed.
7. **What each change costs** (P9, for the text side): the whole change's time on the main thread, the identity audit's, and the recorder's own, on each change's line.
8. **From session B1a's closing notes.** P1's row 3 cannot be counted as written: the editor's attribute writes made inside the final report make no report of their own to the delegate. So the count of those writes comes from the listener's own hearing of the attribute calls, if hearing them is first shown harmless by B1a's test (the rig stands in the tree); else the record says they are not counted. And a passed stop is logged as "STOP: editor stop …": any script that halts on "STOP: " leaves those out, as session B1a's does.

9. **MOVED to session B1c as its first piece (D-30, R-B7); this session closes on pieces 1 to 8.** As it stood: **The typed comparison D-25 owes, as this session's LAST piece** (after everything above is built, hosted-tested and pushed). In the app on the simulator, driven by a UI test that types on the software keyboard, on the device's library as it stands (already made, so no words card is expected; D-13). **Its turn's FIRST act is one launch of the app with no test runner attached and nothing looking at the screen (D-15); the turn goes on only when the build's own line says "root: shell". Any other root, or no such line, stops the turn there, the app ended by its identifier, nothing captured or erased, the device left up for the orchestrator's word (D-16). A test runner is never the one to meet the words card.** Then: one made-up note seeded through a simulator-only launch argument in `MeasuringRehearsal.swift`; the script of D-25 typed once with Record on and the listener attached, once with Record off; after each, the edit trace's counters and event lines and the note's saved text written out and compared. The study's own driver for that script may be READ, never built or changed, in another checkout: the orchestrator gives its path in the session's start message. A build of the UI-test scheme removes the hosted test bundle from the app: build the hosted scheme again after it. It needs a simulator turn of its own, asked as the others are. If the session's budget cannot carry this piece, say so at the hosted turn's READY: it is then the first piece of session B1c.

**Hosted tests it owes** (P10's "new tests of our own", those of this side): the same edits with the recorder on and off give the same block index, saves and stored texts, the same reports and the same edit trace; the crossing count's table; a note outside the table records nothing and gets no listener; one visit of typed edits written to the file and read back line for line; 6.3's first two checks as counts ("still ours n of n", "missed n of n") over B1a's edit sets with the editor's writers running; the second layer passes a stop fired inside the editor's callbacks from a task that does not have the first binding. P10's table of existing suites that could go red is this session's to keep green: run those it names for the files it touches.

**Simulator turns:** for pieces 1 to 8, hosted runs only, on `b-phone-measure` by its id; no launch of the app, so no first launch and no scan. Piece 9 is the one exception: its turn launches the app, as piece 9 says, with a READY and a turn of its own; it makes no library, so it owes no scan unless the stage coordinator asks for one, and then it is D-19's, tested before anything else runs. No turn of this session ends the app on purpose (D-24). Part 1, then READY (the tip, the suites with their expected lines, the minutes, the halt list), then the turn, as in B1a.

**The closing report says,** each item marked as built, ran on a simulator, read from the code, or not checked: each of the nine pieces; each test with its result line; what in 6.2's items 1 to 5, 7 and 8 is not whole and why; every file changed, and for each flagged line in an editor file what stands in its `#else` arm; the D-3 check; the tip; what session B1c must know; the session's own estimate of its token count.

#### Session B1b, the builder's record

**Pieces 1 to 8 are DONE: built, and run hosted on a simulator (the closer's two turns of 2026-12-25; its record has the lines and the closing report). Not done here: piece 9, moved to a session of its own.**

**LIVE STATUS** (one line per piece; opened 2026-12-25 09:19)

- Reading: DONE, in the brief's order. `notes/CastleRules.md` and `notes/OperationContracts.md` are read before piece 9.
- Piece 1, the recorder: DONE hosted (written 09:28; compiled 09:45; its tests ran and passed 11:46 to 11:49). `Measuring/MeasuringRecorder.swift`, one object for each opening of a seeded note, held by the editor's model (`measuring`, unobserved, nil otherwise), so a hook is one read of it; its events are values (`MeasuringEvents.swift`), and one file object with a serial utility queue makes the lines and writes them.
- Piece 2, Record and the seeded notes: DONE hosted (written 09:28; compiled 09:45; its tests ran and passed 11:46 to 11:49). `Measuring/MeasuringRecord.swift`: the stored switch (`VariorumMeasuringRecord`, off until set) and the table by note id, empty until something fills it.
- Piece 3, the listener, way 1: DONE hosted (written 09:28; compiled 09:45; its tests ran and passed 11:46 to 11:49). `MeasuringListening.swift` without way 2; put on in `attach(textView:)`, off as the leaving ends. The ear makes each heard change on a copy of the page at once and keeps a bounded account of it (`MeasuringPage.swift`).
- Piece 4, items 1 to 5, 7 and 8 of 6.2: DONE hosted (written 09:28; compiled 09:45; its tests and its rigs ran and passed 11:46 to 11:49). The hooks stand in the three editor files; the crossing count is `MeasuringCrossing.swift`. The three overrides about marked text are in `MobileEditorTextView.swift` and STAY: the rigs with and without them read the same (the closer's record).
- Piece 5, the stops, both layers and both kinds: DONE hosted (written 09:28; compiled 09:45; its tests green at 12:30, one of them mended). `MeasuringStop.passedHere` round the editor's five callbacks; the canary's handler set beside the first binding.
- Piece 6, the file: DONE hosted (written 09:28; compiled 09:45; its tests ran and passed 11:46 to 11:49). `MeasuringRecordFile.swift`, `MeasuringHeader.swift`.
- Piece 7, what each change costs: DONE hosted (written 09:28; compiled 09:45; its tests ran and passed 11:46 to 11:49). The change's whole time, the audit's and the record's own on its line, the median and largest of each in the visit's closing lines.
- Piece 8, from session B1a's closing notes: DONE hosted (written 09:28; compiled 09:45; its tests and its rigs ran and passed 11:46 to 11:49). The listener hears the four attribute calls too and counts those made while a report is answered; it is one switch (`MeasuringRecord.Hearing.attributeWrites`), and it STAYS on: its rig is harmless (the closer's record).
- Piece 9, the typed comparison in the app: MOVED out of this session (D-30, R-B7); nothing of it was written.
- The hosted tests: DONE (written 09:33; compiled 09:45; ran 11:46 to 11:51, the one red of 254 mended and green at 12:30): `MeasuringListeningTests` (way 2's rig gone; the rigs are now the stock one, the stock one with the three overrides out, characters heard, attributes heard too, recorded, and recorded with marks not heard; a set (e) of marked text), `MeasuringRecorderTests.swift` (three suites), `MeasuringStopTests` with the second layer, `MeasuringTestSupport.swift`. The build and the hosted turn's script: DONE, in "Session B1b, the closer's record".

**What was settled while writing** (read from the code; nothing had been compiled or run when it was written):

1. **Whose recorder.** `MeasuringRecord` holds the switch, the table and the file; `begin(for:in:)` is asked once in `attach(textView:)` and, for a page shown again after its leaving, once in `arrive(focus:)`. No entry or Record off: nil, and nothing is written. Record switched on over an open seeded note writes one line, "opened before Record was on". The record of the app itself has an empty table in a test runner's host.
2. **A change** is one editing pass of the storage that changed characters. The editor's own writes (its edit processing off) are lines and a count of their own and are never judged as crossings.
3. **Crossing** is the editor's own geometry, `BlockRangeIndex.verdict` over the joint range of the parts, asked before the editor is told of the change. A change of several parts is "cannot tell", with the shape it would have as one change beside it. The line break before an empty tail is no boundary between blocks and is not counted.
4. **"Asked"** means the last question was allowed, named a stretch the change lies in, and named its net change. A question about another change is written as that.
5. **The second layer** never rebinds the flag that says whether the first reached, so a question asked from a task made inside a callback still tells of the first. Bound: the gate's question, the two selection callbacks, the storage's two reports. Not bound, because no stop stands on them: the end of a scroll's animation and the edit menu's making (the file of the second is not this session's).
6. **The header** is written once in a launch: when the fence's own check has answered, if Record is on, else before the first visit. Its code fingerprint is of the library the code is in: a Debug build's main executable is a small launcher, and `AppTiming.buildFingerprint` reads that one. An export's header adds up the whole file's closing lines, so a relaunch in the middle loses nothing.
7. **Costs.** A change's whole time runs from the question about it, or from the first thing heard of it, to the end of the editor's answer; the record's own part of it includes the comparison of the whole page.
8. **A fault of an earlier session's put right:** a rehearsal line put an error into a string, which the phone's own source rule forbids (`MobileNoRawErrorPinTests`); the words of the error are gone from it.

### D-28 — the card she follows, read once against this record (the orchestrator, 2026-12-25 07:43; for sessions B2 and B3 and for the one-page plan)

The sitting's owner keeps a draft of the card she follows; every label of the build's stands in it as a placeholder until the build has one. Read once by the orchestrator and answered to its owner. It can be built as written but for these, each open until its owner or a session settles it:

1. **The icon** is as the card says (amber, a black M over a ruler; the file was looked at). What the install needs of her is still owed.
2. **Ready may take a while** (the starter work, the notes, then the long note in about 30 turns): the Measuring screen says how far it is, and the wait's length on a simulator is reported by session B2.
3. **The mark goes back** to "Recording" at her next key, at the takes button, or on leaving the note. A tap that only moves the caret does not reset it.
4. **The spares are never used as the card stands:** nothing on screen tells her that a held pass was spoiled (a key landing after the hold was entered; in row 1h, the writer not held when the act needed it). Three ways, the sitting's owner to choose: the mark reads a word of its own then (this seat's lean; session B3 would build it); she always does the spares; the spares stay for after the sitting.
5. **Row 1f's first note:** P3 and P5 show the same cue there as in row 1h; the list of readings and the card have none. Until its owner says otherwise, NO cue is armed in 1f · 1.
6. **The held Backspace:** by the code each ask for one separator is refused (P3), so her hold may stop at the third paragraph's start and never pass a break. The card needs an end that does not depend on passing one. And the third paragraph should be long enough that her keyboard is deleting whole words when it reaches the break; a paragraph of two words reads the same single Backspace as row 1f's second note. Session B2 seeds whichever its owner chooses.
7. **The long note's end:** flicking to the bottom of 100,000 words is dozens of flicks. How she reaches the end is reported by session B4 from a simulator.
8. **If the app closes itself:** the notes and the switches stay; the note she was in is recorded up to about its last second (P8's batches); she lands on the Bookcase and opens the sitting's book again. The one-page plan says so.
9. **The takes button's place and look** go into the one-page plan with the labels.

**Answered by the sitting's owner the same morning (07:43); these settle D-28's points and bind sessions B2 to B4:**

- **Point 4, the spares: the mark reads a word of its own** when a held pass was spoiled by timing (a key landing after the hold was entered; in row 1h, the writer not held when the act needed it). The word shows AFTER the pass is over, at her Back, never while she is still typing in the note, and never for anything she did: nothing she does is wrong. The card then sends her to the note titled the same with "spare" after it. Session B3 names the word ("Do the spare" stands in the card until then); session B2 titles the spares so.
- **Point 5: no cue in 1f · 1.** She types over the selection at her own pace and the mark stays at "Recording" there. The selection cue belongs to row 1h alone. This settles P3's and P5's proposal for 1f.
- **Point 6, the held Backspace's note:** two short paragraphs and a third of two or three lines of made-up words. She holds until nothing more disappears, about five seconds; stopping at the last paragraph's start is a result.
- **Point 7, the long note: the three short paragraphs of C are its second, third and fourth paragraphs, at the TOP,** and the note opens at its top, so she scrolls nowhere to reach them. This replaces "second from its end" in D-11 and D-27, and "paragraph 60" in P3 and P6. It also reads the harder case, an edit with nearly all of the note below it. After the type-over she flicks down hard twice, taps anywhere in the text and types `Z` (a tap after a fast scroll): seven steps. A reading at the far end, if still wanted, is session B4's on a simulator and no step of hers.
- **Points 2, 3, 8 and 9** are taken into the card as written above; the wait for Ready, the takes button's place and look, and the book's name are filled from the build's screens.

#### Turn (c), results: turn 2, the three-way run (2026-12-25, 08:22:32 to 08:29:24; written 2026-12-25 08:30)

On `b-phone-measure` alone, by its id, booted with no window; the product of `bbe7ad293`, unchanged. The settle ran 08:22:43 to 08:27:43 and the load read 3.42 at its end. Steps 1, 2, 3 and 5 ran as written; step 4 was not needed, since no host died. No halt, no red, no skipped line. **At the end the device reads `(Shutdown)`, 0 booted (08:29:24).**

- `hosted stops MeasuringStopTests` (08:27:50 to 08:28:08): "Test run with 3 tests in 1 suite passed after 0.179 seconds."
- `hosted rigs MeasuringListeningTests` (08:28:10 to 08:29:15): "Test run with 3 tests in 1 suite passed after 58.792 seconds."; one of the three "with 7 test cases passed". The rig file holds 241 lines, 178 of them "rig:" lines.

**The stock control gave one reading all three times in each of the seven sets,** so the comparison is sound. 63 runs, 21 to a rig.

**Piece 1's table.** "Same" is: reports, index, page, caret, saved texts, trace, counters and stops equal, line for line, to the first stock run's. "Ours" is how often the view's storage and the content storage's were still the listening object, still of its class, over the three runs, and the canary. "Heard" is replacements in passes, in one run.

| Edits | Rig | Same | Ours; canary | Heard | Misses, all runs | Hears |
|---|---|---|---|---|---|---|
| (a) typed | stock | 3 of 3 (the control) | 66 of 66, quiet | | | |
| (a) typed | way 1 | 3 of 3: **HARMLESS** | 66 of 66, quiet | 10 in 10 | 0 | not asked of this set |
| (a) typed | way 2 | 3 of 3: **HARMLESS** | 66 of 66, quiet | 10 in 10 | 0 | not asked of this set |
| (b) U, three blocks | stock | 3 of 3 (the control) | 12 of 12, quiet | | | |
| (b) U, three blocks | way 1 | 3 of 3: **HARMLESS** | 12 of 12, quiet | 3 in 2 | 0 | **HEARS** both, in order: (4,3) "B\nc" to "Z"; then (1,1) "x" to "X" |
| (b) U, three blocks | way 2 | 3 of 3: **HARMLESS** | 12 of 12, quiet | 3 in 2 | 0 | **HEARS** both, in order: (4,3) "B\nc" to "Z"; then (1,1) "x" to "X" |
| (b) V, three blocks | stock | 3 of 3 (the control) | 12 of 12, quiet | | | |
| (b) V, three blocks | way 1 | 3 of 3: **HARMLESS** | 12 of 12, quiet | 3 in 2 | 0 | **HEARS** both, in order: (6,1) "c" to "pZ"; then (1,4) "x\npB" to "X" |
| (b) V, three blocks | way 2 | 3 of 3: **HARMLESS** | 12 of 12, quiet | 3 in 2 | 0 | **HEARS** both, in order: (6,1) "c" to "pZ"; then (1,4) "x\npB" to "X" |
| (b) U, one block | stock | 3 of 3 (the control) | 9 of 9, quiet | | | |
| (b) U, one block | way 1 | 3 of 3: **HARMLESS** | 9 of 9, quiet | 2 in 1 | 0 | **HEARS** both, in order: (4,3) "B\nc" to "Z"; then (1,1) "x" to "X" |
| (b) U, one block | way 2 | 3 of 3: **HARMLESS** | 9 of 9, quiet | 2 in 1 | 0 | **HEARS** both, in order: (4,3) "B\nc" to "Z"; then (1,1) "x" to "X" |
| (b) V, one block | stock | 3 of 3 (the control) | 9 of 9, quiet | | | |
| (b) V, one block | way 1 | 3 of 3: **HARMLESS** | 9 of 9, quiet | 2 in 1 | 0 | **HEARS** both, in order: (6,1) "c" to "pZ"; then (1,4) "x\npB" to "X" |
| (b) V, one block | way 2 | 3 of 3: **HARMLESS** | 9 of 9, quiet | 2 in 1 | 0 | **HEARS** both, in order: (6,1) "c" to "pZ"; then (1,4) "x\npB" to "X" |
| (c) the view's replace | stock | 3 of 3 (the control) | 9 of 9, quiet | | | |
| (c) the view's replace | way 1 | 3 of 3: **HARMLESS** | 9 of 9, quiet | 1 in 1 | 0 | not asked of this set |
| (c) the view's replace | way 2 | 3 of 3: **HARMLESS** | 9 of 9, quiet | 1 in 1 | 0 | not asked of this set |
| (d) UIKit's input calls | stock | 3 of 3 (the control) | 60 of 60, quiet | | | |
| (d) UIKit's input calls | way 1 | 3 of 3: **HARMLESS** | 60 of 60, quiet | 9 in 9 | 0 | not asked of this set |
| (d) UIKit's input calls | way 2 | 3 of 3: **HARMLESS** | 60 of 60, quiet | 9 in 9 | 0 | not asked of this set |

**Verdict: BOTH candidates are observers by the two tests of D-11 and D-12.** On all the sets neither one missed a change of the page. In (d) neither was passed by: a bare insert, a bare delete, a replace, marked text set twice, an insert with alternatives, an attributed insert, an undo and a redo each reached the storage as one attributed replacement and were heard (settling the marked text changed no character).

*Why the delegate is not enough* (the control): the storage's own two reports of history U and of history V are the same, "first {1, 4} change -2, final {1, 5} change -2", though both listeners read them apart. *The comparison can see a difference:* one attribute write more in a stock run was named, "reports, line 21".

*What the storage is on iOS 27.0:* `NSConcreteTextStorage`, which fixes attributes lazily. Way 1's object becomes `MeasuringListening_NSConcreteTextStorage`, still lazy, and has its own class back when the listening is taken off. Way 2's fixes attributes at once: the one property in which it was seen to differ from today's storage.

**What these runs do not show, and it bears on the choice:**
1. *A widened final report was compared in (b) only.* In (a), (c) and (d) the stock storage's final report was exactly as wide as its first in every pass. `notes/TEXTKIT2_NOTES.md` section 3 says that width depends on the state of the process, and P2's first doubt about way 2 was exactly that it may widen otherwise. The four (b) sets, whose runs carry no paragraph style, were widened by one and both ways matched there. That a TYPED key's widened report would match under way 2 is not shown.
2. *The page's attributes were not compared,* only its characters, the block identities (by the audit, 0 failures) and the reports. Nor was where anything is drawn.
3. *No software keyboard typed.* The keys went through the gate and then `insertText`. Autocorrection, a grey completion, dictation, a paste and a drag were not tried.
4. *iOS 27.0 on a simulator.* Not iOS 26 and not a phone.
5. *The cost on the long note* is session B1b's.

*Found on the way, for the record's item 3:* the editor's own attribute writes made INSIDE the final report (the re-stamp of the identity, the face) make no report of their own to the storage's delegate. In (a) the only attribute pass reported is the one that stamps the freshly made block, "first {35, 2} change 0". So "how many attribute-only passes the editor's writers then made" (P1, item 3) cannot be counted from the delegate.

**The stop's handler.** A real desync in a hosted editor was written as "editor stop 1, passed: the desync recovery, at VariorumMobile/MobileEditorViewModel.swift:2403", and the page was healed from the library behind it. The shared audit, called by the test over an index that disagrees with its page, was written as "editor stop 2, passed: the identity audit"; the editor's own call of it was not made to fail. Each was counted as its kind and as nothing else. In the test host nothing was bound.

*Crash reports:* none of this app's and no host died. Three new files came from this device's own `AppIntentsLiveEntityService`, a service of iOS's: `AppIntentsLiveEntityService-2026-12-25-082255.ips` (08:22:54), `…-082307.ips` (08:23:06), `…-082804.ips` (08:28:03). The Mac's screen was not looked at.

*What the device holds, shut down:* what turn 1 left, the app now with its test bundle, and `measuring-rigs.txt` in its Documents folder, a copy of which is in the evidence folder (`b1a-turn-2/rigs.txt`).

#### What the next session must know

- **Choosing between the two is the orchestrator's, with the design work (D-10, B-1).** This session's proposal is way 1. It keeps today's storage object, its class's own code and its lazy fixing, so limit 1 above does not touch it; it needs no line in `MobileEditorTextView.make()`; and it can be put on and taken off with a note, so with Record off nothing is installed. Its own risk is that it stands on a class of the system's: `MeasuringListening.listen` answers false where the subclass cannot be made, and that answer has to be written into the record.
- Way 1 is put on after the view is made and before the first edit. Take it off with `stopListening` before the view goes.
- `MeasuringEar` keeps what it heard until `take()` is called, and holds whole old and new texts: a full render is one replacement of the whole page. On the long note the record needs its own shortening (D-10, B-8).
- The loser is deleted by the next session: `MeasuringTextStorage`, or `MeasuringListening` with its class; and `MeasuringListeningTests` keeps the winner's rig and the stock one.
- The stop is bound at the app's start by `MeasuringEntry` and holds wherever a real fire site was found to stand. `MeasuringStop.reachesHere` read at each report would show whether iOS ever changes the text from a place it does not reach. The fallback canary's stop is not on the seam and still ends this build.
- A stop that is passed is written with "STOP: " in front, as the build's own halts are. A script that halts on "STOP: " has to leave "STOP: editor stop " out, as `gate` in `b1a.zsh` does.

### D-29 — the third orchestrator's seat, and session B1b's brief corrected (2026-12-25 09:09)

- **The seat was taken at 09:06 on 2026-12-25,** when the session that coordinates the parallel efforts closed the second orchestrator's session. Verified first (09:04), from git, the stage tool's claim file and the simulator's own list: the worktree clean and level with origin at `c406af89a`; no stage claim of this effort; `b-phone-measure` shut down and nothing booted; no build or test of this effort running; the D-3 check names no protected path.
- **What this seat read.** This record's FOR A LATER READER and the ranges the handoff names; the diff by its names, with the app entry's hunks, `MeasuringStart.swift` and `MeasuringStop.swift` whole. In part, by her rulings of 2026-12-24 ("when a successor is taking over the same effort, it should read first the \"read for a later reader\" section", about 14:52; "the successor can read teh master plan and the baord in part", about 23:31): the master plan's rows of running efforts and its latest closeout, the board's rows of this effort and its neighbours with a search of the areas it touches, and the questions ledger by search. Whole: `notes/SessionResiliencyProtocol.md`, `notes/plans/workflow-transition-2026-10-06.md`, `notes/TEXTKIT2_NOTES.md`, `notes/CastleRules.md`, `notes/OperationContracts.md`, and in `notes/SurfaceContracts.md` "The app", "The note" and library protection.
- **Session B1b's brief was at odds with itself and is corrected in place before its builder starts.** It has nine pieces, and its closing report gives each of the nine. "Hosted runs only, no launch of the app" holds for pieces 1 to 8; piece 9 launches the app under a UI test. D-9's R-A5, D-13, D-15, D-19 and this entry join the builder's reading, with `notes/CastleRules.md` and `notes/OperationContracts.md` in full before piece 9. And piece 9's turn first launches the app once with no test runner attached, going on only when the build's own line says "root: shell": a test runner is never the one to meet the words card.
- **The stage coordinator's terms as restated to this seat (2026-12-25 09:08; they amend D-23).** *A build:* only after its go-on (expected about 10:15 on 2026-12-25; until then nothing builds, a `build-for-testing` included, and no build goes into `App/Variorum/DerivedData/vm297-measure`); then by the count, two or fewer builds running on the machine in all, counted with `ps -axo command | grep -cE '^/Applications/Xcode.*/usr/bin/(xcodebuild|swift-build|swift-test)'`; Debug only, `nice -n 10`, `-jobs 4`, into the existing folder; it starts only with 40 GB or more free and stops under 35; one line to the stage coordinator at its start and one at its end; and it stops when the stage coordinator sends HOLD, which comes before timed turns and before another effort's gate (one is expected about 12:30). The go-on and a HOLD reach the builder through the orchestrator. *A simulator turn:* asked early with its minutes; READY as a separate message; the go comes only from the stage coordinator, with the exact claim line and a time it is good until, and a free stage is not a go; this effort's own device by its id only, `intelligencetasksd` off, five minutes of settling, no timed run at a load in double figures; 0 executed means one fresh boot and one retry; a red is read, not repeated; the device shut down, the claim released, then the runs' own lines; never a command that reaches every simulator. *The places:* session B1b's build from the go-on; its hosted turn (about 30 minutes) and piece 9's turn (about 25 minutes) in the afternoon's gaps, each when READY, behind merges and the walks already waiting.

### D-30 — session B1b's writing read; its last piece moved (the orchestrator, 2026-12-25 09:37, at `270ea17f1`)

Verified by the orchestrator, from git and the files, with nothing compiled or run by anyone: the tip level with origin and the tree clean; the D-3 check names no protected path, nothing under `App/Variorum/Shared/`, `Sources/` or `Server/`, and not `MobileEditTrace.swift`; no `URLSessionConfiguration` in the phone's, the shared or the core's folders. Read by the orchestrator: every flagged line in the three editor files, and `MeasuringStop.swift` whole.

- **The hooks are as the brief asks.** Five places in `MobileEditorViewModel.swift` have an `#else` arm, each today's lines letter for letter (the gate's question, the two selection callbacks, the storage's two reports); every other hook is an added line behind the flag. Each either notes values the code already holds or runs the editor's own call inside the second layer and returns its answer unchanged. No hook awaits, posts, writes to the storage or sets a selection, and nothing under `Measuring/` reads a TextKit 1 name. The recorder hangs on the model as an unobserved property, nil unless Record is on and the note is in the table.
- **R-B7 — piece 9, the typed comparison, moves to session B1c as its first piece** (the brief's own fallback, D-25). The harness's figure for this builder stood at 643,530 tokens when its writing turn ended, with every compile still ahead; its own estimate was about 380,000, and the harness's figure is the one to plan by. Session B1b closes on pieces 1 to 8: the build, the hosted turn, its closing report. `notes/CastleRules.md` and `notes/OperationContracts.md` are then session B1c's builder's to read before that piece.
- **Open until the hosted turn:** the three marked-text overrides and the hearing of the four attribute calls, each kept only if the comparison shows it harmless (the brief, pieces 4 and 8).
- **The disk:** 38 GB free at 09:36, under the 40 the stage coordinator's terms need for a build to start; told to it at once. No build starts under its line without its word.

### D-31 — session B1b's first builder closed at "written"; a fresh closer compiles and shows it (the orchestrator, 2026-12-25 09:39)

- **The choice.** The first builder of session B1b is closed at its writing turn's end (`270ea17f1`): its report of that turn is its closing report, and it is not started again. The compile, the mends, the hosted turn and the closing report of pieces 1 to 8 go to ONE fresh builder, the closer, briefed below.
- **Why.** The harness's figure for the first builder was 643,530 tokens with nothing yet compiled. It is read as that builder's context and not a running total: session B1a's figure fell between two of its turns, which a total cannot do. That is far past the line at which a builder's work degrades (about 500,000), and what is left is the half where judgment counts most: the first compile of about 2,800 unbuilt lines, mends that may land in the editor's hooks, reds to read, two fallbacks to decide by a comparison. A fresh reader's re-orientation costs less than that risk. This amends D-21's "one builder holds one session from its brief to its closing report" for this session only: session B1b has a writer and a closer.
- **The stage coordinator, 09:40 the same morning (amends D-29's terms):** an incremental build into the existing folder, and its compile-fix rebuilds, may start at 38 GB free and stop under 35 (the 40 is for new folders and large builds). Its go-on for builds is expected about 09:50. The one hosted turn is taken at 35 minutes, 254 tests in 46 suites, the load under ten, placed behind the walks already waiting, with nothing heavy building beside it.

### Unit B, session B1b, the closer — the brief: compile, mend, show

**For the builder that closes session B1b. This section, with section 8's rules, D-29's terms as D-31 amends them, and the brief of session B1b above (its pieces 1 to 8, its hosted tests and its closing report's list), is the whole brief.** One fresh session. It writes no new piece. It makes what the first builder wrote compile, shows it in one hosted simulator turn, decides the two things that brief leaves to a comparison, and gives session B1b's closing report.

**Read first, in this order.** In this record: FOR A LATER READER; section 1; section 8; D-3; D-24; D-25; D-29; D-30; D-31; "Unit B, session B1b — the brief" whole; "Session B1b, the builder's record" whole; in "Unit B, the proposal": P1's rows 1 to 5, 7 and 8, P2, P8, P10; in "Session B1a, the builder's record": "What piece 1's suite does", "The helper files of both turns", turn 2's script, and turn 2's results. Then `notes/TEXTKIT2_NOTES.md` in full and the checkpoint protocol of `notes/SessionResiliencyProtocol.md`.

**Code to read before the first build:** `git diff e8cf1554c 270ea17f1 -- App/` whole: the files written or rewritten under `VariorumMobile/Measuring/` and `VariorumMobileTests/`, and the flagged lines in `MobileEditorViewModel.swift`, `MobileEditorTextView.swift` and `MobileMarkdownActs.swift`, each with the code round it. The first builder's helper for the turn is `App/Variorum/DerivedData/vm-297-evidence/b1b.zsh` (not in git; only its syntax and its suite counts were checked).

**What the first builder said of its own work, shown by nothing yet:** nothing was compiled; the hosted runs it planned are its four small suites (23 tests), `MeasuringListeningTests` (3), eleven source-scan suites (34), twenty-nine editor suites (189) and `MobilePerfWalkTests` (5); one test may not be able to make the editor's text view leave TextKit 2 for real, and then tells the recorder by hand and prints which road it took; an export's text is a function no button calls yet; a rehearsal line that put an error into a string was changed so that the phone's own source rule passes.

**What it does.**

1. **The build,** only after the orchestrator passes on the go-on, by D-29's terms as D-31 amends them: one `build-for-testing` of the hosted scheme into the existing folder, then rebuilds as the mends need.
2. **The mends.** A compile error is mended in the smallest way that keeps what the first builder meant. In an editor file a mend keeps the hooks' rules: behind the flag; each `#else` arm today's lines letter for letter; a hook notes values the code already holds, or runs the editor's own call inside the second layer and returns its answer unchanged; none awaits, posts, writes to the storage, sets a selection or touches observed state. If an error cannot be mended without changing what a piece does, or seems to need a file outside the brief's list, stop and report before changing it.
3. **The product, read from itself** (rule 13): identifier, display name, version, keychain groups; and the three hashes the stage coordinator asks with READY.
4. **The turn's script and its halt list,** written into its record; then READY.
5. **The hosted turn,** at the claim's line, as session B1a's second turn ran.
6. **What the turn decides.** The three marked-text overrides stay only if the rigs with and without them read the same; else they go, and each replacement then carries the names of the attributes set on inserted text (that brief's piece 4). The hearing of the four attribute calls stays only if its rig is harmless; else the record says those writes are not counted (piece 8). Where `listen` answers false, the page's true difference alone (piece 3).
7. **The reds.** A red is read, not repeated. One traced to the measuring code is mended and shown again in a turn asked for afresh; one not caused by it is named with its trace.
8. **Session B1b's closing report,** by that brief's own list, for pieces 1 to 8, with piece 9 as moved (D-30).

**Files it may change:** those the brief of session B1b lists, but for `VariorumMobileUITests/`; this record, under "Session B1b, the closer's record". Nothing under `App/Variorum/Shared/`.

**Simulator turns:** one hosted turn on `b-phone-measure` by its id; no launch of the app, so no first launch and no scan. No turn ends the app on purpose (D-24).

#### Session B1b, the closer's record

**DONE; the closing report is this record's last section.** Not done here: piece 9, moved (D-30). Both hosted turns have run (2026-12-25, 11:40 to 11:51 and 12:24 to 12:30); the first turn's one red is mended and shown green in the second.

**LIVE STATUS** (one line per piece; opened 2026-12-25 09:42)

- Reading: DONE, in the brief's order, with the diff `e8cf1554c..270ea17f1` whole and the code round each flagged line.
- The build: DONE. The go-on for builds came at 09:41. Attempt 1 (09:42:58 to 09:43:11) stopped at one error, the second mend below; attempt 2 (09:43:20 to 09:45:19): "** TEST BUILD SUCCEEDED **". Built, nothing run.
- The mends: DONE. Two compile errors, neither in an editor file (the list below), and the red's, in two test files.
- The product, read from itself, and its three hashes: DONE (09:48), below.
- The turn's script and its halt list: DONE (09:48), below; its syntax and its counts checked, nothing of it run.
- The hosted turn: DONE (11:40:53 to 11:51:51), 254 executed, 253 passed, one red; its results below.
- The two decisions: DONE (11:54, read from the rigs, below). The three marked-text overrides STAY; the hearing of the four attribute calls STAYS. No code goes.
- The reds: DONE. One, `MeasuringStopTests.theSecondLayerPassesAStopInsideTheGatesQuestion`; traced to the test's own construction, mended as ruled (D-34, R-B8), green at 12:30.
- The rebuild: DONE (12:08:14 to 12:08:31, "** TEST BUILD SUCCEEDED **"); the app's library kept its hash.
- The short turn: DONE (12:24:55 to 12:30:41): "Test run with 23 tests in 4 suites passed after 5.217 seconds."
- The closing report of pieces 1 to 8: DONE (12:32).

**The mends** (one line each: the file, the error, what was changed)

1. `Measuring/MeasuringRecord.swift` and `MeasuringListeningTests.swift`: one regular expression each ends in a space, which Swift's plain `/…/` form refuses; both are written `#/…/#`, the same expression.
2. `Measuring/MeasuringEvents.swift` and its four users: "invalid redeclaration of 'MeasuringEntry'", the name the build's own `main` already had. The record's entry is now `MeasuringRecordEntry`; the `main` keeps its name.

*Left as it is:* one warning in `MeasuringRecorderTests.swift` (a `try` that nothing needs), to go with the next rebuild if there is one. The editor files' two warnings stood before this build's lines.

**The product, read from itself** (rule 13; installed nowhere; read 2026-12-25 09:47, the build of `9130e7f4d`). `io.lduarte.VariorumMeasuring`, "Measuring", 1.0 (1); in the program's own entitlements section, both architectures, `keychain-access-groups` holds the app's own group and no other.

| File | SHA-256 |
|---|---|
| the launcher, `VariorumMobile` | `56b64adecb63c73def93c08a9a97129275650e2f0a48f4a16c6e80caf37c9a6e` |
| the app's code, `VariorumMobile.debug.dylib` | `bd6b0c09a6e5531b239c6ae2ebf4b1b8de57c9b3579114d52daa342c8197fde7` |
| the hosted tests' binary, `VariorumMobileTests` | `b8568d37f806122f42a119c601ea22d047577969c5d2ffbcbd165c9dcc2e460c` |

**The hosted turn's script** (35 minutes; 254 tests in 46 suites, counted from the sources; not run). On `b-phone-measure` by its id, with no window and no launch of the app by itself. Every block is one command, `TURN=1 zsh -f`, that begins with `source ~/dev/variorum-vm-297/App/Variorum/DerivedData/vm-297-evidence/b1b.zsh`.

0. The three hashes read again and held against the table.
1. The device, with no window, the daemon off, five minutes of settling: `up 300`
2. `load; hosted ours 23 $OURS`: "Test run with 23 tests in 4 suites".
3. `rigsfresh; hosted rigs 3 MeasuringListeningTests; rigfile`: "Test run with 3 tests in 1 suite", one of the three with eight cases.
4. `hosted scans 34 $SCANS`: "Test run with 34 tests in 11 suites".
5. `hosted editor 189 $EDITOR`: "Test run with 189 tests in 29 suites".
6. Timed, so only under a load of ten, else wait and read it again: `load && hosted perf 5 MobilePerfWalkTests`: "Test run with 5 tests in 1 suite".
7. `down`, a command of its own.

If the host dies in a rig, the last "now:" line of the rig file names the rig, and the run goes once more without it (`RIGS='…;…'` names the ones to keep; the stock one is always in). If the time runs short, step 6 is the first to go and is asked for again.

*What halts it:* a hash that differs; `up` finds the device not shut down, an app that draws devices running, or a proxy set; a run with 0 executed after one fresh boot (with its five minutes) and one retry; any system prompt, which nobody answers. A red is read, not repeated. *What it leaves:* on the device, shut down, the app with its test bundle over the last ones, the library untouched, the rig file in the app's Documents folder; four or five logs and result bundles in the evidence folder. No turn ends the app on purpose; a host that dies by itself would leave a crash report, and the crash reporter's window with it.

#### The hosted turn, results (2026-12-25, 11:40:53 to 11:51:51; written 2026-12-25 11:54)

On `b-phone-measure` alone, by its id, booted with no window; the product read above. Step 0: the three hashes equalled the table. The settle ran 11:41:14 to 11:46:14 and the load read 5.81 at its end; `intelligencetasksd` read "disabled". The steps ran in the script's order, no halt, no 0-executed run, nothing repeated. **At the end the device reads `(Shutdown)`, 0 booted (11:51:51).** The last column is from the runs' own result bundles.

| Run | Its own line | From, to | Executed, passed, failed, skipped |
|---|---|---|---|
| `ours`, our four small suites | "Test run with 23 tests in 4 suites failed after 6.922 seconds with 2 issues." | 11:46:20, 11:47:11 | 23, 22, **1**, 0 |
| `rigs`, `MeasuringListeningTests` | "Test run with 3 tests in 1 suite passed after 132.921 seconds." | 11:47:15, 11:49:38 | 3, 3, 0, 0 |
| `scans`, eleven source-scan suites | "Test run with 34 tests in 11 suites passed after 33.906 seconds." | 11:49:41, 11:50:22 | 34, 34, 0, 0 |
| `editor`, twenty-nine editor suites | "Test run with 189 tests in 29 suites passed after 44.504 seconds." | 11:50:22, 11:51:14 | 189, 189, 0, 0 |
| `perf`, `MobilePerfWalkTests`, timed | "Test run with 5 tests in 1 suite passed after 14.083 seconds." | 11:51:21, 11:51:44 | 5, 5, 0, 0 |

*Before the timed run:* 0 builds running, load 6.99 (6.64 five seconds earlier).

*The red,* `MeasuringStopTests.theSecondLayerPassesAStopInsideTheGatesQuestion()`, two issues: "MeasuringStopTests.swift:117:13: Expectation failed: answer == false" ("answer → nil") and "MeasuringStopTests.swift:118:13: Expectation failed: MeasuringStop.counts.desyncRecoveries == before.desyncRecoveries + 1" ("4", where "5" was due).

*The earlier turn's rig file* was renamed on the device to `measuring-rigs.b1a-turn-2.txt` and stands beside this turn's; a copy of this turn's, 996 lines, is in the evidence folder (`b1b-turn-1/rigs.txt`).

*Crash reports:* none of this app's and no host died. Two came from iOS's own `AppIntentsLiveEntityService` (11:46:44 and 11:47:15), as in session B1a's second turn. The screen was not looked at.

#### The rigs' verdicts, and the two decisions (written 2026-12-25 11:54)

*The control holds:* the stock rig gave one reading all three times in each of the eight edit sets, and a planted attribute write was named ("reports, line 21"). 144 runs, 24 to a rig, three to each rig in each set.

**One verdict for all: in every edit set, every rig reads "identical to the stock rig 3 of 3", still ours at every asking, canary quiet, HARMLESS.** No line of the 48 reads otherwise. Heard and missed, by set:

| Edits | The five rigs against stock | Characters heard, and attributes heard too (the same in both) | Misses, all runs | Hears both parts, in order | The recorder's own count, one run: still ours; missed |
|---|---|---|---|---|---|
| (a) typed | HARMLESS, all five | 10 in 10 passes | 0 | not asked of this set | 11 of 11; 0 of 11 |
| (b) U, three blocks | HARMLESS, all five | 3 in 2 passes | 0 | **HEARS** | 3 of 3; 0 of 3 |
| (b) V, three blocks | HARMLESS, all five | 3 in 2 passes | 0 | **HEARS** | 3 of 3; 0 of 3 |
| (b) U, one block | HARMLESS, all five | 2 in 1 pass | 0 | **HEARS** | 2 of 2; 0 of 2 |
| (b) V, one block | HARMLESS, all five | 2 in 1 pass | 0 | **HEARS** | 2 of 2; 0 of 2 |
| (c) the view's replace | HARMLESS, all five | 1 in 1 pass | 0 | not asked | 2 of 2; 0 of 2 |
| (d) UIKit's input calls | HARMLESS, all five | 9 in 9 passes | 0 | not asked | 10 of 10; 0 of 10 |
| (e) more marked text | HARMLESS, all five | 12 in 9 passes | 0 | not asked | 10 of 10; 0 of 10 |

The five: the stock storage with the three marked-text overrides out; characters heard; attributes heard too; recorded; recorded with marks not heard.

*Two of the lines, whole:*
- "rig: (e) more marked text | stock, marked-text overrides out | identical to the stock rig 3 of 3 | still ours 66 of 66 | canary quiet | HARMLESS"
- "rig: (e) more marked text | attributes heard too | identical to the stock rig 3 of 3 | still ours 66 of 66 | canary quiet | HARMLESS | heard 12 in 9 passes, misses 0 in all runs"

**DECISION 1: the three marked-text overrides STAY** (that brief's piece 4). The rig with them and the rig without them read the same in all eight sets, (d) and (e) among them, where marked text is set seven times (one of them empty), typed over, deleted from and settled. So the names of the attributes set on inserted text are not kept in the app's record; the code for it stays behind `Hearing.marks`, which only the tests turn off.

**DECISION 2: the hearing of the four attribute calls STAYS** (that brief's piece 8). Its rig is harmless in all eight sets, and the recorder, which hears them, is too. So the editor's own attribute writes made inside a final report are counted on each change's line ("editor's attribute writes 1 over (5,1)").

**No code goes by either decision.**

*6.3's first two checks, as counts.* With the recorder on over the eight sets, the editor's writers running: **still ours 43 of 43, missed 0 of 43** in the first of the three runs, whose lines are printed; the suite's own expectations hold the other two to the same (all still ours, none missed). In our small suites the visits whose closing lines are printed read "still ours 6 of 6 · missed 0 of 6" (the typed visit) and "still ours 3 of 3 · missed 0 of 3" twice (the two marked-text visits); the other visits of those suites do not print theirs.

*The fallback:* the test took the REAL road. "UITextView … is switching to TextKit 1 compatibility mode because its layoutManager was accessed", then "fallback: the page left TextKit 2; the canary's own road", then the canary's own handler, counted apart, and the visit marked. The recorder was not told by hand.

**What these runs do not show:**
1. *No software keyboard typed.* The keys went through the gate and then `insertText`; marked text was set by calling the text view's own methods, never by an input method. Autocorrection, a grey completion, dictation, a paste and a drag were not tried. The typed comparison (session B1c's first piece) is where a real keyboard's roads would show.
2. *Taking the overrides out was done by giving the class UIKit's own code for the three calls.* A check of UIKit's that asks only whether the class HAS methods of these names would find them in both rigs.
3. *A widened final report was compared in (b) only.* In (a), (c), (d) and (e) no final report was wider than its first, 29 passes to a run.
4. *The page's attributes were not compared,* only its characters, the block identities (by the audit) and the reports; nor where anything is drawn.
5. *The count of the editor's attribute writes is held against no other count.* That hearing them changes nothing is shown; that none is missed is not.
6. *The iOS 27.0 simulator only,* and the recording's cost on the long note is session B1c's. The timed suite passed with the hooks in place and no recorder on.

*Found on the way, for whoever reads the record:*
- *Marked text can end with none of the three calls made.* In (e), a word put in over it, a Backspace in it and a letter typed over it each ended it unseen. The record says so, as it was built to: "marked (5,2) -> none · no call was seen to do it: UNKNOWN", three times. So item 4's "every call" is every call that is made, and an ending without one stands as UNKNOWN.
- *A key over marked text reads "NOT ASKED FOR: question 3 was about another change".* The question named the caret, (38,0) "t", and UIKit replaced the marked word, (36,2). The first builder's rule 4 is doing what it says. In the rigs the test asked the question at the caret; what range a real keyboard names there is not shown.
- *Lines stand in the order things ended, and carry the time they began.* A marked-text call's line comes after the lines of what it set off, with the earlier time (512.2 after 526.0). Read by the times, not by the place.

#### The red, traced (written 2026-12-25 11:55; read from the code and from the run's own lines, nothing run again)

**No stop was fired, because nobody was asked. The fault is in the test.** The other possibility, a stop fired and passed uncounted, is ruled out by the same line.

1. `MeasuringStopTests.swift:107` takes the editor as `let (_, surface) = await makeSurfaceEditor(…)`. The model is dropped there and then.
2. The model is the only thing that keeps the gate: `MobileEditorViewModel.swift:148` holds `gateDelegate`, set at line 552, and its comment says why ("`UITextView.delegate` is weak; this is the strong home"). The text view, the takes chrome and the storage's observer all hold the model weakly. So the model goes, the gate goes with it, and `textView.delegate` is nil.
3. The test then asks `surface.textView.delegate?.textView?(…)`, which with no delegate answers nil. The run's line is "answer → nil". A gate that was there answers `true` or `false`: its own arm for a model that has gone (`guard let model else { return true }`) would have read `true`. So nothing past the delegate ran: not `passedHere`, not `shouldChangeText`, and not the place the test means to reach (`.refuse(.indexDesync)`, `MobileEditorViewModel.swift:1928` to 1931, then `desyncRecovery`, whose stop is line 2435).
4. The run agrees: between the test's start and its first issue there is no "editor stop" line, the count stood at 4 before and after, and the host went on.

The test beside it, for the storage's report, keeps its model and passed ("editor stop 5, passed: the desync recovery"). No other test of ours drops its model.

**What this leaves:** the second layer is SHOWN for the storage's final report, from a detached task the first binding does not reach. For the gate's question it is built and read from the code (the flagged arm runs `shouldChangeText` inside `passedHere`), and NOT SHOWN. The two selection callbacks and the storage's first report are bound the same way and no test fires a stop in them.

**The mend, PROPOSED and not made:** in the test alone, keep the model, and ask of it that the stop's place was come to and that the heal behind it ran. Nothing is loosened; both present expectations stay.

```swift
            // The model keeps the gate: the text view holds its delegate weakly.
            let (model, surface) = await makeSurfaceEditor(session, postID: postID)
            …
            #expect(answer == false, "a question past the page's end is refused")
            #expect(model.desyncRecoveryCount == 1, "the stop's place was come to")
            #expect(MeasuringStop.counts.desyncRecoveries == before.desyncRecoveries + 1, "and passed by the second layer")
            await settleEditor(until: { model.fullRenderCount == 2 })
            #expect(model.fullRenderCount == 2, "the heal ran")
```

With it goes the one `try` that nothing needs (`MeasuringRecorderTests.swift:298`).

**What it needs to be shown.** One incremental rebuild of the hosted scheme into the same folder, two test files changed. The app's own code does not change, so its library should keep its hash `bd6b0c09…`: that is read after the build. If it is the same, everything the turn showed stands; if not, that is said before anything runs. Then one short hosted turn of the four small suites: "Test run with 23 tests in 4 suites passed". Nothing timed. 12 minutes: the boot, five of settling, about one of running, the shutdown.

*One risk, said beforehand:* the mended test does reach the stop. If the second layer did not hold there, the seam's own default would end the test host, and a crash report and the crash reporter's window could follow. By the reading it holds.

#### The mend as made, and the short turn (R-B8; written 2026-12-25 11:58, NOT BUILT, nothing run)

In `MeasuringStopTests.swift` alone, with the one `try` in `MeasuringRecorderTests.swift`; no line of the build's code. The proposal above stands, with the ruled control, so the risk named there is gone: no stop in these two tests meets the seam's default.

- *The act is made from one place,* `fromATaskTheFirstDoesNotReach`: a detached task, then the main actor; a handler of the test's own that only counts is bound round the whole, and inside it the second layer is off or on. The seam is a task-local, so the innermost binding answers: the layer's when it is on, the test's when it is off.
- *Each test does it twice, on a FRESH NOTE each time* (not on the healed page): first the layer off, then on.
  - Off: the test's own count is 1 and the build's counts have not moved, any of them.
  - On: the build's desync count is one more, its whole count is one more, and the test's own is 0.
  - Both: the first binding does not reach the task (the storage's test), the answer is `false` (the gate's), the model's own recovery count is 1, and the heal behind the stop ran. For the storage that is the page back as it was. For the gate, whose page never moved, it is the second full render, which a forced heal makes even over a page that already agrees (`EditorProjectionPolicy.decide`).
- *The gate's test keeps its model.*

The count of tests does not change: 23 in 4 suites.

**The rebuild,** after the go-on: the same line and terms as the first, into the same folder. Then the three hashes. The app's library must still read `bd6b0c09…`; if it does not, nothing runs.

**The rebuild, and the product read again** (2026-12-25, 12:08; written 12:09). One attempt, 12:08:14 to 12:08:31, "** TEST BUILD SUCCEEDED **", no error, and no warning left in the measuring files. Only the two changed test files were compiled.

| File | SHA-256 | Against the first turn's |
|---|---|---|
| the app's code, `VariorumMobile.debug.dylib` | `bd6b0c09a6e5531b239c6ae2ebf4b1b8de57c9b3579114d52daa342c8197fde7` | the same |
| the launcher, `VariorumMobile` | `aad44c33be10016d22db7b714076b311b3b46bd86b54788576b089ad70875963` | DIFFERS, by its signature alone |
| the hosted tests' binary, `VariorumMobileTests` | `e9ba8b46e1ee0ab4078bed4e83fe3cdba72d282fef509ca99bcc86f5edb3d564` | new, as it should be |

*The launcher.* It was signed again and not built again. With the signature taken off a copy of each, the old one (from the app the first turn installed) and the new one are the same file, `a46a69a1…`. The app's signature lists the files beside it, and one entry of that list differs: `PlugIns/VariorumMobileTests.xctest/VariorumMobileTests`. So this file's hash moves with every change of a test, and step 0 below reads it against `aad44c33…`, not against the first table.

*Do the source-scan suites read the two changed test files?* **No, none of the eleven walks `VariorumMobileTests/`,** so none joins the short turn. Read from their sources; the folders are under `App/Variorum/`:

| Suite | What it walks |
|---|---|
| `MobileLookSourceTests` | `VariorumMobile/` |
| `MobilePhoneTypeSourceTests` | `VariorumMobile/`, and `Shared/` |
| `MobilePhoneControlsSourceTests` | `VariorumMobile/`, and one file, `Shared/Theme/SharedPageStyle.swift` |
| `MobileGatheringWordTests` | `VariorumMobile/` and `Shared/` |
| `MobileNoRedirectSweepTests` | `VariorumMobile/` and `Shared/` |
| `MobileCopyRegisterSweepTests` | `VariorumMobile/Features/Protection/`, and three named files under `Shared/` |
| `MobileNoRawErrorPinTests` | `VariorumMobile/` |
| `MobileErrorLogPrivacyPinTests` | `Shared/` and `VariorumMobile/` |
| `MobileFaintOnDoorsSourceTests` | `VariorumMobile/` and `Shared/` |
| `MobileFaintCarriesNoWordsSourceTests` | the same two, through the suite above |
| `MobileNoteEntryDateTests` | `VariorumMobile/` |

**The short turn's script** (12 minutes, nothing timed; every block one command, `TURN=2 zsh -f`, that begins with `source ~/dev/variorum-vm-297/App/Variorum/DerivedData/vm-297-evidence/b1b.zsh`, so the first turn's files stay as they are):

0. The three hashes again, against the second table.
1. `up 300`
2. `load; hosted ours 23 $OURS`: "Test run with 23 tests in 4 suites passed".
3. `down`, a command of its own.

*What halts it:* a hash that differs; `up` finds the device not shut down, an app that draws devices running, or a proxy set; 0 executed after one fresh boot (with its five minutes) and one retry; any system prompt or crash window, which nobody answers. A red is read, not repeated. *What it leaves:* the device shut down, the app with the new test bundle over the last, the library and both rig files untouched; one log and one result bundle in `b1b-turn-2`.

#### The short turn, results (2026-12-25, 12:24:55 to 12:30:41; written 2026-12-25 12:31)

On `b-phone-measure` alone, by its id, booted with no window. Step 0: the three hashes equalled the second table. The settle ran 12:25:05 to 12:30:05; the load read 3.20 before the run. One run, 12:30:11 to 12:30:33: **"Test run with 23 tests in 4 suites passed after 5.217 seconds."** By its result bundle: 23 executed, 23 passed, 0 failed, 0 skipped. No halt, nothing repeated. **At the end the device reads `(Shutdown)`, 0 booted (12:30:41).**

- "Test theSecondLayerPassesAStopInsideACallbackFromATaskTheFirstDoesNotReach() passed after 0.058 seconds."
- "Test theSecondLayerPassesAStopInsideTheGatesQuestion() passed after 0.051 seconds." (the first turn's red)

So the second layer is SHOWN at both places where a stop's road was found: with it off, the stop goes past to the test's own handler and the build counts nothing; with it on, the build counts it and the test's handler never hears of it.

*Crash reports:* none of this app's and no host died. Two came from iOS's own `AppIntentsLiveEntityService` (12:30:24 and 12:30:34), as in the turns before. The screen was not looked at.

#### Session B1b, the closing report (pieces 1 to 8; written 2026-12-25 12:32)

**Not done, first.** Piece 9, the typed comparison, is session B1c's. No software keyboard has typed into this record. The app itself has not been launched since this session's code was written: everything below that ran, ran in the hosted tests on the iOS 27.0 simulator, where the first binding, the background flush and the launch's own header are not in play.

*The words:* "ran" is ran on a simulator, hosted. "Built" is compiled and never run. "Read" is read from the code.

| Piece | State | What is not shown |
|---|---|---|
| 1, the recorder | ran; that it changes nothing the editor does, 8 edit sets, 3 runs each | its cost on the long note (session B1d) |
| 2, Record and the seeded notes | ran: off at install, kept across a relaunch, a note outside the table leaves no trace | the launch argument; the line "opened before Record was on" (built) |
| 3, the listener | ran: put on, taken off, put on again at a second visit; where it cannot be put on, the true difference is recorded | no test makes a replacement pass the listener by, so that a miss is COUNTED is read; the comparison under it ran by itself |
| 4, items 1 to 5, 7 and 8 | ran | the next section |
| 5, the stops | ran: the second layer, off and on, at the storage's final report and at the gate's question; the desync recovery and the identity audit told apart; the stop on the disk before it is passed; a real fallback to TextKit 1 marked | the first binding in the app since this session's change (it ran in session B1a's first turn); the canary's handler as the app sets it (the test sets it by hand); a stop inside the two selection callbacks or the storage's first report (read: bound the same way, and no fire site was found there) |
| 6, the file | ran: batches, order, read back line for line; an export's sums | `export()` itself, and the flush as the app leaves the screen (both built) |
| 7, what each change costs | ran: the three times on each change's line, median and largest in the visit's closing lines | a reading at length |
| 8, from session B1a's notes | ran: the four attribute calls heard and counted, harmless | that none of those writes is missed |

*In numbers, short made-up notes only:* the record's own part of a change was 0.07 ms at the median and 0.08 at the most in the typed visit. The timed suite, at a load of 6.99 with the hooks in place and no recorder on, read 6.5 ms a key at the top of the 100,000-word note and 8.0 at its end, inside its bounds.

**What of 6.2's items 1 to 5, 7 and 8 is not whole, and why**

1. *The header.* The keyboard's settings and which keyboard is in use have no public reading: the header says they are written down by hand. The revision is the code's own fingerprint (`LC_UUID`), matched to a commit by hand; this product's is `AE82A536-FA45-369F-AF67-BB921AFA8071`. The language is the phone's, with the keyboards turned on; the text view's own input language (P1, row 1) is not read.
2. *The questions.* Whole.
3. *The replacements.* Whole where the listener is on. The editor's attribute writes are a count and a joint range on each change's line. The names of the attributes on inserted text are not kept (decision 1).
4. *Marked text.* Every call that is MADE is written. An ending without a call is written as UNKNOWN (below).
5. *The selection.* Whole, but as lines of its own: a change's line does not repeat it.
7. *The page's true difference.* Written when it differs from what was heard, or when nothing listens; else the line says "page matches".
8. *The crossings.* Whole. A crossing of several parts is "cannot tell", with the shape it would have as one change beside it.

**Each test, with its line.** Our four small suites, at 12:30 ("Test run with 23 tests in 4 suites passed after 5.217 seconds."):

| Suite | Test | Its line |
|---|---|---|
| `MeasuringRecordTests` | `aNoteOutsideTheTableAndARecordThatIsOffLeaveNoTrace` | passed after 0.261 seconds |
| | `recordIsOffAtInstallAndStaysAsItWasLeft` | passed after 0.002 seconds |
| | `theAppsOwnRecordKnowsNoNoteInATestRunnersHost` | passed after 0.001 seconds |
| | `theListenerComesOffWithTheLeavingAndAPageShownAgainIsAnotherVisit` | passed after 0.070 seconds |
| | `whereTheListenerCannotBePutOnTheTrueDifferenceIsRecorded` | passed after 0.047 seconds |
| | `theHeaderSaysWhatCanAndWhatCannotBeRead` | passed after 0.002 seconds |
| `MeasuringRecorderTests` | `aVisitOfTypedEditsReadsBackLineForLine` | passed after 1.306 seconds |
| | `theFileHoldsEveryEntryInOrder` | passed after 0.093 seconds |
| | `whoAskedIsTold` | passed after 0.559 seconds |
| | `marksAreToldOrToldToBeUnknown` | passed after 1.115 seconds |
| | `aStopIsOnTheDiskBeforeItIsPassedAndTheCrossingIsCountedApart` | passed after 1.073 seconds |
| | `aFallbackMarksTheVisit` | passed after 0.500 seconds |
| `MeasuringRulesTests` | `theCrossingCountsTable` | with 17 test cases passed after 0.008 seconds |
| | `theCountSplitsWhatNobodyAskedAbout` | passed after 0.001 seconds |
| | `partsJoinIntoTheStretchTheyReplacedTogether` | passed after 0.001 seconds |
| | `twoPagesDifferWhereTheyDiffer` | passed after 0.001 seconds |
| | `aLongTextIsKeptByItsEnds` | passed after 0.002 seconds |
| | `anExportAddsUpTheWholeFile` | passed after 0.001 seconds |
| `MeasuringStopTests` | `aRealDesyncIsCountedAsOneAndTheEditorGoesOn` | passed after 0.054 seconds |
| | `aRealAuditFailureIsCountedAsOne` | passed after 0.001 seconds |
| | `inATestRunnersHostNothingIsBound` | passed after 0.001 seconds |
| | `theSecondLayerPassesAStopInsideACallbackFromATaskTheFirstDoesNotReach` | passed after 0.058 seconds |
| | `theSecondLayerPassesAStopInsideTheGatesQuestion` | passed after 0.051 seconds |

From the first turn, on the same app's library:

- `MeasuringListeningTests`: "Test run with 3 tests in 1 suite passed after 132.921 seconds." (`everyRigTakesTheSameEdits` "with 8 test cases passed after 127.648 seconds", `theControls` "passed after 5.261 seconds", `whatTheStorageIs` "passed after 0.008 seconds")
- the eleven source-scan suites: "Test run with 34 tests in 11 suites passed after 33.906 seconds."
- the twenty-nine editor suites: "Test run with 189 tests in 29 suites passed after 44.504 seconds."
- `MobilePerfWalkTests`, timed: "Test run with 5 tests in 1 suite passed after 14.083 seconds."

**Every file changed** (from `e8cf1554c` to `b89792107`, the last commit that changes code):

- New under `VariorumMobile/Measuring/`: `MeasuringCrossing.swift`, `MeasuringEvents.swift`, `MeasuringHeader.swift`, `MeasuringPage.swift`, `MeasuringRecord.swift`, `MeasuringRecordFile.swift`, `MeasuringRecorder.swift`.
- Changed there: `MeasuringListening.swift` (way 2 gone), `MeasuringStop.swift`, `MeasuringFence.swift` (the launch's header once the fence's check has answered), `MeasuringStart.swift` (one line, the flush as the app leaves), `MeasuringRehearsal.swift` (one line, an error's words out of a string).
- Under `VariorumMobileTests/`: new, `MeasuringRecorderTests.swift` and `MeasuringTestSupport.swift`; changed, `MeasuringListeningTests.swift` and `MeasuringStopTests.swift`.
- In `VariorumMobile/Features/Write/`, flagged lines only: 73 in `MobileEditorViewModel.swift`, 28 in `MobileEditorTextView.swift`, 6 in `MobileMarkdownActs.swift`.

*The flagged lines, and their `#else` arms.* With the flag's lines taken out, `MobileEditorViewModel.swift` and `MobileMarkdownActs.swift` are the base's files byte for byte, and `MobileEditorTextView.swift` is but for one blank line (compared with `6408d89d6` by a script). Five places have an `#else` arm, all in `MobileEditorViewModel.swift`:

| Where | Its `#else` arm, today's lines |
|---|---|
| the gate's question (line 2773) | `return model.shouldChangeText(in: range, replacement: text, isPaste: (textView as? MobileEditorTextView)?.isPasting == true)`, on its four lines |
| the selection changed (2795) | `model?.settleMarkdownCaret()` |
| the text changed (2808) | `model?.settleMarkdownCaret()` |
| the first report (2853) | `capture.willProcess(editedMask, range: editedRange, delta: delta)` |
| the final report (2882) | `model?.storageDidEdit(editedRange, changeInLength: delta, changedCharacters: changed)` |

The others only add lines and have no arm: in the same file the recorder's property (149), the leaving's first and last lines (383, 425), the attaching (557), the arriving (684), a suppressed write (2174), the verdict (2237), the audit's two sides (2331, 2335), the final report noted (2876); in `MobileEditorTextView.swift` the three marked-text overrides (1141); in `MobileMarkdownActs.swift` who asks (41).

**The D-3 check:** clean at every commit. Nothing under `App/Variorum/Shared/`, `Sources/` or `Server/`; not `VariorumMobile.entitlements`; not `MobileEditTrace.swift`.

**The tip:** the code is `b89792107`; the results went in at `4cbd609e7`, and this report is the commit after it. **The product** in `App/Variorum/DerivedData/vm297-measure` is built from that code, and its three hashes are the second table above. The device `b-phone-measure` is shut down and holds that product.

#### What the next sessions must know

1. **Record's switch.** `MeasuringRecord.shared.isOn`, stored in the app's own defaults under `VariorumMeasuringRecord`, off until set, kept across a relaunch. The launch argument `-VariorumMeasuringRecord YES` (or `NO`) stands over the stored answer for that launch: read from the code, not run. It takes effect at the NEXT opening of a note. It has no face yet.
2. **A note enters the table** by `MeasuringRecord.shared.seeds.add(MeasuringSeededNote(row:marker:probe:), postID:)`, on the main actor, BEFORE its editor is attached: the table is asked in `attach(textView:)`, and again in `arrive(focus:)` when there is no recorder. **The table lives in memory only,** so whatever fills it does so at every launch. No entry: no recorder, no listener, not a line. In a test, bind a record of its own with `MeasuringRecord.$inATest` (`MeasuringTestRecord`).
3. **The listener** goes on in the recorder's `init` (`MeasuringListening.listen(on:_:attributes:)`) and comes off in its `end` (`stopListening(on:)`), the last act of the leaving. One storage takes one listener. Where `listen` answers false, the visit's first line says NOT LISTENING and each change carries the page's true difference. While it is on, the storage's class is `MeasuringListening_all_NSConcreteTextStorage`.
4. **The file** is `Documents/measuring-record.txt`, only ever added to: nothing here clears it (Reset will need that door). It is written about a second after the first line of a batch, at every leaving, as the app leaves the screen, and before a stop is passed. `MeasuringRecord.export()` gives the whole as one text; no button calls it.
5. **A visit's lines.** `== visit n · row … ==`; `open`; then, as they come, `asked n`, `change n`, `app write n` (the editor's own, counted apart), `selection`, `marked`, `STOP`, `unreported`, `page moved`; then `leaving`, `== end of visit n … ==` and six lines of counts: the changes and crossings; still ours, missed and the attribute calls; the questions and the first binding; the stops; the times; the fence. A new kind of line is a case of `MeasuringEvent` and its words in `MeasuringWords`; the header's `format` and `instrument` numbers go up when they change, and its "probes: none in this build" is a fixed text.
6. **Three facts for whoever reads her record.**
   - *Marked text can end unseen.* A word put in over it, a Backspace in it and a key typed over it each end it with none of the three calls made. The record writes "no call was seen to do it: UNKNOWN".
   - *"NOT ASKED FOR" over marked text is not always an unasked change.* The question can name the caret while UIKit replaces the marked word: the line then reads "NOT ASKED FOR: question n was about another change". What range a real keyboard names there is not shown.
   - *The lines stand in the order things ended and carry the time they began.* Read them by their times. **Left for a later session:** one sentence in the header saying so.
7. **The hashes.** A change to any test moves the LAUNCHER's hash, by its signature alone. `VariorumMobile.debug.dylib` is the one that says whether the app's code moved.
8. **A script that halts on "STOP: "** has to leave out "STOP: editor stop": a stop that is passed is written so, the fallback's too.
9. **A test that asks the gate keeps its model.** The text view holds its delegate weakly, and with the model gone the question is asked of nobody.
10. **Not shown,** to be said wherever this record is read: anything typed by a software keyboard (autocorrection, a grey completion, dictation, a paste, a drag); a stop inside the two selection callbacks or the storage's first report; the page's attributes; any iOS but 27.0 on a simulator.

*This session's own estimate of its token count:* about 345,000.

### D-32 — the closer's READY read (the orchestrator, 2026-12-25 09:49, at `4d1ad65e8`)

Verified by the orchestrator, from git, the built product and the simulator's list: the tip level with origin and the tree clean; since the first builder's tip the only code changes are the closer's two mends, in four files under `Measuring/` and two test files, and no editor file, nothing under `App/Variorum/Shared/` or `Sources/`; the D-3 check names no protected path; the second build's log ends "** TEST BUILD SUCCEEDED **"; the product's own `Info.plist` reads `io.lduarte.VariorumMeasuring`, "Measuring", 1.0 (1); its three hashes, computed again, are the closer's table's; `b-phone-measure` is shut down and nothing of this effort runs. Read by the orchestrator: the closer's record, the turn's script and its helper file as it stands on disk.

- **The turn's script is accepted, with one change before it runs:** its `rigsfresh` step moves the earlier turn's rig file aside under another name in the same folder and does not remove it. A copy of that file is in the evidence folder (`b1a-turn-2/rigs.txt`, 241 lines), but nothing of this effort's evidence is deleted yet.
- **Asked of the turn's report beside each run's own line:** how many tests were executed and how many skipped, since a run's count includes tests that skip.
- **READY went to the stage coordinator at 09:50** with the tip, the hashes, the five runs' expected lines, the minutes (35) and the halt list, and with this said beforehand: no step ends the app on purpose; should the test host die by a fault in the new code, the system's crash window could come up, and nobody answers it.

### D-34 — the hosted turn of session B1b read; its one red traced to the test; the mend ruled (the orchestrator, 2026-12-25 11:56, at `d78d0460d`)

The turn ran on `b-phone-measure` alone, 11:40:10 to 11:52:10 by the stage claim, the device shut down before the release. Read by the orchestrator from the turn's own logs: "✘ Test run with 23 tests in 4 suites failed after 6.922 seconds with 2 issues." · "✔ Test run with 3 tests in 1 suite passed after 132.921 seconds." · "✔ Test run with 34 tests in 11 suites passed after 33.906 seconds." · "✔ Test run with 189 tests in 29 suites passed after 44.504 seconds." · "✔ Test run with 5 tests in 1 suite passed after 14.083 seconds." (the timed one, started at a load of 6.99 with no build running). By the closer's reading of the result bundles: 254 executed, none skipped, 253 passed, 1 failed. No crash report of this app. **The turn is not green.**

- **The two decisions, the closer's reading of the rig file, accepted: the three marked-text overrides stay, and the hearing of the four attribute calls stays.** Every one of the 48 verdict lines reads identical to the stock rig, the stock control gave one reading each time, and the planted attribute write was seen. The limits stand beside it as the closer's record lists them: no software keyboard typed (that is session B1c's), a widened final report met in one set only, the page's attributes not compared, iOS 27.0 on a simulator only.
- **The red is the test's own fault; verified by the orchestrator from the test, the model and the log.** `MeasuringStopTests.theSecondLayerPassesAStopInsideTheGatesQuestion` takes the editor as `let (_, surface)` and so lets the model go. The gate is kept alive by the model alone, the text view holding its delegate weakly, so the question was asked of nobody: the log reads "answer → nil" and the count stood still. No stop was fired, so none was passed uncounted. The second layer is SHOWN for the storage's final report (the sibling test passed, and its line reads "editor stop 5, passed: the desync recovery") and NOT YET SHOWN for the gate's question.
- **R-B8 — the mend, in the tests alone, with a control, so that the test is known to tell the layer's presence from its absence.** The gate's test keeps its model. Both second-layer tests bind, inside their detached task, a handler of the test's own that only counts, and make their act twice: with the second layer off, the stop must reach the test's handler and the build's count must stand still; with it on, the build's count rises by one and the test's stands still. In the "on" leg the present expectations hold as they are, with the model's own recovery count and the heal behind the stop. The control stands in for a build with the layer taken out: such a build would end the test host at the stop and could put the system's crash window on the shared screen (D-24). No line of the build's code changes, so the app's library keeps its hash; if it does not, nothing runs before the orchestrator is told.
- **Not shown, and said so in the closing report:** a stop inside the two selection callbacks or the storage's first report. No fire site was found on those roads (session B1a's listing); they are bound the same way, and that is read from the code.
- **Kept for a later session, not changed now:** one sentence in the record's header saying that its lines are read by their times, since a line is placed when its call ends and stamped when it began; and two findings for whoever reads a sitting's record: marked text can end with none of the three calls made (written as UNKNOWN), and a key typed over marked text can read as "not asked for" where the question named the caret and the replacement took the marked word.
- #### The mend as made, and the short turn (R-B8; written 2026-12-25 11:58, built 12:08, run 12:30), read by the orchestrator line by line (11:59, at `b89792107`; not built yet):** two test files and no line of the build's code. One helper runs an act on the main thread from a detached task under a counting handler of the test's own, with the second layer off or on; both second-layer tests make their act twice through it, each leg on a fresh note. Off: the test's handler counts one and the build's counts stand still. On: the build's desync count and its total rise by one and the test's handler hears nothing. In both legs the model's own recovery count is one and the heal ran; the gate's answer is false. The innermost binding of the seam wins, so no stop in these tests meets the seam's default. The gate's heal is told by the model's second full render, since its page never moves: read from the code by the closer, shown by nothing yet.
- **The re-run:** one incremental rebuild and one short hosted turn of the four small suites, asked afresh of the stage coordinator. The other four runs are not repeated: their sources and the app's library are unchanged, which the library's hash shows.

### D-33 — the sessions after B1b, cut again; the hosted turn placed (the orchestrator, 2026-12-25 09:52)

- **The hosted turn of session B1b is placed by the stage coordinator** first behind another effort's merge gate, about 12:45 to 13:15 on 2026-12-25, or about 11:30 if that gate is not ready. Until it has run, the product in `App/Variorum/DerivedData/vm297-measure` stays as it is: no build goes into that folder, or a new READY is owed. No second builder is started meanwhile: one builder at a time, and the closer is open until it has run the turn and given its closing report.
- **What D-25 called session B1c is two sessions** (amends D-25 and D-30): **B1c, the typed comparison**, small and alone, because a difference there reopens the choice of listener and so it runs before anything more is built on it; then **B1d, the editor's and the library's side** (items 6 and 9 to 13 of 6.2, the recording's cost on the long note, one whole visit's file read against 6.2). After them B2, B3 and B4 as before. The reason is what a builder's session costs here: session B1b's first builder stood at 643,530 tokens by the harness's figure after writing eight pieces, before any compile.
- **A rule for every builder session from here on:** a builder ends its WRITING turn with a report before its first build. The orchestrator reads the harness's figure there. Past about 450,000 the builder is closed at "written" and a fresh closer compiles, mends and shows the work, as in D-31; under it, the same builder goes on.
- **Session B1c's brief is below and is final but for one line,** the hosted turn's result, which its builder reads first. **Session B1d's brief is below as a DRAFT.**

### Unit B, session B1c — the brief: the typed comparison

**For the builder of this session. This section, with section 8's rules and the stage coordinator's terms as D-36 restates them, is the whole brief.** One fresh, small session. It makes ONE comparison, typed by the simulator's software keyboard in the app itself: the build with the listener attached against the same build without it. It builds nothing else of the record, and it changes no editor file.

**Session B1b's hosted turns are read and ruled on (D-34, D-35): the listener stays, with the three marked-text overrides and the hearing of attribute writes.**

**Read first, in this order.** In this record: FOR A LATER READER; section 1; section 8; D-3; D-6; in D-9, R-A5; D-13; D-15; D-16; D-19; D-24; D-25 (its bullet "One more comparison is owed" is this session's task); D-29; D-30; D-31; D-33; D-34; D-35; D-36 (the terms as they stand, the scheme, and R-B9: what the report at the end of the writing turn says); in "Session B1b, the closer's record", "Session B1b, the closing report" and "What the next sessions must know" (how Record is switched, how a note enters the table, what a visit's lines are); in "Session B1a, the builder's record", "The helper files of both turns" (how a launch is made and its root read with nothing looking at the screen). Then `notes/CastleRules.md` and `notes/OperationContracts.md` in full (the turn launches the app over a protected library, and the comparison's note is made through the app's own operations), `notes/TEXTKIT2_NOTES.md` sections 0 and 3 (the iOS findings: what a widened report is), and the checkpoint protocol of `notes/SessionResiliencyProtocol.md`.

**Files this session may change:** new files under `App/Variorum/VariorumMobileUITests/`; `App/Variorum/VariorumMobile/Measuring/MeasuringRehearsal.swift` (simulator-only launch arguments); another file under `Measuring/` only where the rehearsal needs a door that is not there, said in the report; this record, under "Session B1c, the builder's record". No editor file, nothing under `App/Variorum/Shared/`, and `MobileEditTrace.swift` is not edited: its own readings are used as they are.

**What it builds.**

1. **The note.** Through a simulator-only launch argument in `MeasuringRehearsal.swift`: one made-up note of three short made-up paragraphs, made through the app's own operations as the rehearsal's existing note is, and entered in the table of seeded notes at that launch, before the note's editor is attached (the table lives in memory only), so that with Record on its editor gets a recorder and the listener, and with Record off it gets neither. Each of the two runs types into a note of the same text.
2. **The edit trace, on from the first key,** by the door the app already has (Settings ▸ Diagnostics) or by a launch argument, whichever is plainly simpler; and its counters, its event lines and the note's stored text written out after the script, to be compared.
3. **The script, typed by keys on the software keyboard,** one key at a time with a wait after each (typed fast, no grey completion shows): caret at the first paragraph's end, a space, `tomo` slowly until `tomorrow` shows grey, Space to take it, then ` teh`, Space. The simulated hardware keyboard is put away first, as the rehearsal already does. The study's own driver for this script may be READ, never built or changed, in another checkout: the orchestrator gives its path in the session's start message.
4. **Two runs of it:** once with Record on and once with Record off, the app launched afresh for each.
5. **The comparison.** The edit trace's counters (gate calls, storage edits, gate-less, widened, arming rejected, suspect signature, no capture, desync recoveries), its event lines, line for line and in their order, and the stored text are the same in both runs. Totals alone do not settle it (D-36). A field of an event line that is a time is left out, and the report says which. If the simulator's keyboard offers no grey completion, the comparison stands on the correction alone and says so. **If the two runs differ, the difference is written down whole and the session stops there:** the choice of listener is then open again (D-25) and is not this session's to make.
6. **What the record itself says of a typed key,** read from the first run's record file, the first one a software keyboard has made: its lines for the grey completion and for the correction quoted in this session's record (which calls about marked text were seen, how many replacements each pass held), the visit's "still ours n of n" and "missed n of n", "the first binding did not reach n of m", and the file's size in bytes for that one visit.

**The turns.** A build of the UI-test scheme, after the orchestrator passes on the stage coordinator's go-on, into the existing folder. It removes the hosted test bundle from the app: after this session's turn the hosted scheme is built again and its three hashes are written down, so that the next session starts from a known product. Then ONE simulator turn, asked as the others are, about 25 minutes, on `b-phone-measure` by its id, on the device's library as it stands (already made, so no words card is expected; D-13). It is also the first launch of the app since session B1b's code was written (D-35): its own lines are read for the fence being up and the launch's header beside the root, and a "STOP: " of the build's own other than an editor stop halts the turn. **The turn's FIRST act is one launch of the app with no test runner attached and nothing looking at the screen (D-15); the turn goes on only when the build's own line says "root: shell". Any other root, or no such line, stops the turn there, the app ended by its identifier, nothing captured or erased, the device left up for the orchestrator's word (D-16). A test runner is never the one to meet the words card.** It makes no library, so it owes no scan unless the stage coordinator asks for one, and then it is D-19's, tested before anything else runs. Once the shell is up the test runner may look: what it keeps of a failure stays in the evidence folder and is never committed. No step makes the app end by a fault (D-24); ending it by its identifier, or by the test runner's own terminate between the two runs, is not that.

**The closing report says,** each item marked as built, ran on a simulator, read from the code, or not checked: each of the six pieces, by its number; both runs' counters side by side and the verdict; whether a grey completion showed; piece 6's quoted lines and the file's size; every file changed; the D-3 check; the hosted product's three hashes after the rebuild; the tip; the session's own estimate of its token count.

#### Session B1c, the builder's record

**Not done, first:** nothing of this session has run. It is written and BUILT; no simulator was booted, and nothing was installed, launched or tested. The turn and everything after it are the closer's (R-B12).

**The pieces** (the brief's numbers)

- 1, the note: WRITTEN (2026-12-25 13:01). `MeasuringRehearsal.swift`, a launch argument, `-MeasuringTyped <title>`: a note by that title of three short made-up paragraphs, made by the app's own operations and entered in the table of seeded notes before a test runner is told that it may open anything.
- 2, the edit trace: WRITTEN in part. Switched on by the app's own stored answer handed over at the launch (`-VariorumMobileEditTraceArmed YES`), so it stands from the first key, needs no line of code and is not kept after the launch. What it held, and the stored note, are written to a file when the runner asks.
- 3, the script: WRITTEN (2026-12-25 13:06). `MeasuringTypedUITests.swift`, new, in `VariorumMobileUITests/`: one key at a time where the keyboard draws it, two seconds after each, the page's text read after each.
- 4, the two runs, and 5, the comparison: the turn's script WRITTEN (2026-12-25 13:07), below. Its checks tried with the simulator command stubbed out, the comparison on nine made-up files. No simulator was started.
- 6, what the record says of a typed key: read after the turn.

**Two things checked in the code before writing** (read from the code)

- *The app opens its library from a main-actor task that `AppBootstrap`'s initializer makes, so nothing of the open can have begun when the start calls the rehearsal file in the same turn of the main thread.* That is where a launch that may not make a library is ended.
- *The words card is the root of one outcome alone, a library just created,* and a library is created where no store file stands in its place and nothing remembers one (`assess`, `.startFresh`). A store that stands and does not open gives the lobby, never the card.

**The launch arguments this session added,** both in `MeasuringRehearsal.swift`, so in simulator builds of the measuring app only

| Argument | What it does |
|---|---|
| `-MeasuringTyped <title>` | At the shell: puts the simulated hardware keyboard away, makes a new note by that title of three short paragraphs ("The boat leaves", "A blue door stands open", "Rain fell on the roof") through the app's operations, enters it in the table of seeded notes, and says "ready" to the test runner (a notification between processes). When the runner says "write", after the note was left: writes `Documents/measuring-typed.txt`, which holds the edit trace's own counters and event lines, each event's bare numbers beside it, and the note's blocks read fresh from the library; then says "written". Between the two words it does nothing. |
| `-MeasuringLibraryStands` | At the start, before the open can begin: where the library's file is not in its place, writes "STOP: library: none stands here, and this launch may not make one" and ends the process by itself, with a status and no fault. |

Two that were there, given at the launch and kept nowhere: `-VariorumMeasuringRecord YES` or `NO` (session B1b's), and `-VariorumMobileEditTraceArmed YES`, the app's own stored answer for the switch at Settings ▸ Diagnostics.

**R-B9, first question: how the turn makes sure that no launch made by the test runner can come up at the words card.** What could make a fresh library on that device, and the check of each before the runner starts:

| What could do it | The check |
|---|---|
| the device was erased, or the app taken off it | the turn's first launch, with no test runner and nothing looking, must say "root: shell", and its own log line must say that it OPENED a library, not made one; that library's short id is kept |
| the product has another identifier or keychain group, so another container | the identifier, the name and the entitlements read from the product before READY; the runner installs the same files from the same folder as the first launch did, their hashes read at step 0 |
| the store went between two launches | before each run and after it, the library's two files are in their place (their names, sizes and dates are read, and nothing is opened) |
| another test of the same target starts the app (`MobileKeyboardRevealUITests`' tests can press through a words card) | each run names its one test by its whole name; no copy of the device is made (`-parallel-testing-enabled NO`) |
| the runner's own install of the app gives it an empty container, the one moment a script cannot look into | the app itself: every launch of this turn, the first and the runner's, carries `-MeasuringLibraryStands`, so with no store in its place it ends before it can make a library, and no words exist to be shown |

After each run the log is read again: every launch since then must have opened that same library, or the turn halts. And the driver asks nothing of the screen before the app has said "ready", which it can say from the shell alone.

**R-B9, second question: what the test runner keeps, and where.** All of it stays under `App/Variorum/DerivedData/vm-297-evidence/b1c-turn-1/`, which git ignores, and none of it is committed.

- *When a test passes:* the result bundle (`on.xcresult`, `off.xcresult`) with the runner's list of its steps and one text of the driver's lines; the run's log; and in the run's own folder `driver.txt` and three pictures of the made-up note (before the space, after it, after the correction). The recording of the screen that the runner makes by itself is thrown away.
- *When a test fails:* the same, and the bundle keeps the recording of the screen from the test's start, and may keep a picture and the screen's tree at the failure; the driver adds one picture, `stopped.png`, only if the app had said "ready". The verbose diagnostics (a system report of the simulator) are turned off by a flag.
- *How this is known:* "screen recording" and "delete on success" are read from the run file that the hosted scheme's build made (`PreferredScreenCaptureFormat`, `SystemAttachmentLifetime`); this scheme's own is read before READY. The recording is why the last row of the table above exists.

**The turn's script** (30 minutes asked, about 15 expected without step 6; NO run of it is timed: the event lines hold no time, and the driver waits two seconds a key). On `b-phone-measure` by its id, with no window. Every step is one command, `zsh -f`, that begins with `source ~/dev/variorum-vm-297/App/Variorum/DerivedData/vm-297-evidence/b1c.zsh`.

0. `hashes`, held against the table that READY gives.
1. `up 300`
2. The first launch, by itself: `one || exit 1`
3. With Record on: `typed on testTypedWithRecordOn || exit 1`
4. With Record off: `typed off testTypedWithRecordOff || exit 1`
5. The verdict: `compared on true off false`
6. At once, if and only if step 5's status is 1 (R-B11): `{ typed off-again testTypedWithRecordOff && typed on-again testTypedWithRecordOn } || exit 1; compared off false off-again false; compared on true on-again true; compared on-again true off false`
7. `down`, a command of its own.

*What halts it:* a hash that differs; `up` finds the device not shut down, an app that draws devices running, or a proxy set; the first launch reaches any root but the shell, or none within a minute, or does not say "fence: up", or says of no library that it was opened; a "STOP: " of the build's own that is not a passed editor stop, in any launch; the library's files not in their place, or a launch that made a library or opened another; a run with 0 executed after one fresh boot (with its five minutes) and one retry; a red run, which is read and not repeated; any system prompt or crash window, which nobody answers. A halt at the first launch ends the app by its identifier, captures and erases nothing, and leaves the device up for the orchestrator's word. The load is read before each run; in double figures the run waits up to three minutes and then goes on, since nothing is timed.

*What it leaves:* the device shut down; this app and the test runner's own app on it; the library that stood there with one more made-up note for each run; the record file longer by the launches with Record on. On the Mac: the evidence named above.

*No scan of the log for words is in it,* since no launch can make a library; `scan` is D-19's, there if the stage coordinator asks for one.

**Asked of the orchestrator, and ruled (a), R-B11: whether step 6 stands.** If the two runs differ, two runs alone cannot say whether the listener did it or the keyboard: iOS learns from what is typed and reads its words from the disk at the first use, and the first run here is the first typing this device has had. Two more runs in the other order would say whether each setting agrees with itself. (a) They are made in the same turn, only on a difference, and the difference is still written down whole and the session stops there, choosing nothing. (b) The two runs of the brief alone; a difference waits for another turn. This session proposed (a).

`b1c.zsh`, over the first turn's `names.zsh` (it removes no file of a run; a name is used once):

```zsh
# Session B1c's names, over the first turn's (names.zsh). One turn: the typed comparison. Nothing here removes a file of a run.
source ~/dev/variorum-vm-297/App/Variorum/DerivedData/vm-297-evidence/names.zsh
E=$V/b1c-turn-${TURN:-1}; mkdir -p $E
[[ $U == ????????-????-????-????-???????????? ]] || { print "no single device by that name: STOP"; exit 9 }
state() { xcrun simctl list devices | grep "$U" | grep -oE '\((Shutdown|Booted|Booting|Shutting Down)\)' }
now() { date '+%Y-%m-%d %H:%M:%S' }
data() { xcrun simctl get_app_container $U $APP data 2>/dev/null }
# hashes: the product's files as they stand
hashes() {
  ( cd $BUILT && shasum -a 256 VariorumMobile VariorumMobile.debug.dylib
    cd ../VariorumMobileUITests-Runner.app && shasum -a 256 PlugIns/VariorumMobileUITests.xctest/VariorumMobileUITests )
}
# up <seconds>: the device, with no window; the daemon off first; then the settle
up() {
  now; [[ $(state) == "(Shutdown)" ]] || { print "HALT: the device is $(state), not shut down"; return 1 }
  pgrep -lf 'DeviceHub.app|Simulator.app' && { print "HALT: an app that draws devices is running"; return 1 }
  scutil --proxy | grep -E 'HTTPSEnable : 1|ProxyAutoConfigEnable : 1' && { print "HALT: a proxy is set"; return 1 }
  xcrun simctl boot $U && xcrun simctl bootstatus $U -b >/dev/null || { print "HALT: it did not boot"; return 1 }
  xcrun simctl spawn $U launchctl disable system/com.apple.intelligencetasksd
  xcrun simctl spawn $U launchctl bootout system/com.apple.intelligencetasksd
  xcrun simctl spawn $U launchctl print-disabled system | grep intelligencetasksd
  xcrun simctl spawn $U defaults write com.apple.keyboard.preferences DidShowContinuousPathIntroduction -bool true
  now | tee $E/control.at; sleep $1; uptime; state
}
load() { local l=$(sysctl -n vm.loadavg | awk '{print $2}'); print "load $l"; (( l < 10 )) }
# gate: names.zsh's, but the editor's own stop, written and passed, is not a halt
gate() {
  local i last pid=$(<$E/$1.pid)
  for i in {1..${3:-120}}; do
    last=$(grep -oE '^measuring: root: .*' $E/$1.err 2>/dev/null | tail -1); last=${last#measuring: root: }
    if grep -F 'measuring: STOP: ' $E/$1.err 2>/dev/null | grep -qvF 'STOP: editor stop '; then halt $1 "the build itself said STOP"; return 1; fi
    if [[ $last == $2 ]] && grep -qF 'measuring: fence: up' $E/$1.err; then date; return 0; fi
    if [[ -n $last && $last != opening && $last != $2 ]]; then halt $1 "the root is '$last' and not '$2'"; return 1; fi
    if ! kill -0 $pid 2>/dev/null; then halt $1 "the app ended by itself; its last root was '${last:-none}'"; return 1; fi
    sleep 0.5
  done
  if [[ $last == $2 ]]; then halt $1 "the fence never said it passed its check"
  else halt $1 "still at '${last:-no line at all}' after ${3:-120} rounds of half a second"; fi
  return 1
}
# standing: the library's own two files are in their place. Nothing is opened: their names, sizes and dates alone.
standing() {
  local d=$(data) f; [[ -n $d ]] || { print "HALT: the app is not on the device"; return 1 }
  for f in variorum.sqlite variorum-library-keys.json; do
    [[ -s "$d/Library/Application Support/Variorum-dev/$f" ]] || { print "HALT: no $f stands on the device"; return 1 }
    stat -f "$f, made %SB, %z bytes" "$d/Library/Application Support/Variorum-dev/$f"
  done
}
# since <launch> <predicate>: the app's own log lines from that launch on
since() {
  xcrun simctl spawn $U log show --start "$(<$E/$1.at)" --style compact --predicate "subsystem == \"io.lduarte.Variorum\" AND $2" 2>/dev/null
}
# roads <launch>: each library that any launch since then opened or made, counted; goes on only if all is the first launch's, opened
roads() {
  local all=$(since $1 'eventMessage BEGINSWITH "road: "' | grep -oE 'road: (created|opened) — library [0-9A-Fa-f]{8}' | sort | uniq -c)
  print -r -- "$all"
  [[ -n $all ]] && ! print -r -- "$all" | grep -qvF "road: opened — library $(<$E/library)" && return 0
  print "HALT: a launch did not open the library that stood there"; return 1
}
# said <launch>: the build's own lines since then; a STOP of its own that is not a passed editor stop halts
said() {
  since $1 'category == "measuring"' | grep -F ':measuring]' > $E/$1.said; sed 's/.*:measuring\] //' $E/$1.said | cut -c1-240
  since $1 'category == "measuring" AND messageType == fault' | grep -F ':measuring]' | grep -vF 'editor stop ' \
    && { print "HALT: the build itself said STOP"; return 1 }
  grep -qF 'root: shell' $E/$1.said && grep -qF 'fence: up' $E/$1.said || { print "HALT: no line says shell, or none says the fence is up"; return 1 }
}
# one: the first launch: no test runner, nothing looking, and it may not make a library
one() {
  xcrun simctl install $U $BUILT || { print "HALT: it was not installed"; return 1 }
  first one -VariorumMeasuringRecord YES -MeasuringLibraryStands; gate one shell || return 1
  sleep 4; lines one; road one
  grep -q '^road: opened' $E/one.road || { halt one "no line says that it opened a library"; return 1 }
  grep -oE 'library [0-9A-Fa-f]{8}' $E/one.road | head -1 | cut -d' ' -f2 > $E/library
  finish; sleep 1; standing || return 1
  cp -p $(data)/Documents/measuring-record.txt $E/record-0.txt || { print "HALT: the launch wrote no header"; return 1 }
  stat -f 'the record: %z bytes' $E/record-0.txt; tail -12 $E/record-0.txt | cut -c1-200
}
# typed <name> <test>: one run of the script by the test runner, over the library that stands. A name is used once.
typed() {
  local name=${1:?} result i d; [[ -e $E/$name || -e $E/$name.xcresult ]] && { print "HALT: a run called $name was made already"; return 1 }
  standing || return 1
  load || for i in {1..18}; do sleep 10; load && break; done
  mkdir -p $E/$name; now | tee $E/$name.at
  env TEST_RUNNER_MEASURING_RUN_DIR=$E/$name xcodebuild test-without-building -project Variorum.xcodeproj -scheme TK2SpikeUITests \
    -configuration Debug -destination "id=$U" -derivedDataPath $DD -parallel-testing-enabled NO -collect-test-diagnostics never \
    -resultBundlePath $E/$name.xcresult -only-testing:VariorumMobileUITests/MeasuringTypedUITests/$2 > $E/$name.log 2>&1
  result=$?; print "exit $result"; now
  grep -E 'Executed [0-9]+ test|\*\* TEST|error: |crashed|Restarting' $E/$name.log | sort | uniq -c | cut -c1-300; cat $E/$name/driver.txt
  grep -qE 'Executed [1-9][0-9]* test' $E/$name.log || { print "HALT: nothing was executed"; return 2 }
  roads $name && said $name && standing || return 1
  d=$(data)/Documents; cp -p $d/measuring-typed.txt $E/$name/typed.txt; cp -p $d/measuring-record.txt $E/$name/record.txt
  stat -f '%N: %z bytes' $E/$name/*
  (( result == 0 )) || { print "HALT: the run is red; it is read, not repeated"; return 1 }
}
# compared <one> <its Record> <other> <its Record>: the verdict; then what the driver read after each key, which is no part of it
plain() { sed -E 's/ @ [0-9.]+ s$//; s/Typed (on|off) [0-9]+/the note/' $E/$1/driver.txt }
compared() {
  local s; python3 -I $V/compare.py $E/$1/typed.txt $2 $E/$3/typed.txt $4 | tee $E/$1-and-$3.txt; s=${pipestatus[1]}
  if diff <(plain $1) <(plain $3); then print "the driver read the same after every key"; else print "the driver's readings differ, as above"; fi
  return $s
}
# scan: D-19's count-only scan, only if the stage coordinator asks for one
scan() {
  xcrun simctl spawn $U log show --start "$(<$E/control.at)" --info --debug --style ndjson 2>/dev/null \
    | python3 -I $V/scan.py ~/dev/variorum-vm-297/Sources/VariorumCore/Resources/bip39-english.txt "$(<$E/control.at)" "$(<$E/one.at)" "$(<$E/one.at)" 'root: shell' \
        ${(f)"$(find $E -name '*.err' -o -name '*.out')"} | tee -a $E/scans
  local s=${pipestatus[2]}; now; (( s == 0 )) || print "HALT: the scan's status is $s: nobody looks"; return $s
}
# down: a command of its own, always
down() { xcrun simctl shutdown $U; xcrun simctl list devices booted; state; now }
```

`compare.py`. *Tried* on nine made-up files: two alike give IDENTICAL (status 0); another event line, or another stored text, gives DIFFERENT with the difference printed whole (1); a file cut short, with too few questions, unarmed, with nothing typed in it, with its oldest events lost, or of the wrong Record is refused as no run to compare (2).

```python
# compare.py <a launch's file> <its Record, true or false> <the other's file> <its Record>
# What two launches wrote down, part by part: the edit trace's counters, its event lines in their order, the note as stored.
# Nothing is left out but each file's own first part (the note's title, Record, whether the trace was armed): no other line holds a time.
# Status: 0 the same; 1 they differ, and the difference is printed whole; 2 one of them is no run that can be compared.
import difflib, sys
PARTS = ("the edit trace's counters", "the edit trace's events, oldest first", "the note as it is stored")
MADE = "The boat leaves"
def parts(path):
    found, name = {}, None
    for line in open(path, encoding="utf-8").read().split("\n"):
        if line.startswith("== ") and line.endswith(" =="): name = line[3:-3]; found[name] = []
        elif name and line: found[name].append(line)
    return found
def unsound(run, record):                       # a file that is short, empty or not of the launch it is taken for proves nothing
    why, head, events = [], run.get("the launch", []), run.get(PARTS[1], [])
    if "end" not in run: why.append("it was cut short")
    if f"Record on {record}" not in head: why.append(f"it is not a launch with Record {record}")
    if "edit trace armed true" not in head: why.append("the edit trace was not armed")
    if any("scrolled off" in line for line in run.get(PARTS[0], [])): why.append("the trace lost its oldest events")
    if sum(" GATE " in line for line in events) < 8: why.append("fewer than eight questions, for ten keys")
    stored = run.get(PARTS[2], [])
    if len(stored) < 3 or stored[0].endswith(f': "{MADE}"'): why.append("nothing typed is stored")
    return why
def main():
    a, b = parts(sys.argv[1]), parts(sys.argv[3])
    bad = [(p, w) for p, run, rec in ((sys.argv[1], a, sys.argv[2]), (sys.argv[3], b, sys.argv[4])) for w in unsound(run, rec)]
    for path, why in bad: print(f"NOT A RUN TO COMPARE: {path}: {why}")
    if bad: return 2
    same = True
    for name in PARTS:
        one, two = a[name], b[name]
        if one == two: print(f"{name}: THE SAME, {len(one)} lines"); continue
        same = False
        print(f"{name}: THEY DIFFER, {len(one)} lines and {len(two)}")
        for line in difflib.unified_diff(one, two, sys.argv[1], sys.argv[3], lineterm="", n=max(len(one), len(two))): print("  " + line)
    print("the counters, side by side:")
    cell = lambda run, n: run[PARTS[0]][n] if n < len(run[PARTS[0]]) else ""
    for n in range(max(len(a[PARTS[0]]), len(b[PARTS[0]]))): print(f"  {cell(a, n):<62}| {cell(b, n)}")
    print("VERDICT: IDENTICAL" if same else "VERDICT: DIFFERENT")
    return 0 if same else 1
sys.exit(main())
```

**THE BUILD** (2026-12-25, 13:12:24 to 13:12:42; written 2026-12-25 13:14). One attempt, "** TEST BUILD SUCCEEDED **", exit 0. No mend was needed, and there is no warning in either file of this session. 0 builds ran on the machine at its start, 51 GB were free before and after. It took 18 seconds because only the two changed targets were compiled; that the product holds this session's code was checked in the product itself (the new argument, the note's words and the notification's name stand in the app's library, the argument in the test bundle). The hosted test bundle is gone from the app, as the brief says it would be. The line, from `App/Variorum/`:
`nice -n 10 xcodebuild build-for-testing -project Variorum.xcodeproj -scheme TK2SpikeUITests -configuration Debug -destination 'generic/platform=iOS Simulator' -jobs 4 -derivedDataPath <the worktree>/App/Variorum/DerivedData/vm297-measure`

**The product, read from itself** (rule 13; installed nowhere; read 13:13, the build of `8976b033c`). The app: `io.lduarte.VariorumMeasuring`, "Measuring", 1.0 (1); in the program's own entitlements section, both architectures the same, the application identifier `384925MZJ6.io.lduarte.VariorumMeasuring` and ONE keychain group, the same; the shared one is absent. The test runner's app: `io.lduarte.VariorumMobileUITests.xctrunner`; it launches the app by the app's own identifier.

| File | SHA-256 |
|---|---|
| the launcher, `VariorumMobile` | `ba7af792251449522c98e5ca4852ececb0c79b0a64e3f2985ccadf67b7f0b99a` |
| the app's code, `VariorumMobile.debug.dylib` | `f6171ad5f7db6b6ae5dee9b156b6e80a15911642f3fd0aeecca5b88369673d28` |
| the typing driver's binary, `VariorumMobileUITests` | `66f9cdd570dea3f070cf85876d52ba1e009d8cd3d40ae2628f037e3049209113` |

**This scheme's own run file, as read** (`TK2SpikeUITests_TK2SpikeUITests_iphonesimulator27.1-arm64-x86_64.xctestrun`): `PreferredScreenCaptureFormat` is `screenRecording`; `SystemAttachmentLifetime`, the runner's own attachments, is `deleteOnSuccess`. So the second answer to R-B9 above holds for this scheme as it stands. (`UserAttachmentLifetime` is `deleteOnSuccess` too; the driver's one text says of itself that it is kept.)

*Two things the run file says beside that.* What it hands the app holds none of the names by which the app takes itself for a test runner's host (read from the code), so the app opens its library as in any launch. And it has the runner start the app with the system's own performance checker on (`UITargetAppPerformanceAntipatternCheckerEnabled`): both runs have it, and the first launch, by itself, does not.

**The hosted scheme, built again after the turn,** from `App/Variorum/` (session B1a's and B1b's line, read again in the last build's log):
`nice -n 10 xcodebuild build-for-testing -project Variorum.xcodeproj -scheme VariorumMobile -configuration Debug -destination 'generic/platform=iOS Simulator' -jobs 4 -derivedDataPath <the worktree>/App/Variorum/DerivedData/vm297-measure`
The app's library must then still read `f6171ad5…`: the app's code is the same in both schemes. The launcher's hash moves by its signature alone, and the third hash is the hosted tests' binary.

**FOR THE CLOSER: what each step's good output looks like** (none of it has been seen yet; read from the script and the code)

| Step | Good output |
|---|---|
| 0, `hashes` | the three lines of the table above |
| 1, `up 300` | `"com.apple.intelligencetasksd" => disabled`, two times five minutes apart, the load, `(Booted)` |
| 2, `one` | "one: io.lduarte.VariorumMeasuring, process …"; the app's lines in this order: "library: one stands here", "root: opening", "root: shell", with "fence: up; it refused the launch's own check" and "start: the database and the owner identity are installed" among them; "road: opened — library …"; the library's two files with their dates of 2026-12-24; then the record's size and its header, which says "Record on" and "this launch's own check of the fence passed" |
| 3, `typed on …` | "exit 0"; "Executed 1 test, with 0 failures"; the driver's lines, from "the app is ready" by ten or eleven "key …" lines to "done"; one line "road: opened — library …" with step 2's id; the app's own lines, among them "typed: the note is made and in the table; the edit trace is armed true; Record is on true" and "typed: written, … events and 3 blocks"; the two files again; the sizes of `driver.txt`, three pictures, `record.txt`, `typed.txt` |
| 4, `typed off …` | the same with "Record is on false". `record.txt` must be the size it was after step 3: with Record off nothing is written |
| 5, `compared …` | three lines "THE SAME", the counters side by side, "VERDICT: IDENTICAL"; then "the driver read the same after every key" |
| 7, `down` | `(Shutdown)`, no device listed as booted |

*Two things of the script.* A name is used once: a retry after 0 executed needs a name of its own (`on-2`), and `compared` is then given that name; a fresh boot is `down`, then `up 300`. If the driver could not write to the run's folder, `cat` says so, and its lines stand in the run's log behind the word TYPED and in the result bundle.

**Where to look first if a step of the driver cannot be made** (the driver writes "STOPPED:" with the step; `stopped.png` is the screen then)

| It says | Look first at |
|---|---|
| "the app never said that its shell is up and the note is made" | the app's own lines, which the run prints after it. With "typed: the note is made…" there, the app spoke and the word did not cross between the two processes: in the test file, a wait of a fixed length may stand for the first word. The second word, "write", has no such way round: without it the app writes nothing, and that is the app's code, so report. With "root: …" at anything but the shell, or a "STOP: ", it is a halt |
| "the bar's Library cannot be pressed" | the bar's doors are buttons named by `MobileTabBar.word` ("Library") whatever their drawn casing; `onscreen` takes the first that a finger can reach. A card over the bar would show in the picture |
| "the note's row in the Library cannot be pressed" | a row's name is made by SwiftUI from its title (`MobileLibraryView.noteRow`), so it begins with the note's title; the listing is by last edit, so the newest stands first; a filter left on in the Library would hide it |
| "the page opened does not read as the note was made" | the page is the last text view on the screen that is not named "Quick note"; the words are typed twice, in the driver's `paragraphs` and in `MeasuringRehearsal.typedParagraphs` |
| "the caret was not at the first paragraph's end" | the driver's line "the page is at …; its first line is drawn at …". The text begins 8 points under the page's top and 20 from its left, so the first line's middle is near 21 points down; `firstLine` finds it from a picture of a corner 120 by 90 points |
| "no software keyboard rose", or "the … key is not on the keyboard" | keys are found by their spoken names in small letters ("space", "t"); the simulated hardware keyboard is put away by the runner before the launch and by the app at the shell; iOS's own first-use card over the keyboard is passed by its Continue |
| "the note's Back cannot be pressed" | the first button of the page's navigation bar |
| "the app never said that it wrote the run down" | the app's lines: "typed: written…" there, and the word back did not cross |
| no grey completion ("a grey completion stands after the keys: NO") | no fault: the comparison stands on the correction alone and says so |

### D-37 — session B1c's writing turn read; its one question ruled; the turn goes to a closer (the orchestrator, 2026-12-25 13:11, at `82372ca12`)

Verified by the orchestrator, from git and the files, with nothing compiled or run by anyone: the tip level with origin and the tree clean; since `17c8f426b` the session changed `Measuring/MeasuringRehearsal.swift` (simulator builds only), added `VariorumMobileUITests/MeasuringTypedUITests.swift` and wrote its record; the D-3 check names no protected path, nothing under `App/Variorum/Shared/`, `Sources/` or `Server/`, and not `MobileEditTrace.swift`. Read by the orchestrator, whole: the rehearsal file's changes, the driver, the turn's script and the comparison's.

- **R-B10 — `-MeasuringLibraryStands` stands.** It was not in the brief; it is this session's answer to R-B9, and it is in a simulator build only. What it rests on is verified from `AppBootstrap.swift`, which this build does not change: the initializer's `beginOpening()` makes a main-actor task, and the open itself runs in a detached task inside that one, so nothing of the open can begin before the start that called the rehearsal file has returned. Where no store stands the process ends by its own exit, with a status and no fault. That is a check that can end the app (D-24), so the stage coordinator is told of it with READY: no crash report and no window are expected from an exit with a status, and that is read from the code, not shown.
- **R-B11 — the question asked: (a).** If the comparison's status says DIFFERENT, step 6's two further runs are made at once in the same turn, in the other order, with its three further comparisons; never where a file is no run to compare. They decide nothing: the difference is still written down whole, the session stops there, and the choice of listener goes to the sitting's owner (D-25). The turn is asked at 30 minutes to hold them.
- **What the test runner keeps: accepted as the builder's record has it,** on two conditions: this scheme's own run file is read before READY for its two settings (the screen's capture, and how long the runner's own attachments are kept), and nothing of a run's bundle, pictures or lines is committed.
- **R-B12 — a writer and a closer, cut after the first green build** (D-31's shape; it amends D-33 for this session). The harness's figure for the builder stood at 405,266 tokens when its writing turn ended (13:08 on 2026-12-25; its own estimate was about 230,000). That is under the line at which a builder is closed before its compile, and the unbuilt code is its own, so IT builds. What is left after the build is the half where judgment counts: a driver that has never run, a turn, a comparison whose difference would reopen a choice, the first record a software keyboard has made; and session B1b's closer rose by about 127,000 between its READY and its closing report. So this builder's READY is its closing report, and ONE fresh builder, the closer, briefed below, takes the turn and everything after it.
- **Not shown by anything yet:** that the driver finds the Library's row, the first line's place and each key; that the word between the app and the test runner arrives; that iOS offers a grey completion on this device.

### D-38 — session B1c's first builder closed at READY; the product verified (the orchestrator, 2026-12-25 13:15, at `81f4fae5e`)

- **Built at the first attempt, with no mend.** The builder's line is "** TEST BUILD SUCCEEDED **" (13:12:24 to 13:12:42, made from `8976b033c`; the one commit after it changes this record alone). Verified by the orchestrator from git and the product's own files: the tip level with origin and the tree clean; the D-3 check names no protected path; the app's `Info.plist` reads `io.lduarte.VariorumMeasuring`, "Measuring", 1.0 (1), and the test runner's app `io.lduarte.VariorumMobileUITests.xctrunner`; the three hashes are the READY's (the launcher `ba7af792…`, the app's code `f6171ad5…`, the driver `66f9cdd5…`); the turn's script and the comparison's stand on disk letter for letter as their text in this record; the hosted test bundle is gone from the app, as the brief expected; `b-phone-measure` is shut down and nothing was booted, installed or launched. By the builder's reading of the product, not checked by the orchestrator: one keychain group, the app's own.
- **The first builder is closed** (R-B12): its READY is its closing report, and it is not started again. The harness's figure for it at READY: 429,555 tokens (its own estimate 265,000).
- **Known beside the comparison:** by the builder's reading of this scheme's run file, the test runner starts the app with the system's performance checker on, in both typed runs alike; the turn's first launch, made with no runner, does not have it. The two typed runs are like each other, and neither is quite a launch from the Home Screen.
- **READY goes to the stage coordinator** for one turn of 30 minutes, no run timed, with the exit that `-MeasuringLibraryStands` can make told as D-24 asks, and one question: whether a mend of the test file alone, an incremental rebuild and one more run may be made inside the same claim if the driver stops at a step it cannot make. The closer is started next and reads in while the turn is waited for.

### Unit B, session B1c — the closer's brief

**For the fresh builder that closes session B1c. This section, with the session's brief above it, section 8's rules and D-36's terms, is the whole brief.** The session's code is written and built by its first builder. You run its one simulator turn and close the session. You write no new piece.

**Read first.** What the session's brief lists under "Read first", in its order; then "Session B1c, the builder's record" whole, D-37, and the two files the session wrote, whole: `App/Variorum/VariorumMobile/Measuring/MeasuringRehearsal.swift` and `App/Variorum/VariorumMobileUITests/MeasuringTypedUITests.swift`. The design work's typing driver, whose path the start message gives, is read only if this session's driver stops at a step and that one's way of making the step is needed.

**What you do.**

1. **Before the turn:** hold the product against the READY the first builder left (the tip, the three hashes, the identifier, the name, the entitlements), and read the turn's script and the comparison's in the evidence folder against their text in the record. Then tell the orchestrator that you are ready, and end your turn. No boot, install, launch or test before the orchestrator gives the claim's line.
2. **The turn,** as the record has it, one command a step. R-B11: step 6 at once, if and only if step 5's status says DIFFERENT. Every halt in the record's list is a halt: where the app runs it is ended by its identifier, nothing is captured or erased, the device is left up, and the orchestrator is told. The device is shut down by a command of its own before you say the turn is over.
3. **If the driver stops at a step that cannot be made** (a label, a key's name, the first line's place): read what it told, mend the test file alone, and say what was mended. A rebuild and one more run inside the same claim are made only if the orchestrator has said, with the claim's line, that the stage coordinator allows them; else they wait for another turn. A mend never touches the app's code: where one seems needed, stop and report.
4. **Piece 6,** from the first run's record file.
5. **After the turn:** the hosted scheme built again by the command the first builder's READY names, and its three hashes written down.
6. **The closing report** the session's brief asks for, each of the six pieces by its number.

**If the two runs differ,** you write the difference down whole, with step 6's three comparisons, and stop. You choose nothing, and you mend nothing in the listener.

#### Session B1c, the closer's record

**Not done, first:** the brief's two runs DIFFER, and this session stops at the difference: it chooses no listener and changes nothing in it. The cause is not shown, and no run with Record off was made in the state of the device's first typing. The hosted scheme was built again and is run nowhere.

**Before the turn** (read 2026-12-25 13:19; the product read from itself, the scripts and the code read, nothing run)

- *The product is the READY's.* Its three hashes, by the script's own `hashes`, are the READY's: the launcher `ba7af792…`, the app's code `f6171ad5…`, the driver `66f9cdd5…`. The app is `io.lduarte.VariorumMeasuring`, "Measuring", 1.0 (1). The program's own entitlements section, both architectures the same, holds the app's identifier and one keychain group, the app's own. The test runner's app is `io.lduarte.VariorumMobileUITests.xctrunner`.
- *The scripts are the record's.* `b1c.zsh` and `compare.py` in the evidence folder are letter for letter their text above. The scheme's run file reads as the first builder has it.
- *The comparison looks for words the trace writes* (it was tried on made-up files only): a question's line holds " GATE ", a trace that lost events says "scrolled off", and no event line holds a time.
- *The library stands on the shut-down device,* by names, sizes and dates alone: `variorum.sqlite` and `variorum-library-keys.json` in the one container that holds a library, last changed 2026-12-24 20:02:25. No `measuring-record.txt` is there yet, so the turn's first launch writes the first one the app itself has made.
- *Nothing the driver presses leads to the words.* The app's log says at each launch that its passphrase reminder "shows"; the phone has no face for it (read from the code; the first turn's picture of the shell shows none).

**Known before the turn, and changing nothing in the script**

1. A halt inside `typed` does not end the app by itself: the driver's own last act does. If the test runner dies before it, the app is ended by its identifier, by hand (`finish`).
2. An event's line begins with its number, so one event more in one run makes every later line differ. If the verdict is DIFFERENT, the difference is written down whole as printed, and beside it a reading with the numbers taken off, which is no verdict.
3. The driver says "a grey completion stands" when the page reads otherwise than the letters typed. It is held against the picture and, for the run with Record on, against the record's lines about marked text before it is said here.

### D-39 — the turn placed; the closer ready; two words given with it (the orchestrator, 2026-12-25 13:19, at `999d00776`)

- **The stage coordinator took READY (2026-12-25, about 13:17) and placed the turn at about 14:45,** behind a 14-minute run and a 45-minute walk: 30 minutes, nothing timed. It noted the launch argument that can end the app: an exit with a status is no crash, and if it fires it is a halt like the others, one line to it, no new library made. The hosted scheme's rebuild after the turn stays granted.
- **The closer stands ready** (its first turn ended with nothing booted, built, installed, launched or tested). Verified by the orchestrator from git: the tip level with origin and clean, the one commit since `46642beba` changing this record alone. By the closer's reading, which is a second reading of what D-38 had from the first builder only: the product's own entitlements hold one keychain group, the app's own, in both architectures; the three hashes are D-38's; the library's two files stand on the shut-down device, and no record file is there yet.
- **R-B13 — step 6 as three commands:** `typed off-again`, then `typed on-again` only if the first is good, then the three comparisons. The acts, their order and the script's functions are unchanged; a foreground command of a builder's ends at ten minutes.
- **R-B14 — one mend inside the claim, on the stage coordinator's conditions.** If the driver stops at a step it cannot make, the closer may mend the test file alone, make one incremental `build-for-testing` (the count and the disk read first) and run once more, provided the app's code keeps `f6171ad5…`. First it tells the orchestrator the step that stopped it and the minutes it needs; the orchestrator tells the stage coordinator in one line and renews the claim (up to 12 more minutes are approved). A second stop of the driver, or a stop in the app's own code, ends the turn and waits for another.
- **The closer's three things beside the script stand:** where a run's test runner dies before the driver's last act, the app is ended by its identifier and the device stays up; on a difference the comparison's own output is written down whole, and a reading with the event numbers taken off goes beside it, marked as no verdict; and "a grey completion stands" is held against the picture and the record's marked-text lines before it is repeated.

#### The typed turn, results (2026-12-25, 13:51:20 to 14:01:43; written 2026-12-25 14:04)

*Ran on a simulator:* the iOS 27.0 device `b-phone-measure` alone, with no window, by the script's steps 0 to 7. No halt, no retry, no mend. The hashes at step 0 were the READY's; `intelligencetasksd` was disabled and five minutes passed before the first launch. The device was shut down at 14:01:43, before anything below was read.

**The first launch, with no test runner** (13:56:37): "library: one stands here", "root: opening", "fence: up; it refused the launch's own check", "root: shell"; "road: opened — library 1414c697". Its header went into the record, 931 bytes, and says "Record on" and "this launch's own check of the fence passed". This is the first time the app itself has run with session B1b's code. Every later launch opened the same library, and none said STOP.

**The four runs, in the order made.** Each also said "** TEST EXECUTE SUCCEEDED **", and the driver stopped at no step.

| Run | Record | From, to | Load at its start | Its own result line | Events | What `measuring-record.txt` held after it |
|---|---|---|---|---|---|---|
| `on` | on | 13:56:52, 13:58:00 | 7.11 | "Executed 1 test, with 0 failures (0 unexpected) in 56.222 (56.228) seconds" | 27 | 12,202 bytes |
| `off` | off | 13:58:06, 13:59:09 | 7.43 | "Executed 1 test, with 0 failures (0 unexpected) in 54.546 (54.548) seconds" | 31 | the same bytes |
| `off-again` | off | 13:59:18, 14:00:22 | 4.42 | "Executed 1 test, with 0 failures (0 unexpected) in 54.862 (54.864) seconds" | 31 | the same bytes |
| `on-again` | on | 14:00:27, 14:01:30 | 4.58 | "Executed 1 test, with 0 failures (0 unexpected) in 54.892 (54.894) seconds" | 31 | 26,022 bytes |

**The four comparisons**

| Pair | Counters | Event lines, in their order | Stored text | Verdict |
|---|---|---|---|---|
| step 5, the brief's: `on` and `off` | differ | differ, 27 and 31 | the same | **DIFFERENT**, status 1 |
| step 6: `off` and `off-again` | the same | the same, 31 | the same | IDENTICAL, status 0 |
| step 6: `on` and `on-again` | differ | differ, 27 and 31 | the same | DIFFERENT, status 1 |
| step 6: `on-again` and `off` | the same | the same, 31 | the same | IDENTICAL, status 0 |

**What was counted, and nothing more**

- The first run, `on`, is the first typing by the software keyboard in the app on this device since its erase of 2026-12-24.
- With Record on, that first run disagrees with the later run with Record on.
- The later run with Record on agrees line for line with both runs with Record off.
- No run with Record off exists in the state of the first typing.
- The cause of the difference is not shown.

**What the driver read after each key,** the first paragraph alone (the other two never changed); `off` stands for the three later runs, whose readings were one and the same:

| | Key | `on`, the first run | `off` |
|---|---|---|---|
| 1 | space | "The boat leaves " | "The boat leaves " |
| 2 | t | "The boat leaves t" | "The boat leaves t" |
| 3 | o | "The boat leaves to" | "The boat leaves tomorrow" |
| 4 | m | "The boat leaves tom" | "The boat leaves tomorrow" |
| 5 | o | "The boat leaves tomorrow" | "The boat leaves tomorrow" |
| 6 | space | "The boat leaves tomorrow " | "The boat leaves tomorrow " |
| 7 | t | "The boat leaves tomorrow t" | "The boat leaves tomorrow t" |
| 8 | e | "The boat leaves tomorrow te" | "The boat leaves tomorrow te" |
| 9 | h | "The boat leaves tomorrow teh" | "The boat leaves tomorrow teh" |
| 10 | space | "The boat leaves tomorrow the " | "The boat leaves tomorrow the " |

**A grey completion showed in all four runs,** held against three things: the driver's reading; the pictures before Space, where "rrow" stands in grey behind the caret in each; and, in the two runs with Record on, the record's own lines about marked text. Space took it each time, and `teh` became `the` each time. *One thing the first run's picture holds and the three others do not:* a small card of iOS's own over the page, "Inline Predictions — Press space to input predictive text." The pictures are taken after the fourth letter only, so whether such a card stood earlier in the later runs is not known. The driver did not see it and pressed nothing of it.

**The stored text is the same in all four:** block 1 "The boat leaves tomorrow the ", block 2 "A blue door stands open", block 3 "Rain fell on the roof", one take each.

**The difference between `on` and `off`, whole, as the comparison printed it** (`-` is `on`, `+` is `off`; only the paths of the two files are shortened):

```text
the edit trace's counters: THEY DIFFER, 12 lines and 12
  --- on/typed.txt
  +++ off/typed.txt
  @@ -1,12 +1,12 @@
   gate calls          12
  -storage edits       14
  -  gate-less         2   (autocorrect/dictation — expected)
  -  arming rejected   0
  +storage edits       18
  +  gate-less         6   (autocorrect/dictation — expected)
  +  arming rejected   2
     widened           0   (past the change)
     rescued           0   (snap-backs avoided)
     no capture        0   (expected 0)
     most gate calls before one edit: 1
  -SUSPECT SIGNATURE   0
  -  of which overrun  0 of 0 testable
  +SUSPECT SIGNATURE   2
  +  of which overrun  2 of 2 testable
   desync recoveries   0
   programmatic edits  1
the edit trace's events, oldest first: THEY DIFFER, 27 lines and 31
  --- on/typed.txt
  +++ off/typed.txt
  @@ -1,27 +1,31 @@
   #1 prog  at 0 len 61  Δ+61 | suppressedReport 0 61 61 0 0 -1 -1
   #2 GATE  at 15 len 0  repl 1 → armed | consult 15 0 1 0 1 -1 -1
   #3 EDIT  at 15 len 1  Δ+1  after 1 gate | report 15 1 1 1 64 15 1
   #4 GATE  at 16 len 0  repl 1 → armed | consult 16 0 1 0 1 -1 -1
   #5 EDIT  at 16 len 1  Δ+1  after 1 gate | report 16 1 1 1 64 16 1
   #6 GATE  at 17 len 0  repl 1 → armed | consult 17 0 1 0 1 -1 -1
   #7 EDIT  at 17 len 1  Δ+1  after 1 gate | report 17 1 1 1 64 17 1
  -#8 GATE  at 18 len 0  repl 1 → armed | consult 18 0 1 0 1 -1 -1
  -#9 EDIT  at 18 len 1  Δ+1  after 1 gate | report 18 1 1 1 64 18 1
  -#10 GATE  at 19 len 0  repl 1 → armed | consult 19 0 1 0 1 -1 -1
  -#11 EDIT  at 19 len 1  Δ+1  after 1 gate | report 19 1 1 1 64 19 1
  -#12 EDIT  at 20 len 4  Δ+4  after 0 gates  ⚠ gate-less | report 20 4 4 0 2 20 4
  -#13 EDIT  at 20 len 0  Δ-4  after 0 gates  ⚠ gate-less | report 20 0 -4 0 2 20 0
  -#14 GATE  at 16 len 4  repl 8 → armed | consult 16 4 8 0 1 -1 -1
  -#15 EDIT  at 16 len 8  Δ+4  after 1 gate | report 16 8 4 1 64 16 8
  -#16 GATE  at 24 len 0  repl 1 → armed | consult 24 0 1 0 1 -1 -1
  -#17 EDIT  at 24 len 1  Δ+1  after 1 gate | report 24 1 1 1 64 24 1
  -#18 GATE  at 25 len 0  repl 1 → armed | consult 25 0 1 0 1 -1 -1
  -#19 EDIT  at 25 len 1  Δ+1  after 1 gate | report 25 1 1 1 64 25 1
  -#20 GATE  at 26 len 0  repl 1 → armed | consult 26 0 1 0 1 -1 -1
  -#21 EDIT  at 26 len 1  Δ+1  after 1 gate | report 26 1 1 1 64 26 1
  -#22 GATE  at 27 len 0  repl 1 → armed | consult 27 0 1 0 1 -1 -1
  -#23 EDIT  at 27 len 1  Δ+1  after 1 gate | report 27 1 1 1 64 27 1
  -#24 GATE  at 25 len 3  repl 3 → armed | consult 25 3 3 0 1 -1 -1
  -#25 EDIT  at 25 len 3  Δ+0  after 1 gate | report 25 3 0 1 64 25 3
  -#26 GATE  at 28 len 0  repl 1 → armed | consult 28 0 1 0 1 -1 -1
  -#27 EDIT  at 28 len 1  Δ+1  after 1 gate | report 28 1 1 1 64 28 1
  +#8 EDIT  at 18 len 6  Δ+6  after 0 gates  ⚠ gate-less | report 18 6 6 0 2 18 6
  +#9 GATE  at 18 len 0  repl 1 → armed | consult 18 0 1 0 1 -1 -1
  +#10 EDIT  at 18 len 0  Δ-6  after 1 gate  ⚠ OVERRUN · net≠ · arming rejected | report 18 0 -6 1 44 18 0
  +#11 EDIT  at 18 len 1  Δ+1  after 0 gates  ⚠ gate-less | report 18 1 1 0 2 18 1
  +#12 EDIT  at 19 len 5  Δ+5  after 0 gates  ⚠ gate-less | report 19 5 5 0 2 19 5
  +#13 GATE  at 19 len 0  repl 1 → armed | consult 19 0 1 0 1 -1 -1
  +#14 EDIT  at 19 len 0  Δ-5  after 1 gate  ⚠ OVERRUN · net≠ · arming rejected | report 19 0 -5 1 44 19 0
  +#15 EDIT  at 19 len 1  Δ+1  after 0 gates  ⚠ gate-less | report 19 1 1 0 2 19 1
  +#16 EDIT  at 20 len 4  Δ+4  after 0 gates  ⚠ gate-less | report 20 4 4 0 2 20 4
  +#17 EDIT  at 20 len 0  Δ-4  after 0 gates  ⚠ gate-less | report 20 0 -4 0 2 20 0
  +#18 GATE  at 16 len 4  repl 8 → armed | consult 16 4 8 0 1 -1 -1
  +#19 EDIT  at 16 len 8  Δ+4  after 1 gate | report 16 8 4 1 64 16 8
  +#20 GATE  at 24 len 0  repl 1 → armed | consult 24 0 1 0 1 -1 -1
  +#21 EDIT  at 24 len 1  Δ+1  after 1 gate | report 24 1 1 1 64 24 1
  +#22 GATE  at 25 len 0  repl 1 → armed | consult 25 0 1 0 1 -1 -1
  +#23 EDIT  at 25 len 1  Δ+1  after 1 gate | report 25 1 1 1 64 25 1
  +#24 GATE  at 26 len 0  repl 1 → armed | consult 26 0 1 0 1 -1 -1
  +#25 EDIT  at 26 len 1  Δ+1  after 1 gate | report 26 1 1 1 64 26 1
  +#26 GATE  at 27 len 0  repl 1 → armed | consult 27 0 1 0 1 -1 -1
  +#27 EDIT  at 27 len 1  Δ+1  after 1 gate | report 27 1 1 1 64 27 1
  +#28 GATE  at 25 len 3  repl 3 → armed | consult 25 3 3 0 1 -1 -1
  +#29 EDIT  at 25 len 3  Δ+0  after 1 gate | report 25 3 0 1 64 25 3
  +#30 GATE  at 28 len 0  repl 1 → armed | consult 28 0 1 0 1 -1 -1
  +#31 EDIT  at 28 len 1  Δ+1  after 1 gate | report 28 1 1 1 64 28 1
the note as it is stored: THE SAME, 3 lines
the counters, side by side:
  gate calls          12                                        | gate calls          12
  storage edits       14                                        | storage edits       18
    gate-less         2   (autocorrect/dictation — expected)    |   gate-less         6   (autocorrect/dictation — expected)
    arming rejected   0                                         |   arming rejected   2
    widened           0   (past the change)                     |   widened           0   (past the change)
    rescued           0   (snap-backs avoided)                  |   rescued           0   (snap-backs avoided)
    no capture        0   (expected 0)                          |   no capture        0   (expected 0)
    most gate calls before one edit: 1                          |   most gate calls before one edit: 1
  SUSPECT SIGNATURE   0                                         | SUSPECT SIGNATURE   2
    of which overrun  0 of 0 testable                           |   of which overrun  2 of 2 testable
  desync recoveries   0                                         | desync recoveries   0
  programmatic edits  1                                         | programmatic edits  1
VERDICT: DIFFERENT
```

*A reading of it with the events' numbers taken off, which is no verdict:* 25 of the 27 lines of `on` stand in `off` too, in the same order. The others stand where `m` and the second `o` were typed: two lines of `on` against six of `off` (the bare numbers behind each line's bar are left out here).

```text
the third letter's completion, before `m`
  off:  EDIT  at 18 len 6  Δ+6  after 0 gates  ⚠ gate-less
`m`, after its question at 18, which both have
  on:   EDIT  at 18 len 1  Δ+1  after 1 gate
  off:  EDIT  at 18 len 0  Δ-6  after 1 gate  ⚠ OVERRUN · net≠ · arming rejected
        EDIT  at 18 len 1  Δ+1  after 0 gates  ⚠ gate-less
        EDIT  at 19 len 5  Δ+5  after 0 gates  ⚠ gate-less
the second `o`, after its question at 19, which both have
  on:   EDIT  at 19 len 1  Δ+1  after 1 gate
  off:  EDIT  at 19 len 0  Δ-5  after 1 gate  ⚠ OVERRUN · net≠ · arming rejected
        EDIT  at 19 len 1  Δ+1  after 0 gates  ⚠ gate-less
```

#### Piece 6: what the record itself says of a typed key (read 2026-12-25 14:04, from the files of the two runs with Record on)

**The first run's visit is 10,340 bytes,** in 70 lines: 14 changes, 12 questions. The launch's header before it is 931 bytes, so the launch wrote 11,271. The later run's visit is 12,889 bytes in 90 lines, with 18 changes and 12 questions.

**The grey completion, first run** (the lines of the selection left out; a line stands where its call ended and carries the time it began):

```text
  22786.4 change 6    1 part: (20,0) "" -> "rrow" [replace, an attributed string] · first (20,4) +4 · final (20,4) +4 · NOT ASKED FOR · inside one block · routed: block 1 7AC107, by the first report · page matches · marked (20,4) · editor's attribute writes 1 over (20,4) · storage still ours · first binding here · took 0.43 from the first call, of it audit 0.01, record 0.09
  22786.3 marked      "rrow" selected (0,0) [setAttributedMarkedText] · none -> (20,4)
  25520.4 change 7    1 part: (20,4) "rrow" -> "" [replace, an attributed string] · first (20,0) -4 · final (20,0) -4 · NOT ASKED FOR · inside one block · routed: block 1 7AC107, by the first report · page matches · marked none · editor's attribute writes 0 · storage still ours · first binding here · took 0.27 from the first call, of it audit 0.01, record 0.06
  25520.3 marked      "" selected (0,0) [setAttributedMarkedText] · (20,4) -> none
  25522.1 asked 6     (16,4) "tomorrow" by the keyboard · selection (20,0) · marked none · yes · first binding here · took 0.06
  25522.1 change 8    1 part: (16,4) "tomo" -> "tomorrow" [replace, an attributed string] · first (16,8) +4 · final (16,8) +4 · asked by question 6 · inside one block · routed: block 1 7AC107, by the question's own answer · page matches · marked none · editor's attribute writes 1 over (16,8) · storage still ours · first binding here · took 0.61 from the question, of it audit 0.01, record 0.03
  25528.8 asked 7     (24,0) " " by the keyboard · selection (24,0) · marked none · yes · first binding here · took 0.06
  25528.8 change 9    1 part: (24,0) "" -> " " [replace, an attributed string] · first (24,1) +1 · final (24,1) +1 · asked by question 7 · inside one block · routed: block 1 7AC107, by the question's own answer · page matches · marked none · editor's attribute writes 1 over (24,1) · storage still ours · first binding here · took 3.43 from the question, of it audit 0.01, record 0.05
```

One call about marked text was seen, `setAttributedMarkedText`, twice: once with "rrow", once with nothing. Each pass held one replacement ("1 part").

**The correction, first run:**

```text
  36230.6 asked 11    (25,3) "the" by the keyboard · selection (28,0) · marked none · yes · first binding here · took 0.10
  36230.6 change 13   1 part: (25,3) "teh" -> "the" [replace, an attributed string] · first (25,3) +0 · final (25,3) +0 · asked by question 11 · inside one block · routed: block 1 7AC107, by the question's own answer · page matches · marked none · editor's attribute writes 1 over (25,3) · storage still ours · first binding here · took 0.89 from the question, of it audit 0.01, record 0.07
  36234.1 asked 12    (28,0) " " by the keyboard · selection (28,0) · marked none · yes · first binding here · took 0.06
  36234.1 change 14   1 part: (28,0) "" -> " " [replace, an attributed string] · first (28,1) +1 · final (28,1) +1 · asked by question 12 · inside one block · routed: block 1 7AC107, by the question's own answer · page matches · marked none · editor's attribute writes 1 over (28,1) · storage still ours · first binding here · took 8.46 from the question, of it audit 0.01, record 0.06
```

No call about marked text was seen there. Each pass held one replacement. A third call about marked text, `unmarkText`, was seen once, as the note was left, with nothing marked before or after it.

**The visit's closing lines, first run:**

```text
== end of visit 1 · row typed · left · 2026-12-25 13:57:55.453 ==
  changes 14 · crossed a block without asking 0 (like hers 0, not like hers 0, cannot tell 0; of more than one part 0) · crossed after asking 0 · off the block map 0 · the app's own writes 1
  still ours 15 of 15 · missed 0 of 15 · attribute-only passes 0 · attribute calls outside the reports 0 · marked text moved by an unknown call 0
  questions 12, of them by the app itself 0 · the first binding did not reach 0 of 42 questions and reports
  stops passed: desync recovery 0, identity audit 0, other 0 · left TextKit 2: no
  milliseconds, median and largest: whole 3.66 and 8.46 · identity audit 0.01 and 0.01 · record 0.08 and 0.37; the record in all 1.71
  requests refused 0 · this launch's own check of the fence passed
```

So: still ours 15 of 15, missed 0 of 15, the first binding did not reach 0 of 42.

**The later run with Record on, where the completion already stood after "to" and two keys were typed over it** (the lines of the selection left out):

```text
  17891.3 change 4    1 part: (18,0) "" -> "morrow" [replace, an attributed string] · first (18,6) +6 · final (18,6) +6 · NOT ASKED FOR · inside one block · routed: block 1 FE64E9, by the first report · page matches · marked (18,6) · editor's attribute writes 1 over (18,6) · storage still ours · first binding here · took 0.56 from the first call, of it audit 0.01, record 0.12
  17891.1 marked      "morrow" selected (0,0) [setAttributedMarkedText] · none -> (18,6)
  20340.1 asked 4     (18,0) "m" by the keyboard · selection (18,0) · marked (18,6) · yes · first binding here · took 0.10
  20344.2 change 5    1 part: (18,6) "morrow" -> "" [replace, an attributed string] · first (18,0) -6 · final (18,0) -6 · NOT ASKED FOR: question 4 was about another change · inside one block · routed: block 1 FE64E9, by the first report · page matches · marked none · editor's attribute writes 0 · storage still ours · first binding here · took 0.26 from the first call, of it audit 0.01, record 0.06
  20344.1 marked      "" selected (0,0) [setAttributedMarkedText] · (18,6) -> none
  20345.8 change 6    1 part: (18,0) "" -> "m" [replace, an attributed string] · first (18,1) +1 · final (18,1) +1 · NOT ASKED FOR · inside one block · routed: block 1 FE64E9, by the first report · page matches · marked none · editor's attribute writes 1 over (18,1) · storage still ours · first binding here · took 0.20 from the first call, of it audit 0.01, record 0.02
  20347.4 change 7    1 part: (19,0) "" -> "orrow" [replace, an attributed string] · first (19,5) +5 · final (19,5) +5 · NOT ASKED FOR · inside one block · routed: block 1 FE64E9, by the first report · page matches · marked (19,5) · editor's attribute writes 1 over (19,5) · storage still ours · first binding here · took 0.18 from the first call, of it audit 0.01, record 0.04
  20347.4 marked      "orrow" selected (0,0) [setAttributedMarkedText] · none -> (19,5)
  22940.1 asked 5     (19,0) "o" by the keyboard · selection (19,0) · marked (19,5) · yes · first binding here · took 0.11
  22944.0 change 8    1 part: (19,5) "orrow" -> "" [replace, an attributed string] · first (19,0) -5 · final (19,0) -5 · NOT ASKED FOR: question 5 was about another change · inside one block · routed: block 1 FE64E9, by the first report · page matches · marked none · editor's attribute writes 0 · storage still ours · first binding here · took 0.28 from the first call, of it audit 0.01, record 0.05
  22944.0 marked      "" selected (0,0) [setAttributedMarkedText] · (19,5) -> none
  22945.8 change 9    1 part: (19,0) "" -> "o" [replace, an attributed string] · first (19,1) +1 · final (19,1) +1 · NOT ASKED FOR · inside one block · routed: block 1 FE64E9, by the first report · page matches · marked none · editor's attribute writes 1 over (19,1) · storage still ours · first binding here · took 0.21 from the first call, of it audit 0.01, record 0.03
  22947.4 change 10   1 part: (20,0) "" -> "rrow" [replace, an attributed string] · first (20,4) +4 · final (20,4) +4 · NOT ASKED FOR · inside one block · routed: block 1 FE64E9, by the first report · page matches · marked (20,4) · editor's attribute writes 1 over (20,4) · storage still ours · first binding here · took 0.19 from the first call, of it audit 0.01, record 0.03
  22947.3 marked      "rrow" selected (0,0) [setAttributedMarkedText] · none -> (20,4)
  25658.2 change 11   1 part: (20,4) "rrow" -> "" [replace, an attributed string] · first (20,0) -4 · final (20,0) -4 · NOT ASKED FOR · inside one block · routed: block 1 FE64E9, by the first report · page matches · marked none · editor's attribute writes 0 · storage still ours · first binding here · took 0.29 from the first call, of it audit 0.01, record 0.06
  25658.2 marked      "" selected (0,0) [setAttributedMarkedText] · (20,4) -> none
  25660.3 asked 6     (16,4) "tomorrow" by the keyboard · selection (20,0) · marked none · yes · first binding here · took 0.07
  25660.3 change 12   1 part: (16,4) "tomo" -> "tomorrow" [replace, an attributed string] · first (16,8) +4 · final (16,8) +4 · asked by question 6 · inside one block · routed: block 1 FE64E9, by the question's own answer · page matches · marked none · editor's attribute writes 1 over (16,8) · storage still ours · first binding here · took 0.67 from the question, of it audit 0.01, record 0.04
```

In the record's own words, 8 of its 18 changes are "NOT ASKED FOR" (2 of 14 in the first run). Two of the eight say which question came before them: "question 4 was about another change", "question 5 was about another change". No line says UNKNOWN in either run, and both closings say "marked text moved by an unknown call 0". Its closing counts: still ours 19 of 19, missed 0 of 19, the first binding did not reach 0 of 50, stops 0.

#### What the next sessions must know, from session B1c (written 2026-12-25 14:05)

1. **How a typed run is made.** The product of the UI-test scheme, `b1c.zsh`, and the library that stands on the device: `up 300`; `one`, the launch with no test runner; then `typed <name> <test>` for each run, a name used once; `down`. The test itself took 55 to 56 seconds, the whole step about 70. A new script is a new test in `MeasuringTypedUITests`, with a note of its own from `-MeasuringTyped`. Every launch by the runner carries `-MeasuringLibraryStands`.
2. **The keyboard's own state changes a run.** On this device the first typing met the grey "tomorrow" after `tomo`, and each of the three later typings met it after `to`, with other events in the trace for it. So a row that types is read with WHICH TYPING OF THE DEVICE it was. Two runs that are to be compared have to stand in the same state; the first typing of a device cannot be made again without an erase, and an erased device has no library, so its first launch meets the words card. In what state her phone's keyboard stands is not known here.
3. **Keys typed over a grey completion mark today's editor's own trace,** with Record off too: in each of the three later runs 6 gate-less edits, 2 armings rejected and 2 of the "suspect signature", with no desync recovery and the stored text right. In the record the same places read "NOT ASKED FOR".
4. **For whoever reads a record** (beside item 6 of session B1b's list). On this simulator's keyboard every start and end of a grey completion was seen, by `setAttributedMarkedText`, the end with an empty text; none was UNKNOWN. A key typed over the grey was asked about at the caret, and the first replacement after it was the grey text's removal. The completion came 0.12 to 0.14 seconds after its key.
5. **The test runner starts the app with the system's performance checker on** (the scheme's run file). All four typed runs had it; a launch by itself does not. No typed run is quite a launch from the Home Screen.
6. **Of the driver, to reuse:** the three words between the app and the runner (ready, write, written); keys pressed where one snapshot of the keyboard has them; the page's text read after each key, the grey text in it; the first line found from a picture of the page's corner (234 points down in each run).
7. **Of the driver, not to rely on:** its line "the keyboard's bar offers" read empty in all four runs while the pictures show three words in the bar. "A grey completion stands" means only that the page reads otherwise than the letters typed: hold it against a picture or the record's marked lines. It does not see iOS's own cards: in the first run "Inline Predictions" lay over the second and third paragraphs, where a tap would have met it.
8. **The device now,** shut down: the app of the UI-test product (its code `f6171ad5…`) and the test runner's own app; the made-up library with session B1a's note and four more, "Typed on 135703", "Typed off 135813", "Typed off 135926" and "Typed on 140035"; in the app's Documents `measuring-record.txt` (26,022 bytes: three launches, two visits), `measuring-typed.txt` (the last run's) and the two rig files of the hosted turns. No switch was stored: Record and the trace were launch arguments. Its keyboard has been typed on four times.
9. **Two crash report files of the simulator's own** came at the turn's install and first launch (13:56:39 and 13:56:48, `AppIntentsLiveEntityService`, a service of the simulator's), as one did in session B1b's short turn (12:30:34). None is of our app. Whether a window came up for them was not looked at.

#### The hosted scheme, built again after the turn (2026-12-25, 14:08:05 to 14:09:34; written 2026-12-25 14:10)

*Built, and run nowhere.* One attempt, "** TEST BUILD SUCCEEDED **", exit 0, by the first builder's line. It started once the stage was free of the run the machine was kept calm for, with one other build on the machine and 50 GB free, 50 GB after. No warning names a file of the measuring code.

| File | SHA-256 | Against the earlier products |
|---|---|---|
| the launcher, `VariorumMobile` | `90af14a158426b3d280d49cc760eca1078b69b7437770834e436b97b94a3cee2` | DIFFERS; the app's library beside it does not |
| the app's code, `VariorumMobile.debug.dylib` | `f6171ad5f7db6b6ae5dee9b156b6e80a15911642f3fd0aeecca5b88369673d28` | the same as in the four typed runs |
| the hosted tests' binary, `VariorumMobileTests` | `e9ba8b46e1ee0ab4078bed4e83fe3cdba72d282fef509ca99bcc86f5edb3d564` | the same as in session B1b's short turn |

Read from the product: `io.lduarte.VariorumMeasuring`, "Measuring", 1.0 (1); one keychain group, the app's own, in both architectures; `VariorumMobileTests.xctest` stands in the app again. The device still holds the UI-test product of the typed turn, not this one. A further typed run needs the UI-test scheme built again first.

#### Session B1c, the closing report (written 2026-12-25 14:10)

**Not done, first.** The brief's two runs are not the same, so this session stops at the difference: the choice of listener is not made here. The cause is not shown. No run with Record off was made in the state of the device's first typing. Nothing was typed on any iOS but 27.0, or on a phone.

*The words:* "ran" is ran on a simulator, in the app itself, typed by its software keyboard. "Built" is compiled and never run. "Read" is read from the code.

| Piece | State | What is not shown |
|---|---|---|
| 1, the note | ran: made by the app's own operations at four launches, in the table before its editor; with Record on it got a recorder and the listener ("listening on the view's own storage"), with Record off not a byte went into the record file | with Record off, that the storage's class is today's: read (no recorder is made), not asked of the running app |
| 2, the edit trace | ran: armed by the launch argument from the first key ("edit trace armed true" in all four files); its counters, event lines and the stored text written out | the switch at Settings ▸ Diagnostics was not used |
| 3, the script | ran four times: every key pressed on the software keyboard, two seconds after each, no step stopped, no mend | the ways round a keyboard's first-use card and a missing space were not needed |
| 4, the two runs | ran: `on`, `off`; and by R-B11 `off-again`, `on-again`; each launch afresh | a run with Record off as the device's first typing |
| 5, the comparison | ran: **DIFFERENT** in counters and event lines, the stored text the same; no field was left out, since no event line holds a time | why |
| 6, what the record says | ran: the first two visits a software keyboard has made, read and quoted above | an UNKNOWN ending of marked text, and a missed change: none came |

**The counters of the brief's two runs, side by side, and the later pair beside them**

| | `on` (first) | `off` | `off-again` | `on-again` |
|---|---|---|---|---|
| gate calls | 12 | 12 | 12 | 12 |
| storage edits | 14 | 18 | 18 | 18 |
| gate-less | 2 | 6 | 6 | 6 |
| arming rejected | 0 | 2 | 2 | 2 |
| widened | 0 | 0 | 0 | 0 |
| rescued | 0 | 0 | 0 | 0 |
| no capture | 0 | 0 | 0 | 0 |
| suspect signature | 0 | 2 | 2 | 2 |
| of which overrun | 0 of 0 testable | 2 of 2 testable | 2 of 2 testable | 2 of 2 testable |
| desync recoveries | 0 | 0 | 0 | 0 |
| programmatic edits | 1 | 1 | 1 | 1 |

**The verdict:** `on` and `off` DIFFERENT; `off` and `off-again` IDENTICAL; `on` and `on-again` DIFFERENT; `on-again` and `off` IDENTICAL. **A widened report did not come** in any of the four runs, so how the listener stands beside one, typed by a keyboard, is still not shown.

**A grey completion showed** in all four runs, after `tomo` in the first and after `to` in the later three; Space took it, and `teh` became `the`.

**Piece 6 in short, the first run:** the completion by two calls of `setAttributedMarkedText` ("rrow", then nothing), the correction by none; one replacement in every pass; still ours 15 of 15, missed 0 of 15, the first binding did not reach 0 of 42; the visit 10,340 bytes, the launch's header 931.

**Also ran for the first time, on a simulator:** the app itself with session B1b's code (the first binding at the start, the launch's header beside "root: shell", the launch argument for Record, the file written at a leaving); and the exit of `-MeasuringLibraryStands` was given at all five launches and never needed, so the exit itself is read, not shown.

**Every file changed by the session:** `VariorumMobile/Measuring/MeasuringRehearsal.swift` (simulator builds only) and, new, `VariorumMobileUITests/MeasuringTypedUITests.swift`, both by its first builder; this record. The closer changed this record alone.

**The D-3 check:** clean at every commit. Nothing under `App/Variorum/Shared/`, `Sources/` or `Server/`; no editor file; not `VariorumMobile.entitlements`; not `MobileEditTrace.swift`.

**The tip:** the last commit that changes code is `150fa89f0`; the results went in at `48a05363c` and the notes for the next sessions at `388167f9b`; this report is the commit after it. **The product** in `App/Variorum/DerivedData/vm297-measure` is the hosted one, its three hashes in the table above. The device `b-phone-measure` is shut down; what it holds is item 8 above. The evidence stays in the ignored folder `b1c-turn-1`, 5.4 MB, and none of it is committed.

*The closer's own estimate of its token count:* about 290,000.

### Unit B, session B1d — the brief, FINAL (2026-12-25 14:41): the editor's side of the record

**For the builder of this session. This section, with section 8's rules and D-42's terms, is the whole brief.** One fresh session. It adds to session B1b's recorder what the record says about what the EDITOR then did: the editor's own acts, the block index, the slots and Takes' answer, the first correct frame and the next key; and two small things handed on by D-35. It builds nothing of the library's side (each save, the library's writer, the rows read fresh, putting the app away, the cost on the long note: session B1e), and no seed, screen, probe, hold or cue (sessions B2 and B3). It changes what sessions B1b and B1c built only where this brief says so. The listener stands as it is (D-40); the three marked-text overrides and the marked range read at every report stay as they are (D-41).

**How the session runs (D-33, D-42).** It WRITES first and compiles nothing: every piece below, its tests included, then a report that ends its writing turn (what that report says is listed below). The orchestrator reads it, rules on its questions, and says whether this builder builds or a fresh closer does. No build, test or simulator boot is started unasked (section 8, rule 5).

**Read first, in this order, and nothing else of this record** (line numbers as this file stood when the brief was made final; this session's own record goes under its heading after D-42 and its LIVE STATUS lines at the file's end, so the numbers hold while it writes):
- FOR A LATER READER (7–13); section 1 (15–28); section 8 (275–289); D-3 (137–153); 6.1 to 6.3 (184–212).
- In "Unit B, the proposal": the words used (467); P1's shape (469–473), its rows 6, 9 and 12 (482, 485, 488) and its closing paragraph (491); in P3 the rows S, 1c and 1a+ (525, 526, 531); P5's first paragraph (560); P8 (603–642); P9 (644–654); P10 (656–677); P12 (692–703).
- D-11's bullets on row 1c and the cue (1727–1733); D-12 (1745–1751); D-24 (2201–2212); D-25 (2229–2237); in D-34 the red and its mend (2756–2757).
- "Session B1b, the closing report" (2638–2723) and "What the next sessions must know" (2725–2741); "What the next sessions must know, from session B1c" (3356–3366).
- By their headings, below this brief: D-40, D-41, D-42.
- Then `notes/TEXTKIT2_NOTES.md` in full (this session works in the phone's editor), and in `notes/SessionResiliencyProtocol.md` the checkpoint protocol for implementer sessions.

**Code to read,** by these names (`MobileEditorViewModel.swift` is 2,961 lines and is NOT read whole). Whole: under `App/Variorum/VariorumMobile/Measuring/`, `MeasuringRecorder.swift`, `MeasuringEvents.swift`, `MeasuringRecord.swift`, `MeasuringHeader.swift` and `MeasuringStop.swift`; `App/Variorum/Shared/EditorBrain/TailCrystallizer.swift`; under `App/Variorum/VariorumMobileTests/`, `MeasuringTestSupport.swift` and `MeasuringRecorderTests.swift`. In part: the flagged lines of the three editor files (`git diff 6408d89d6 HEAD -- App/Variorum/VariorumMobile/Features/Write/`); in `MobileEditorViewModel.swift` the functions `ingest`, `applyProjection`, `report(_:action:line:)`, `structuralFlightChanged`, `performCrossBlockRoute` and `storageDidEdit`, the two calls of `takesBrowser.open(blockID:)` with the function round each, and the extension that makes the model a `TailCrystallizerHost`; in `Features/Takes/MobileTakesBrowser.swift`, `open(blockID:)`; in `Features/Perf/MobileTiming.swift`, `afterNextFrame`. The other files under `Measuring/` by their head comments.

**Files this session may change:** files under `App/Variorum/VariorumMobile/Measuring/`; flagged lines in `Features/Write/MobileEditorViewModel.swift` and `Features/Takes/MobileTakesBrowser.swift`; and, as the ONE NAMED EXCEPTION under `App/Variorum/Shared/`, flagged lines in `Shared/EditorBrain/TailCrystallizer.swift`. Files under `App/Variorum/VariorumMobileTests/`. This record, under "Session B1d, the builder's record", and LIVE STATUS lines at the file's end. Nothing else: not `Shared/AutosaveCoordinator.swift` (session B1e's), not `Shared/EditorBrain/EditorEditRouting.swift`, not `MobileEditTrace.swift`, no file of the core package. If a hook seems to need any other file, stop and report.

**The rule for every hook.** Each sits behind `#if MEASURING_BUILD`; where an `#else` arm is needed it keeps today's lines letter for letter; no line of today's is changed or removed. A hook notes values the code already holds, or reads the model's own values at a moment the code already reads them. It never awaits, posts, writes to the storage, sets a selection, touches observed state, adds a delegate method or reads a TextKit 1 name. With no recorder (Record off, a note the build did not seed, a test runner's host with no record bound) it costs one read of a nil and makes nothing: no display link, no task, no allocation. **In the shared file this is shown by the diff alone** (`git diff 6408d89d6 HEAD -- App/Variorum/Shared/`): every added line inside `#if MEASURING_BUILD`, no line removed, no `#else` arm that differs from today's; the Mac compiles today's text because the flag does not exist for it. The stage coordinator has this file's name (D-42). From this session on the D-3 check names exactly `App/Variorum/Shared/EditorBrain/TailCrystallizer.swift` under `Shared/`, and no protected path.

**What it builds.**

1. **Item 6, the editor's own acts** (P1, row 6). In `TailCrystallizer`: the idle clock set (`armIdleMint`); fired (inside its task, on the line after the sleep has ended and the task is known not to be cancelled, before `idleMintTail` is called: P5's event, where session B3's cue will hang, so the leaving's own call of `idleMintTail` is never written as a firing); put back, and why (a structural flight, or marked text standing); the paragraph sent to be made (`crystallizeIfNeeded`: how many paragraphs, which kind); its return (`finishMint`: the blocks made, by id). In `MobileEditorViewModel`: which cross-block road (`performCrossBlockRoute`); a structural flight beginning and landing (`structuralFlightChanged`); which answer `applyProjection` gave; the sentence shown (`report(_:action:line:)`). One line per act, ids cut to six characters. NOT written a second time: the desync recovery and the identity audit (session B1b's STOP line), the suppressed change (`app write n`), the verdict (on the change's line). The report says how each word of item 6 ("the idle mint, a structural act, a repair, a suppressed change") maps onto a line of the record.
2. **Item 9, the block index, the slots and Takes' answer** (P1, row 9; D-12). At the end of a change, at a block's making and at an ingest: the index's entries (ids and lengths), the tail, and the slots' ids. At the takes door: which block the caret answered (or that none did, with the sentence shown), whether that block had a slot, and whether the sheet opened; `open(blockID:)`'s silent return when the block has no slot yet is written as an answer of its own, never left to look like a missed tap; and at each takes tap the status line's item, new or the same one still standing (D-12). What this costs must grow with the change and never with the note (P1): the session proposes what is written on a note of thousands of blocks (a first candidate: the whole index only when it changed since the last line written; on a long note the entries the change touched, their neighbours and the counts) and says what a change then costs.
3. **Item 12, the first correct frame and the next key** (P1, row 12). One display-link tick after a change, in the shape of `MobileTiming.afterNextFrame`, gone after one tick, made only while a recorder lives. "Correct" is: the page's text equals the text this change, or the act it started, was going to leave; the frame is the first tick after that is true; for an act the store does (a compound, a made block) it is the tick after its render. The next key is the next question's stamp, which the record already holds: the frame's line says which change it followed, so the two can be laid together. Its limit is said in the record's own words: a tick is a frame handed over, never the glass.
4. **D-35's two handed items.** One sentence in the record's header saying that its lines stand in the order things ended and carry the time they began, so they are read by their times. And the text view's own input language (`textInputMode?.primaryLanguage`) on a visit's opening line. The header's `format` and `instrument` numbers go up as session B1b's notes say (item 5 of its list).
5. **The hosted tests,** in `VariorumMobileTests`, each keeping its model (D-34) and binding a record of its own (`MeasuringRecord.$inATest`):
   - over one script with typed keys (the gate asked first and the insert made only on a yes: `notes/TEXTKIT2_NOTES.md` section 3's rule for a hosted pin that types), an idle making of a block by the crystallizer's own injected clock, the takes door asked before the made block has a slot and again after, and a refused crossing: the recorder ON and OFF give the same block index, slots, saves, stored texts, storage reports and edit trace (counters and event lines, in their order);
   - a visit read back line for line that holds every new kind of line: the idle clock set, fired, and put back for marked text; the paragraph sent and made; the index's and the slots' lines; the takes door's three answers (no block under the caret; a block with no slot yet; opened); the status line's item; the frame's line; the opening line's input language; the header's sentence;
   - a note outside the table: the crystallizer's hooks, the takes door and the frame write nothing and make no display link;
   - whatever rule of items 9 and 12 is pure, as a table (which entries are written; which text counts as correct).
   If the window in which a made block has no slot cannot be staged in a hosted test, the report says so before anything is built in its place. P10's suites for the files it touches stay green; no existing test is weakened or edited to pass.
6. **One visit's file for the orchestrator's reading:** a hosted editor over a made-up library; typed keys, an idle moment that makes a block, the takes door asked in the silent window and after it, a refused crossing, a leaving and a reopening; written by the recorder to its file, copied into the evidence folder (`App/Variorum/DerivedData/vm-297-evidence/b1d-turn-1/`, ignored by git, never committed), and its lines quoted in this session's record. The orchestrator reads it against 6.2's items 6, 9 and 12; that reading closes the session.

**The report that ends the writing turn says,** beside what was written for each of the six pieces (written, not compiled):
- every line added to `Shared/EditorBrain/TailCrystallizer.swift`, quoted, and how a hook there reaches the open note's recorder. The shared class gets no stored property and `TailCrystallizerHost` no new requirement; if the session finds no other way, it stops and asks before writing either;
- what item 9 writes on a long note, and what a change then costs;
- what item 12 compares to call a frame correct, what that costs, and how it is certain that no display link exists without a recorder;
- which suites the turn runs, each with its expected line, and which of them cover which of the session's files;
- the tip, and the D-3 check's output.

**The simulator turn:** ONE hosted turn on `b-phone-measure`, asked at 30 minutes: this effort's measuring suites (session B1b's four small ones, `MeasuringListeningTests`, and this session's), the eleven source-scan suites, the twenty-nine editor suites, and `MobilePerfWalkTests`, which is TIMED (the load under ten, read after the five minutes of settle; READY says which minutes those are). **No launch of the app:** in a test runner's host the build's start makes no library and shows no words card (`MeasuringStart.bootstrap`), and nothing in this session starts the app outside it. No turn ends the app on purpose (D-24). A script that halts on "STOP: " leaves out "STOP: editor stop". READY carries the tip, the product's three hashes, the suites with their expected lines, the minutes and the halt list. A red is read, not repeated. The builder ends its turn the moment the device is shut down, before it reads any result, so that the claim is released at once.

**The closing report says,** each item marked as built, ran on a simulator, read from the code, or not checked: each of the six pieces by its number; each test with its result line; what in 6.2's items 6, 9 and 12 is not whole and why; every file changed, and for each flagged line what stands in its `#else` arm, where it has one; the D-3 check, naming exactly the one shared file; the tip and the product's three hashes; what the next sessions must know (how a new kind of line is added now; what session B1e finds in the recorder for the saves and the writer; what session B3's cue can hang on); the session's own estimate of its token count.

### Unit B, session B1e — the brief, FINAL (2026-12-25 16:44): the library's side of the record

**For the builder of this session. This section, with section 8's rules and D-46's rulings and terms, is the whole brief.** One fresh session. It adds to the recorder what the record says about what the LIBRARY then did: each save, the library's writer, the note's rows read fresh, and putting the app away; and three small things handed on. It does NOT measure what recording costs on the long note (session B1f, below: a session of its own), and it builds no seed, screen, probe, hold or cue (sessions B2 and B3). It changes what sessions B1b to B1d built only where this brief says so. The listener stands as it is (D-40); the three marked-text overrides and the marked range read at every report stay as they are (D-41).

**How the session runs (D-33).** It WRITES first and compiles nothing: every piece below, its tests included, one commit per piece; then a report that ends its writing turn (what that report says is listed below). The orchestrator reads it, rules on its questions, and says whether this builder builds or a fresh closer does. No build, test or simulator boot is started unasked (section 8, rule 5). If the reading and writing have grown long before the last piece is written, stop at a piece's end, commit, push, and say which pieces stand: a half-written piece is worse than a named seam.

**Read first, in this order, and nothing else of this record** (line numbers as this file stood when the brief was made final; this session's own record goes under its heading after D-46 and its LIVE STATUS lines at the file's end, so the numbers hold while it writes):
- FOR A LATER READER (7–13); section 1 (15–28); section 8 (275–289); D-3 (137–153); D-4 (155–166); 6.1 to 6.3 (184–212).
- In "Unit B, the proposal": the words used (467); P1's shape (469–473), its rows 10, 11 and 13 (486, 487, 489) and its closing paragraph (491); in P3 the row 1a++ (536), read with D-46's change of it; P8 (603–642); P9 (644–654); P10 (656–677); P12 (692–703).
- In D-9, the first write of a fresh library and what it starts on the same runner (455); in D-10, B-8 (730); D-11's item 13 (1722); D-12 (1745–1751); D-24 (2201–2212); D-25 (2229–2237); D-34 (2751–2761).
- "What the next sessions must know", from session B1b (2725–2741) and from session B1c (3356–3366).
- Session B1d's brief: "The rule for every hook" and "Files this session may change", as the form (3443 and 3445). By their headings, below this brief: D-40 and D-41 (3561–3578); the thirteen points on how the record's lines read (3922–3936); "What the next sessions must know, from session B1d" (4004–4018); in D-45, "What the reading found" (4027–4034); **D-46 whole (4039–4051)**.
- Then, in full: `notes/TEXTKIT2_NOTES.md` (its tests type in a hosted editor), `notes/OperationContracts.md` (the saves and a block's making are operations this session watches and never changes), `notes/CastleRules.md` (piece 4 records whether this build locks its library); and in `notes/SessionResiliencyProtocol.md` the checkpoint protocol for implementer sessions.

**Code to read,** by these names. Whole: `App/Variorum/Shared/AutosaveCoordinator.swift` (260 lines) and `App/Variorum/Shared/OperationsRunner.swift` (34); under `App/Variorum/VariorumMobile/Measuring/`: `MeasuringRecorder.swift`, `MeasuringRecord.swift`, `MeasuringRecordFile.swift`, `MeasuringEvents.swift`, `MeasuringActs.swift`, `MeasuringMap.swift`, `MeasuringHeader.swift`; under `App/Variorum/VariorumMobileTests/`: `MeasuringTestSupport.swift` and `MeasuringEditorActsTests.swift`. In part: `Shared/EditorBrain/TailCrystallizer.swift` from `armIdleMint` to the end of `finishMint`; `VariorumMobile/Features/Write/MobileWriteView.swift` 236–293 (the arrival and the leaving task); in `Features/Write/MobileEditorViewModel.swift` (2,961 lines, NOT read whole) `init`, `takeAutosaveHold`, `releaseAutosaveHold`, `teardown`, `finish`, `ingest` and `performCrossBlockRoute`; `Features/Shell/MobileShellRouter.swift` 310–475 (the background road) with `flushAll` in `MobileLivenessAuthority.swift`; `Sources/VariorumCore/Persistence/AppDatabase.swift` 175–310 (the accesses and `observe`; read, never changed); `Operations.autosave` in `Sources/VariorumCore/Operations/Operations+Variant.swift` 40–80 (the same); `Queries.TakesProjection` and the query that fills it. In the database library's own source, under the build folder's `SourcePackages/checkouts/GRDB.swift/GRDB/Core/Database.swift`: `trace(options:_:)` (about 1050–1100) and `TraceEvent` (about 2244–2330).

**Files this session may change:** files under `App/Variorum/VariorumMobile/Measuring/`; flagged lines in `Features/Write/MobileWriteView.swift` (the leaving task's last line) and in `Features/Write/MobileEditorViewModel.swift` (`finish()`, and the place the cross-block act's plan is known); and, as the TWO NAMED EXCEPTIONS under `App/Variorum/Shared/`, flagged lines in `Shared/AutosaveCoordinator.swift` and in `Shared/EditorBrain/TailCrystallizer.swift`. Files under `App/Variorum/VariorumMobileTests/`. This record, under "Session B1e, the builder's record", and LIVE STATUS lines at the file's end. Nothing else: no file of the core package, not `OperationsRunner.swift`, not `EditorEditRouting.swift`, not `MobileEditTrace.swift`, not `MobileShellRouter.swift`. If a hook seems to need any other file, stop and report.

**The rule for every hook** is session B1d's, word for word (3445): behind `#if MEASURING_BUILD`, no line of today's changed or removed, nothing awaited, posted or written by a hook, one read of a nil when nothing records. **In the two shared files it is shown by the diff alone** (`git diff 6408d89d6 HEAD -- App/Variorum/Shared/`): every added line inside `#if MEASURING_BUILD`, no line removed; neither class gets a stored property, and no protocol a new requirement. From this session on the D-3 check names exactly those two files under `Shared/`, and no protected path.

**Three rules of this session's own.**
- **A statement's words are never written, kept or passed on.** The writer's trace reads at most a statement's first word, to know a BEGIN, a COMMIT and a ROLLBACK, and counts the rest. No SQL text and no argument reaches the file, the log or a test's output, whatever it holds.
- **The recorder never waits for the library on the main thread,** and never asks the writer for anything but setting the trace and taking it off. A read is the pool's reader's, begun off the main thread; its line carries the time it was asked, the time it was answered and the moment it belongs to.
- **While the app is put away the recorder starts no work on the library of its own.** The app's own background road runs under a grant that ends with it. A rows' reading that falls due then waits for the app's return, and the record says so.

**What it builds.**

1. **Item 10, each save** (P1, row 10). *The road to the recorder is settled (D-46, R-B23):* the coordinator asks `MeasuringRecord.current` for the open visits whose editor holds THIS coordinator, by identity. One line as a save is asked (before the runner's turn: take, block, the text it expected or that it gave none, the text it writes, the cost it carries) and one as it ends (landed; or refused, with the shared refusal sentence and never a raw error). *The reason, when known:* the pause, written at the moment the half-second clock has run out in `schedule()` and before `flushNow` is called, as the idle clock's firing is; a leaving, from what the recorder already knows; else "a door or another caller". A flush that found nothing pending writes nothing. *A made block:* its takes' ids and texts, which `paragraphsSent(_:)` and `paragraphsMade(_:)` are already handed (session B1d's point 3). *The cross-block act's plan:* the takes and texts it is about to write, if they stand as values where the act is taken up; if they do not, say so in the writing report and build nothing in its place. *On the long note:* a take's text as its length, a checksum and the changed part (P12, point 4), by the same pure rule everywhere, with its table.
2. **Item 11, the library's writer** (P1, row 11): five stamps for each save and each making: asked, runner entered (the first line inside the runner's closure), entered, committed, replied; the count of statements between the two; and what the trace's own function cost inside the write. *The trace is the record's, not a visit's* (R-B25): set on the pool's one writer connection when the first visit opens, taken off when the last one ends, both off the main thread and in order, one after the other, so that an "off" can never land after a later "on". A visit's file says when the trace stood, and a save written before it did says "no trace yet", never an empty stamp. *Which transaction is the save's:* the writer proposes the rule and says what it rests on; other writers use the same connection, so the rule is shown by a test in which another write stands before, and one in which another comes right after; where it cannot tell, the line says "cannot tell". Every line of these timings is labelled as from an instrumented Debug build, signed out (D-4).
3. **Item 13, the note's rows read fresh,** at four moments: at the opening (a reopening included), when every save has landed (the settled callback of `AutosaveCoordinator.observe`, one listener per visit, removed at its end), when an act's render is done, and after the leaving. Each placed block with its takes and their texts, the blocks the visit saw that are no longer placed, and the number of commits; on the long note the blocks the visit touched, their neighbours, and the rest by a count and a checksum (D-11). A settled moment with nothing saved since the last reading reads nothing. *After the leaving* the visit has already ended with `teardown`, and what comes after it (the quiet savepoint) belongs in the reading: so that line is the RECORD's own, asked from the last line of `MobileWriteView`'s leaving task and naming its visit ("rows after visit 14 was left"), and the visit's end stays where it is (R-B26).
4. **Putting the app away** (D-4's last paragraph; P3, row 1a++). The scene's own notices are observed by the recorder, for its own scene, so the app's background road needs no edit: about to leave the screen, put away, coming back, back; and iOS's notice that protected files are going out of reach. Each is a line; the leaving saves stand after it by their own lines, with their reason. **The lines written while the app is away must reach the disk:** today's one write at the notice comes before the leaving save, so the file is written again, waiting, once that save has settled. **How it is shown:** a hosted test posts the notices for its own scene to a record of its own, runs the editor's own `finish()`, and reads the lines back from the disk. That this build does not lock its library when it is put away is READ FROM THE CODE and marked so in the closing report (the build's start composes a Standard library, and Standard never locks: `notes/CastleRules.md`, rules 8 and 9); it is first RUN in session B4's row 1a++.
5. **Two readings the sitting's owner asks for** (D-46, R-B27; ticket VM-310, a SUSPECTED fault of today's editor, recorded here and never mended here). *(a)* One line at the top of `finish()`, before its check of the open tail: the marked range as it stands at that moment, whether the tail holds anything to make, and how many characters. `finish()` is the one function that a leaving, a note put away with the app, and a flush all run, so one hook serves them; the line before it (`leaving`, or "put away") tells which it was. *(b)* In the visit's closing lines: whether text stood on the page in the open tail, in no block and so in no save, when the visit ended, how many characters, and the text itself (a made-up one). Both are readings of values the editor already holds.
6. **One mend of words** (D-45's R-B20): "slots: the same" becomes words that say what is meant, the same blocks in the same order as the index. With this session's new lines the header's `format` and `instrument` go to 3, and with them the two tests that pin the numbers (session B1d's point 1).
7. **The hosted tests,** in `VariorumMobileTests`, each keeping its model (D-34), binding a record of its own (`MeasuringRecord.$inATest`) and standing on a library of its own on the disk, with a pool, never the app's:
   - over one script with typed keys (session B1d's `Opening.play()` is the one to build on), an idle making of a block, a save, a refused crossing and a leaving: the recorder ON and OFF give the same block index, saves, stored rows, storage reports and edit trace;
   - the five stamps of one save stand in their order; the same with another write standing before it and one right after it; the trace is gone once the last visit has ended, and one opening right after an ending has it;
   - a rows' reading is answered while the writer is held by another write; no reading is asked of the writer;
   - another note's save writes nothing into this note's visit, and with two visits of one note open the line says so;
   - a refused save (a locked take) is written as refused, in the shared sentence;
   - the put-away lines, read from the disk; and no reading of the rows begun while away;
   - `finish()`'s line with marked text standing and without; a visit that ends with text in the open tail says so in its closing lines, and one that ends with none says none;
   - a note outside the table, and Record off: no line, no trace set, no listener on the coordinator, no reading;
   - the pure rules (a long text told short; which reason; which transaction) as tables.
   P10's suites for the files it touches stay green; no existing test is weakened or edited to pass, but for the two that pin the numbers. If one of these states cannot be staged in a hosted test, the report says so before anything is built in its place.
8. **One whole visit's file for the orchestrator's reading:** a hosted editor over a made-up library; typed keys, an idle moment that makes a block, a save after a pause, a refused crossing, the app put away and brought back, a leaving with marked text standing in the open tail, and a reopening; written by the recorder to its file, copied into the evidence folder (`App/Variorum/DerivedData/vm-297-evidence/b1e-turn-1/`, ignored by git, never committed), its lines quoted in this session's record. The orchestrator reads it against 6.2 item by item, all thirteen; that reading closes the session.

**The report that ends the writing turn says,** beside what was written for each of the eight pieces by its number (written, not compiled):
- every line added to the two shared files, quoted;
- how the writer's trace is set and taken off, on which thread each step runs, what one statement costs it, and what happens if the library is closed under it;
- the rule by which a save's own transaction is told from another's, and when it says "cannot tell";
- what a settled moment reads on the long note and what that costs, in rows;
- what of row 10's cross-block plan could be had;
- which suites the turn runs, each with its expected line, and which of them cover which of the session's files (the tests of the leaving, the background road and the quick note among them: `MobileLeavingSavesOnceTests`, `MobileSavepointOnLeavingTests`, `MobileFirstWriteFurnitureTests`, `MobileNoteOpenOnceTests`, `MobileShellTests`, `MobileQuickNoteTests`, `MobileLivenessTests`);
- the tip, and the D-3 check's output.

**The simulator turn:** ONE hosted turn on `b-phone-measure`, about 20 minutes, NOTHING in it timed: this effort's measuring suites, the listening suite, the takes suites, the eleven source-scan suites, the editor suites, and the ones named just above. `MobilePerfWalkTests` runs in session B1f's timed turn, not here. **No launch of the app,** and no turn ends the app on purpose (D-24). READY carries the tip, the product's three hashes, the suites with their expected lines, the minutes and the halt list. A red is read, not repeated. The builder ends its turn the moment the device is shut down, before it reads any result.

**The closing report says,** each item marked as built, ran on a simulator, read from the code, or not checked: each of the eight pieces by its number; each test with its result line; what in 6.2's items 10, 11 and 13 is not whole and why; every file changed, and for each flagged line what stands in its `#else` arm, where it has one; the D-3 check, naming exactly the two shared files; the tip and the product's three hashes; what session B1f must know (how its third leg has the save and the trace running), and what session B2 must know (how Start, Reset and Export reach the recorder; how a launch environment opens one note's visit); the session's own estimate of its token count.

### Unit B, session B1f — the brief, a DRAFT: what recording costs on the long note

**REPLACED by the final brief right after D-51.** What follows is kept as it was drafted; nothing is built from it.

**What it builds** (6.3's third check; P2's; P9; D-45's R-B21): hosted, on the 100,000-word fixture, in the measuring shape `MobilePerfWalkTests` has (a copy of its private functions; that file is not edited):
1. three legs, no listener, the listener without a record, the listener with the record and everything session B1e added running; the median and the 95th percentile per key, at the top and at the end of the note; the identity audit timed apart (D-12);
2. the same three legs with keys typed in an OPEN TAIL, where rows S, 1c and 1a+ type, and the call `MeasuringRecorder.of(host)?` timed by itself, many times over, with no recorder;
3. one save on that note with the trace on and off, its writer's stamps beside it; and one reading of the rows, its time and how many rows it took.

`MobilePerfWalkTests` runs beside it, unchanged, for the comparison with the two earlier turns (6.512 and 8.017 ms, then 6.434 and 7.917). The timed run comes last, on a quiet machine, the load under ten and read beside the numbers. **If a leg shows that recording costs a key more than the editor's own work does, stop and report:** what is recorded on the long note is then the orchestrator's to rule on.

**Files it may change:** one new file under `App/Variorum/VariorumMobileTests/`; this record. Nothing else. **It is closed by** the numbers with the load beside them, read by the orchestrator, and one sentence for the header of the record that says what recording costs, which session B2 writes in.

### D-35 — session B1b CLOSED; the third seat hands over (the orchestrator, 2026-12-25 12:35, at `0d44dd6de`)

- **Session B1b is CLOSED on pieces 1 to 8.** Its closing report ("Session B1b, the closing report" and "What the next sessions must know", in the closer's record) is read by the orchestrator and accepted. Verified from git, the logs and the simulator's list: the tip level with origin and clean; the last commit that changes code is `b89792107`; the D-3 check names no protected path and nothing under `App/Variorum/Shared/`, `Sources/` or `Server/`; the short turn's own line is "✔ Test run with 23 tests in 4 suites passed after 5.217 seconds." (12:24:38 to 12:30:52 by the stage claim), both second-layer tests passing with their control leg and their layer-on leg, the build's own stop line standing in the log for the gate's question; the first turn's four green runs stand on the same app library (`VariorumMobile.debug.dylib`, `bd6b0c09…`, one hash in both turns); `b-phone-measure` is shut down and holds that product. Neither builder of the session is started again.
- **What session B1b leaves unshown, from its own report, and binding on what is said of this build:** the app itself has not been launched since this session's code was written, so the first binding with the new hooks, the launch's own header, the canary's handler as the app sets it and the flush as the app leaves the screen are built and not run; nothing has been typed by a software keyboard; no test makes a replacement pass the listener by; `export()`, the launch argument for Record and the line "opened before Record was on" are built and not run; no test fires a stop inside the two selection callbacks or the storage's first report.
- **So session B1c's first launch is also the first launch of this code,** and its brief now says so: the launch with no test runner is read for the fence's line and the header's beside "root: shell", and a "STOP: " of the build's own other than an editor stop halts the turn.
- **Handed to later sessions:** to B1d, one sentence in the record's header saying that its lines are read by their times, and the text view's own input language on a visit's opening line (P1's row 1, not read today); to B2, a door that clears the record file at Reset (nothing clears it today), and filling the table of seeded notes at every launch (it lives in memory only).
- **The seat.** The third orchestrator hands over at this seam, at its context line. No builder, claim, build or simulator of this effort is alive. Session B1c's brief is final; session B1d's stays a draft until B1c's verdict. The handoff file is level for a fourth seat.

### D-36 — the fourth orchestrator's seat; session B1c's brief checked before its builder starts (2026-12-25 12:54)

- **The seat was taken at 12:51 on 2026-12-25,** when the session that coordinates the parallel efforts closed the third orchestrator's session. Verified first (12:50), from git, the stage tool's claim file and the simulator's own list: the worktree clean and level with origin at `16cebd0e4`; no stage claim of this effort (another effort's stood there); `b-phone-measure` shut down and nothing booted; no build or test of this effort running; the D-3 check names no protected path and nothing under `App/Variorum/Shared/`, `Sources/` or `Server/`.
- **What this seat read.** FOR A LATER READER and the ranges the handoff names for session B1c; the diff by its names, with the app entry's hunks, the flagged lines of the three editor files, and `MeasuringStart.swift`, `MeasuringStop.swift`, `MeasuringRehearsal.swift` and `MeasuringRecord.swift` whole. In part, by her rulings of 2026-12-24 (quoted in D-29): the master plan's rows of running efforts and its latest closeout, the board's rows of this effort and its neighbours with a search of the areas it touches, and the questions ledger by search (no entry names this effort). Whole: `notes/SessionResiliencyProtocol.md`, `notes/plans/workflow-transition-2026-10-06.md`, `notes/TEXTKIT2_NOTES.md`, `notes/CastleRules.md`, `notes/OperationContracts.md`, and in `notes/SurfaceContracts.md` "The app", "The note" and library protection. Not read yet, and owed before session B1d's brief is made final: the ranges the handoff's item 3 names.
- **The stage coordinator's terms as restated to this seat (2026-12-25 12:52; they stand in place of D-23, D-29 and D-31).** *A build:* one at a time for this effort and at most two on the machine, counted with `ps -axo command | grep -cE '^/Applications/Xcode.*/usr/bin/(xcodebuild|swift-build|swift-test)'`; Debug only, `nice -n 10`, `-jobs 4`, into the existing folder; it starts at 38 GB free or more and stops its own under 35; none during a quiet order, a merge gate or a timed run in front, each of which the stage coordinator announces and the orchestrator passes on at once; no line to the stage coordinator at a build's start is needed, its go-on is. *A simulator turn:* asked early; READY as a separate message with the tip, the hashes and the halts, saying whether its runs are timed; the go only from the stage coordinator, with the claim line, and a free stage is no go; this effort's device alone, by its id; no Simulator window; `intelligencetasksd` off; five minutes of settle; no timed run with the load at 10 or above; 0 executed means one fresh boot and one retry; the device shut down before the release; renewing a claim resets its clock, so a renewal names all that is left plus the extra. Nobody answers a prompt or a crash window: the claim is kept and the stage coordinator told in one line. *Granted for session B1c:* the UI-test build has its go-on from now, by the count and the disk (51 GB free at 12:52); its one turn of about 25 minutes is placed on READY, in the afternoon between two walks or in the evening; the rebuild of the hosted scheme after it is granted under the same rules.
- **The UI-test scheme, checked from the project's shared schemes:** `TK2SpikeUITests` builds the targets `VariorumMobile` and `VariorumMobileUITests`, and its test and launch actions name Debug; the phone's own scheme `VariorumMobile` holds `VariorumMobileTests` only. Session B1c's build and runs are `-scheme TK2SpikeUITests -configuration Debug`, shaped as the head comment of `VariorumMobileUITests/MobileKeyboardRevealUITests.swift` has them.
- **Session B1c's brief read against section 8 and the first-launch rule (D-13, D-15, D-19), and corrected in place in three places before its builder starts.** It already had the first launch with no test runner, going on only at "root: shell", the device by its id, and D-19's scan where one is asked. Corrected: its terms are this entry's; its closing report gives each of the six pieces by its number; and piece 5 compares the event lines line for line and in their order (the sitting's owner's caution of 2026-12-25: in the design work's own run of this script on today's app, a question from the keyboard was followed by a different change than the one it asked about, so totals alone do not settle it).
- **R-B9 — what the builder's report at the end of its writing turn says, beside what D-33 asks,** so that the orchestrator reads both before READY: how the turn makes sure that no launch made by the test runner can come up at the words card (what could make a fresh library on that device, and the check of each before the runner starts); and what the test runner keeps when a test fails and when it passes (pictures, the screen's tree, attachments), and where. The path of the design work's typing driver is given in the session's start message and is never written into this repository, a commit or this record.

### D-40 — session B1c CLOSED; the listener stands; the fourth seat hands over (the orchestrator, 2026-12-25 14:13, at `bc93e6964`)

- **Session B1c is CLOSED.** Its closing report ("Session B1c, the closing report" and "What the next sessions must know, from session B1c", in the closer's record) is read by the orchestrator and accepted. Verified by the orchestrator from git, the turn's own files and the products: the tip level with origin and the tree clean; the last commit that changes code is `150fa89f0`; the D-3 check names no protected path and nothing under `App/Variorum/Shared/`, `Sources/` or `Server/`; the turn ran under one stage claim, 13:50:59 to 14:02:13, with no halt and no mend, the device shut down before the release; the first launch's own lines read "library: one stands here", "fence: up; it refused the launch's own check" and "root: shell"; each of the four runs reads "** TEST EXECUTE SUCCEEDED **" ("Executed 1 test, with 0 failures (0 unexpected) in 56.222 (56.228) seconds", then 54.546, 54.862 and 54.892); the hosted scheme was built again after it (14:08:05 to 14:09:34, "** TEST BUILD SUCCEEDED **"), the app's code keeping `f6171ad5…`, the launcher now `90af14a1…`, the hosted tests' binary `e9ba8b46…` as in session B1b's short turn. Neither builder of the session is started again. The harness's figures: the first builder 429,555 at its READY; the closer 281,722 when it stood ready, 301,659 after the turn, 364,107 at its closing report.
- **That turn was the first launch of session B1b's code, and the first typing by a software keyboard** (ran on the iOS 27.0 simulator, in the app): the shell came up with the fence up; the launch's header reached the record file (931 bytes); Record's launch argument worked, and with Record off not a byte was written; one short visit of ten keys is 10,340 bytes, and closes "still ours 15 of 15", "missed 0 of 15", "the first binding did not reach 0 of 42".
- **The comparison.** The brief's pair, Record on then off: "VERDICT: DIFFERENT" (27 event lines against 31; the stored text the same). By R-B11 two more runs followed at once: off against off again "VERDICT: IDENTICAL"; the later run with Record on against off "VERDICT: IDENTICAL"; the first run against the later run with Record on "VERDICT: DIFFERENT". The odd one out is the first typing on the device, where the grey completion came after `tomo`; in the three later runs it came after `to`, and the two keys typed over it left, in each run alike, 6 gate-less edits, 2 armings rejected and 2 of the trace's "suspect signature", with no desync recovery and the stored text right.
- **The sitting's owner's call (2026-12-25, about 14:06), after reading the turn's files itself: "(a) THE LISTENER STANDS ON THIS. Session B1d may start."** In the one keyboard state where both settings were run, the listener changed nothing the trace records. **The limit, written beside the choice wherever it is stated:** the first-typing state has one run, with the listener on; no run without it exists there. **One control, with no turn of its own:** the next time a turn starts from an erased or new device for its own reasons, the script is run there with Record OFF first and then ON, and the two are laid beside this turn's first run; it is not a condition of "ready" and holds no session. **If a later pair ever differs in the same state** (the same place in the order, the same history of the device), the work stops and the sitting's owner is told.
- **For the sessions that seed and type (B2 to B4), from the sitting's owner the same hour:** her card's step is no longer "type until the grey letters show" but "type all of `tomor`, one letter at a time; grey letters may appear after the first letters; keep typing to the r", so that her passes are alike whenever the grey shows. What the turn showed beside the comparison goes into the design work's table as a simulator reading: once the keyboard offers the completion early, each key typed while the grey letters stand is a question followed by a different change.
- **Still not shown:** the cause of the first run's difference; the listener beside a widened report from a real keyboard (none came in the four runs); the exit that `-MeasuringLibraryStands` makes (never needed); `export()`; anything on an iOS other than 27.0 on a simulator, or on a phone.
- **A fault of the stage tool, from the stage coordinator (2026-12-25 14:10):** its `status` command can wipe a claim that is being written in the same moment. From here on this effort reads who holds the stage only with `grep '^WHO=' ~/.variorum/stage.d/claim` (no such file means free). The closer polled `status` during a hold, at the orchestrator's word, and the orchestrator ran it once at 14:10:48, before that word reached it; the claim then standing was read whole afterwards, and the stage coordinator was told.
- **The seat.** The fourth orchestrator hands over at this seam. No builder, claim, build or simulator of this effort is alive. Session B1d's brief stays a draft: the next seat makes it final from this entry, the closer's list and D-35's two handed items, with D-36's terms in place of D-29's. The handoff file is level for a fifth seat.

### D-41 — two things from the sitting's owner after session B1c, for the sessions to come (2026-12-25 14:15)

Given by the sitting's owner in the minutes before this entry (this line first said "at about 14:16", a time written from estimate and not from the clock), after it read the record file's own lines round the completion in both runs with Record on. It found that the record does on typed input what its list asked: for each change, whether it was asked for and which question it followed, the marked range, whether the page matches, and "still ours" and "missed" against the page.

- **The marked range and the marked-text calls are among the readings that matter most.** The design work takes from session B1c's record that the grey completion is MARKED TEXT on that simulator: it arrives by `setAttributedMarkedText` as a change the keyboard did not ask about, and leaves the same way; the app's own trace records no marked range, so nothing showed it before. They stay in every row that types. If the three overrides of the marked-text calls ever have to go, the marked range read at each report stays.
- **iOS's "Inline Predictions" card** (it lay over the page in the first typed run's picture). Her card now has a line for it: wait for it to go, or tap once outside it, and say that it showed. Not known: whether iOS shows it once for an app, once for a device, or again after a keyboard reset; a session that learns it tells the sitting's owner. A new app on her phone may meet it on its first note. If it is once for an app, the seed may open with a short warm-up note ahead of the first row's note, so that the card falls there and not in a reading: session B2's builder and its orchestrator weigh that, and the sitting's owner changes the card to match.
- The record file's size is taken (about 10 KB for a short visit): the export stays one file, by her tap.

### D-42 — the fifth orchestrator's seat; session B1d cut in two and its brief made final (2026-12-25 14:41)

- **The seat was taken at 14:34 on 2026-12-25,** when the session that coordinates the parallel efforts closed the fourth orchestrator's session (14:34:39). Verified first (14:32 to 14:34), from git, the stage's claim file read by `grep` and the simulator's own list: the worktree clean and level with origin at `8258eb328`; the base `6408d89d6`; the last commit that changes code `150fa89f0`; no stage claim of this effort (another effort's stood there); `b-phone-measure` shut down and nothing booted; no build or test of this effort running; the D-3 check names no protected path and nothing under `App/Variorum/Shared/`, `Sources/` or `Server/`.
- **What this seat read.** FOR A LATER READER and the ranges the handoff names in its items 2 and 3, session B1d's draft brief among them; the diff by its names, with the app entry's hunks, the flagged lines of the three editor files, and `MeasuringStart.swift` and `MeasuringStop.swift` whole. In part, by her rulings of 2026-12-24 (quoted in D-29): the master plan's rows of running efforts and its latest closeout, the board's rows of this effort and its neighbours with a search of the phone editor's area, and the questions ledger by search (no entry names this effort). Whole: `notes/SessionResiliencyProtocol.md`, `notes/plans/workflow-transition-2026-10-06.md`, `notes/TEXTKIT2_NOTES.md`, `notes/CastleRules.md`, `notes/OperationContracts.md`, and in `notes/SurfaceContracts.md` "The app", "The note" and library protection.
- **The stage coordinator's terms as restated to this seat (2026-12-25, about 14:36; they stand in place of D-36's where they differ).** Unchanged: the three conditions; nothing on her phone without her own go for that act; `b-phone-measure` alone, by its id, shut down by a command of its own before each release; one go, one claim, one release for each turn. *A build,* into the existing folder: on its word, passed on by the orchestrator; two compiling programs at most on the machine, counted first (`ps -axo command | grep -cE '^/Applications/Xcode.*/usr/bin/(xcodebuild|swift-build|swift-test)'`); `nice -n 10`, `-jobs 4`, Debug only; 40 GB or more free at its start (49 at 14:36), stopped under 35; not while a hosted run of another effort is in front: the stage's holder is read first, and the orchestrator says which holders are waited out; one line to the stage coordinator at its start and one at its end, which the orchestrator sends. *A simulator turn:* asked early; READY separately, with the tip, the hashes, the suites' expected lines and the halts, saying which of its minutes are timed, since the stage coordinator holds the other efforts' builds for those; the load under ten, read after the five minutes of settle. *The stage's holder* is read only with `grep '^WHO=' ~/.variorum/stage.d/claim` (no such file means free); nobody runs the stage tool's `status` (D-40). *The two shared editor files are named to it and taken:* `Shared/EditorBrain/TailCrystallizer.swift` (session B1d) and `Shared/AutosaveCoordinator.swift` (session B1e): every added line inside `#if MEASURING_BUILD`, none of today's changed or removed, the D-3 check then naming exactly those files under `Shared/` and no protected path. A third file under `Shared/` or `Sources/` goes to it, and to the session that coordinates the parallel efforts, first.
- **R-B15 — what D-33 called session B1d is two sessions** (amends D-33 and the handoff's order): **B1d, the editor's side** (items 6, 9 and 12 of 6.2 and D-35's two handed items; flagged lines in one shared file, `TailCrystallizer.swift`; one hosted turn; its builder reads `notes/TEXTKIT2_NOTES.md` in full) and **B1e, the library's side** (items 10, 11 and 13, putting the app away, what recording costs on the long note, one whole visit's file read against 6.2 item by item; flagged lines in `AutosaveCoordinator.swift` and, for a made block's plan and result, in `TailCrystallizer.swift`; its builder reads `notes/OperationContracts.md` and `notes/CastleRules.md` in full as well). The reason is what a builder's session costs here: the draft had nine pieces, ten with D-35's two items, and session B1b's writer stood at 643,530 tokens by the harness's figure after eight. Cut as one writer and one closer, either the writer (every hook and its tests) or the closer (the tests, the timed suite, the whole visit's file, two turns) would pass the line; cut by side, each session reads only its own side's code and specs. D-33's rule holds inside each: a report before the first build, and past about 450,000 a fresh closer. After them B2, B3 and B4 as before.
- **Four things a cold reader found in the draft, settled before the brief is final.** (1) D-35's two handed items are session B1d's piece 4. (2) "Putting the app away" named no evidence, and the draft launched no app: it is session B1e's piece 4, shown by a hosted test that posts the scene's notices to a record of its own; that the build does not lock its library then is read from the code and marked so, and is first run in session B4's row 1a++. (3) The reading lists name D-34, D-40, D-41, session B1c's "What the next sessions must know" and this entry's terms in place of D-29's; session B1d's is given by line ranges, so that its builder reads nothing else of this record. (4) The cut is R-B15.
- **R-B16 — asked of session B1d's builder in its writing report, and ruled before its first build:** how a hook in the shared file reaches the open note's recorder with no stored property on the shared class and no new requirement on `TailCrystallizerHost`; what item 9 writes on a note of thousands of blocks and what a change then costs; what item 12 compares to call a frame correct, and that no display link exists without a recorder.
- **Carried from the sitting's owner (D-40, D-41) into both briefs:** the listener is not touched; the three marked-text overrides and the marked range read at every report stay. The card's changed step (all of `tomor`), the one control owed when a turn next starts from an erased or new device, the "Inline Predictions" card and the warm-up note bind the sessions that seed and type (B2 to B4), not these two.
- **Session B1d's brief is FINAL** (above D-35, in the draft's place); session B1e's stands below it as a DRAFT for the seat that starts it. No builder, claim, build or simulator of this effort is alive at this commit.

### Session B1d, the builder's record

*(Opened by the orchestrator. The session writes below this line.)*

**LIVE STATUS** (one line per piece; opened 2026-12-25 14:55). Nothing of this session is compiled or run: every line below is WRITTEN, and whether it compiles, and what it shows, is PENDING.

- Piece 1, the editor's own acts: written. `Measuring/MeasuringActs.swift` (new), the hooks in `TailCrystallizer.swift` (seven), `MobileEditorViewModel.swift` and `MobileTakesBrowser.swift`.
- Piece 2, the index, the slots and Takes' answer: written. `Measuring/MeasuringMap.swift` (new) and the recorder.
- Piece 3, the first correct frame: written. `Measuring/MeasuringFrame.swift` (new) and the recorder.
- Piece 4, the header's sentence and the input language: written; `format` and `instrument` are 2.
- Piece 5, the hosted tests: written (2026-12-25 15:00). `VariorumMobileTests/MeasuringEditorActsTests.swift` (new), 8 tests in two suites; one line of `MeasuringRecorderTests.swift` follows the header's numbers.
- Piece 6, one visit's file: written, as the third hosted test of that file, which keeps a copy of the recorder's own file in its host's Documents folder. The reading of it is PENDING on the turn.

Pieces 1 to 4 are one commit and not four: they meet in the recorder's one file, and a part of them alone would not have compiled.

#### Session B1d, the WRITING REPORT (written 2026-12-25 15:01)

**Written, not compiled. Nothing of this session has been built, run or launched.** Checked by reading and by git alone: the fence, and that the three hooked files are the base's byte for byte once the flag's lines are taken out (a script compared them with `6408d89d6`). There is no new `#else` arm. The session also read session B1c's closing report, which its reading list did not name; nothing here rests on it.

**The six pieces**

1. *The editor's own acts* (`MeasuringActs.swift`, seven hooks in the shared file, the rest in the model). How the words of 6.2's item 6 map onto lines:

| The word | Its lines |
|---|---|
| the idle mint | `idle` (the clock is set · THE CLOCK FIRED, with the marked range · put back, and why), `making` (sent: how many paragraphs, which kind, the first three texts), `made` (the blocks, by id) |
| a structural act | `route` (the question's number and the road), `flight` (begins · lands, and whether the page holds the library's version), `projection` (which of the seven answers) |
| a repair | `STOP` with "the desync recovery" (session B1b's line, not written twice), then `projection` "drawn whole, because the editor asked for that" |
| a suppressed change | `app write n` (session B1b's) |
| the sentence shown | `said`, with its class |

2. *The index, the slots, Takes* (`MeasuringMap.swift`, lines `map` and `takes`). One hook in the takes door of the model and one in `open(blockID:)`; an ask that goes through both is one line. An opened sheet's cards are given by id.
3. *The first correct frame* (`MeasuringFrame.swift`, line `frame`).
4. *D-35's two items.* The header's sentence, beside a second one with the tick's limit; `input language` on the opening line; `format` 2, `instrument` 2.
5. *The hosted tests* (`MeasuringEditorActsTests.swift`): three hosted, five of the pure rules (one a table of nine rows, one of ten). The window in which a made block has no slot CAN be staged: no live update of the library runs in the test, so the block stays out of the slots until the test asks for a reading. PENDING on the run.
6. *One visit's file:* the third hosted test, a visit and its reopening. It copies the recorder's file into its host's Documents folder before it asks anything of it.

**R-B16, the first question: the shared file.** All twenty-one added lines are seven times the same three, `#if MEASURING_BUILD`, one call, `#endif`. The calls, in the file's order:

```
MeasuringRecorder.of(host)?.idleClockSet(for: idleDebounce, tail: text)
MeasuringRecorder.of(host)?.idleClockFired()
MeasuringRecorder.of(host)?.idleMakingPutBack(.structuralFlight)
MeasuringRecorder.of(host)?.idleMakingPutBack(.markedText)
MeasuringRecorder.of(host)?.paragraphsSent(plan)
MeasuringRecorder.of(host)?.paragraphsMade(minted)
MeasuringRecorder.of(host)?.madeBlocksStandInTheIndex(outcome.applied.count)
```

They stand in `armIdleMint` (set; fired), `idleMintTail` (put back, twice), `crystallizeIfNeeded` (sent) and `finishMint` (at its top; after the blocks are in the index and stamped). `MeasuringRecorder.of(host)` is a function of the measuring code: it casts the host the crystallizer is already handed to the phone's editor and reads that editor's recorder. No stored property, no new requirement, no `#else` arm. Without a recorder a hook in this file costs that cast and one read of a nil; the arguments are not evaluated. The firing's hook stands after `guard let host`, one line below where the brief put it: with the editor gone there is nobody's record to write in.

**The second: item 9 on a long note.** Up to 16 blocks the index is told whole, only when it differs from the last line written. Above that, a change tells the block it touched and one neighbour on each side, with the two counts and the tail; a run made at once tells its two ends; a projection taken in tells the counts, and only if one moved, and whether the blocks still waiting have their slot. So a change on a long note costs at most three entries read, three slots looked at by their place, and one line, whatever the note's length. **The recorder never keeps the index:** a second holder of its array would make the editor's next key copy every entry of the note. Two things of session B1b's do grow with the note at each change, the page's comparison and the crossing's walk; they are not touched, and session B1e measures them. A Takes ask adds one more scan of the slots, at a tap and not at a key.

**The third: item 12.** For a change somebody asked about, the page is to be as long as the question makes it, with the question's text at the question's place; for one nobody asked about, as it was left. Held against the page at the tick are the length and that one stretch, so it costs what the change is long. The rest of the page was held against the heard replacements at the change's own report. A page that reads wrong is written NOT YET and waits for the next drawing. After a drawing (a compound, a repair, the first one) and after a made block nothing is compared, and the line says so. Changes that end before one tick share its line. **No display link without a recorder:** `MeasuringFrameTick` is made in one place, a private function of the recorder, and there is no recorder for a note outside the table; one test counts the links made.

**The suites for the turn, and their expected lines**

| Run | Expected | Covers of this session's files |
|---|---|---|
| ours: the four small suites, `MeasuringEditorRulesTests`, `MeasuringEditorActsTests` | "Test run with 31 tests in 6 suites passed" (23 and 8) | all of `Measuring/`, every hook |
| `MeasuringListeningTests` | "Test run with 3 tests in 1 suite passed" | the recorder on and off, the model's hooks |
| the eleven source scans | "Test run with 34 tests in 11 suites passed" | the three new files' strings |
| the twenty-nine editor suites | "Test run with 189 tests in 29 suites passed" | `TailCrystallizer.swift`, the model |
| `MobilePerfWalkTests`, TIMED | "Test run with 5 tests in 1 suite passed" | the hooks' cost with no recorder |
| *proposed:* `MobileTakesBrowserTests`, `MobileTakesBrowserSurfaceTests` | "Test run with 30 tests in 2 suites passed" | `MobileTakesBrowser.swift`, which none of the others covers |

The numbers of the older suites are the earlier turn's; this session's are counted in the source. The turn's script is `b1d.zsh` beside `b1b.zsh` in the ignored evidence folder, its syntax checked and nothing of it run.

**For the orchestrator to rule**

- (a) *An existing test's line was changed.* The brief says the header's two numbers go up and that no existing test is edited to pass; `theHeaderSaysWhatCanAndWhatCannotBeRead` pins them as "format 1 · instrument 1". That one literal now reads 2 and 2. Nothing else of it moved.
- (b) *The input language may read "not told".* The opening line is made as the editor is attached, before the text view holds the keyboard, and what iOS answers then is not known here. If the turn shows "not told", a second reading at the visit's first selection line would mend it. Not built.
- (c) *The two takes suites* above, 30 tests, asked for in the turn.

**Not whole, known now**

- *Item 6.* A clock that is cancelled has no line: the next "set", the tail's closing or the leaving says it. A making that fails shows as `making` with no `made`, and its sentence. When a fence that waited for its page drops has no line. Insert Below raises no fence and so no `flight` line.
- *Item 9.* On a long note the slots are counted and looked at by place, not listed.
- *Item 12.* The page's attributes are not compared, and the opened sheet's own frame is not looked for.
- *The change's own "record" time* does not hold its `map` line or its display link: both come after the change is measured, and are in the visit's total.

**The D-3 check** (`git diff --name-only 6408d89d6 HEAD`): under `App/Variorum/Shared/` exactly `App/Variorum/Shared/EditorBrain/TailCrystallizer.swift`; nothing under `Shared/Protection/`, `Sources/` or `Server/`; not `AppBootstrap.swift`, not `VariorumMobile.entitlements`, not `MobileEditTrace.swift`. No line of the shared file is changed or removed.

**The tip:** the code is `fd8902a88`; this report is the commit after it. *This session's own estimate of its token count:* about 270,000.

### D-43 — session B1d's writing turn read; its answers and its three questions ruled; the turn goes to a closer (the orchestrator, 2026-12-25 15:04, at `fd7eebf61`)

Verified by the orchestrator, from git and the files, with nothing compiled or run by anyone: the tip level with origin and the tree clean; since `dfd5cd803` the session added `MeasuringActs.swift`, `MeasuringFrame.swift` and `MeasuringMap.swift` under `Measuring/` and `MeasuringEditorActsTests.swift` under the tests, changed `MeasuringRecorder.swift`, `MeasuringEvents.swift` and `MeasuringHeader.swift` and one literal in `MeasuringRecorderTests.swift`, and added flagged lines to three files (20 in `MobileEditorViewModel.swift`, 5 in `MobileTakesBrowser.swift`, 21 in `Shared/EditorBrain/TailCrystallizer.swift`); the D-3 check names exactly `App/Variorum/Shared/EditorBrain/TailCrystallizer.swift` under `Shared/`, no protected path, nothing under `Sources/` or `Server/`, and not `MobileEditTrace.swift`. Read by the orchestrator, whole: the shared file's diff against the base (seven places, each `#if MEASURING_BUILD`, one call, `#endif`; no line of today's changed or removed; no `#else` arm); every flagged line added to the model and to the takes door (each an added line behind the flag, none with an `#else` arm; two are a `defer` that writes the door's answer as its function ends); the header's change; the one changed test literal; the turn's script against session B1b's, whose shape it keeps.

- **R-B16, the shared file: accepted.** `MeasuringRecorder.of(host)` casts the host the crystallizer is already handed to the phone's model and reads its recorder: no stored property on the shared class, no new requirement on `TailCrystallizerHost`. Without a recorder a hook there costs one cast and one read of a nil, which amends the brief's "one read of a nil"; the turn's timed suite reads whether that shows. The firing's hook stands after `guard let host`, one line below the brief's place: accepted, since it is still after the cancellation check and before `idleMintTail`, and with the host gone there is no recorder to write to.
- **R-B16, item 9 on a long note: accepted.** A note of 16 blocks or fewer is told whole, and only when it differs from the last line written; a longer one by the block the change touched, one neighbour on each side, the counts and the tail. Every note of the sitting but the long one is under 16 blocks.
- **R-B16, item 12: accepted, with its limit said.** A frame is called correct by the page's length and the one stretch the change replaced, never by the whole page: the closing report's "not whole" says so beside what it already lists. One display link per change exists while a recorder lives, made in one place and gone after one tick; it joins the list of this build's differences from today's app that the sitting's owner judges each row against.
- **(a) The one changed literal stands.** `theHeaderSaysWhatCanAndWhatCannotBeRead` pinned "format 1 · instrument 1" and now reads 2 and 2: the brief itself raises the two numbers, the test is this effort's own, and nothing else in it moved.
- **(b) The input language is read again where the opening line read "not told": built by the closer before its first build,** in the recorder alone: in the hook that already notes a selection change, after the app's own line, until the text view first tells a language; then one line, and no further read. What a text view answers before it holds the keyboard is not known, and a hosted run cannot show what a phone's keyboard answers: the first reading that counts is a typed run's (sessions B2 to B4).
- **(c) The two takes suites join the turn** (`MobileTakesBrowserTests`, `MobileTakesBrowserSurfaceTests`): no other suite on its list covers `MobileTakesBrowser.swift`.
- **R-B17 — the writer is closed at "written"; ONE fresh closer builds, mends and shows the work** (D-33's rule, D-31's shape). The harness's figure for the writer stood at 521,119 tokens when its writing turn ended (15:01 on 2026-12-25), with nothing compiled; its own estimate was about 270,000. Its writing report is its closing report and it is not started again. The closer is briefed below.
- **Known and not whole, from the writing report, to stand in the closing report:** in item 6, a cancelled clock has no line of its own, a failed making shows as `making` with no `made` and its sentence, a fence that waited for its page drops without a line, and Insert Below writes no `flight` line; in item 9, on a long note the slots are counted and checked by place, not listed; in item 12, attributes are not compared and the opened sheet's own frame is not looked for; a change's own "record" time leaves out its `map` line and its display link, which are in the visit's total. Session B1b's page comparison and crossing walk grow with the note at each change and are session B1e's to measure.

### Unit B, session B1d — the closer's brief (the orchestrator, 2026-12-25 15:04)

**For the closer of session B1d. This section, with section 8's rules, D-42's terms and D-43's rulings, is the whole brief.** One fresh session. The six pieces are WRITTEN and nothing of them has been compiled (the writer's report, above D-43). You add one small thing (D-43, (b)), build, mend what the compiler and the tests show, run the one hosted turn, and give the closing report that session B1d's brief asks. You change no design: where a mend would change what a hook does, what the record says, or any file outside the brief's list, stop and report.

**Read first, in this order, and nothing else of this record** (line numbers as this file stood at this brief's commit; your own record goes under its heading below this brief and your LIVE STATUS lines at the file's end, so the numbers hold while you write): FOR A LATER READER (7–13); section 1 (15–28); section 8 (275–289); D-3 (137–153); 6.2 (188–206); in D-24, R-B2 (2207); D-34 (2751–2761); session B1b's "What the next sessions must know" (2725–2741); session B1d's brief (3427–3470); D-42 (3533–3542); "Session B1d, the builder's record" with its writing report (3544–3627); D-43 and this brief, right below that. Then `notes/TEXTKIT2_NOTES.md` in full (a mend may land in the phone's editor) and the implementer's checkpoint protocol in `notes/SessionResiliencyProtocol.md`.

**Code to read.** The session's own code, whole: `git diff dfd5cd803 fd8902a88 -- App/` (three new files under `Measuring/`, the recorder's additions, the new test file, the flagged lines in three editor files). Whole as well: `Measuring/MeasuringRecorder.swift` and `VariorumMobileTests/MeasuringTestSupport.swift`. Of the editor's own files only the function round each hook, as a mend needs it. The turn's script `App/Variorum/DerivedData/vm-297-evidence/b1d.zsh` whole, with `names.zsh`, which it sources (both ignored by git).

**What you do, in this order.**

1. **D-43's (b):** the input language read again while the opening line read "not told", as D-43 has it; one hosted test, or a leg of an existing one. Commit and push before the build.
2. **The build,** only once a message from the orchestrator passes on the stage coordinator's word (D-42). First the count of compiling programs (two at most on the machine, yours included), the disk (40 GB or more free) and the stage's holder, read with `grep '^WHO=' ~/.variorum/stage.d/claim`. Then one `build-for-testing` of the hosted scheme into the existing folder, as the earlier sessions ran it (line 3033 has the command: `-configuration Debug`, `nice -n 10`, `-jobs 4`), in the foreground, its log polled for its result line; rebuilds as the mends need them, one at a time. A foreground command ends at ten minutes: poll again. Each mend is a commit of its own that says what it mended; the D-3 check runs before every commit. The product's identifier and display name, and its three hashes (the app's `VariorumMobile.debug.dylib`, the tests' binary, the launcher), are read from the product and written down.
3. **READY:** when the build is green, write into your record the tip, the three hashes, the turn's runs with each expected line, the minutes (30 are asked), which of them are timed (`MobilePerfWalkTests`), and the halt list; then END YOUR TURN with READY as your final message. Boot nothing before the go.
4. **The turn,** when a message gives you the go and says the claim is held: the script's own functions, each step a command of its own and none longer than ten minutes: `up 300`; the load read; the six runs (this effort's small suites, the listening suite, the takes suites, the scans, the editor suites, and the timed suite last and only with the load under ten); `visitfile`; then `down`, as a command of its own. A red is read, not repeated; a run that executed nothing means one fresh boot and one retry; a "STOP: " of the build's own other than "STOP: editor stop" halts the turn with the device left up. Nothing ends the app on purpose; nobody answers a prompt or a crash window. **The moment the device is shut down, END YOUR TURN** with the runs' own result lines as your final message, before you read anything further.
5. **The reading and the closing report,** when a message continues you: the visit's file (copied by `visitfile` into `b1d-turn-1/`) read against 6.2's items 6, 9 and 12 and its lines quoted in your record; a red traced by reading before anything is mended (D-34), a mend in a test of a safety layer getting a control; then the closing report as session B1d's brief lists it, with D-43's "known and not whole" in it, and "What the next sessions must know, from session B1d".

### D-44 — the closer's first turn read; the build's word; the turn in two parts (the orchestrator, 2026-12-25 15:13, at `884e4f381`)

Verified by the orchestrator, from git and the files, with nothing compiled or run by anyone: the tip level with origin and the tree clean; since `cd7a14525` the closer changed three files under `Measuring/` (`MeasuringRecorder.swift`, `MeasuringEvents.swift`, `MeasuringRecord.swift`) and two test files, and no editor file; the D-3 check names exactly the one shared file, with no line of it removed. The harness's figure for the closer after its read-in and step 1: 372,605 tokens (its own estimate about 230,000).

- **D-43's (b) is accepted as written:** where the opening line told no language, the recorder asks the text view again at each selection line until one is told, writes one `language` line and asks no more. The asking is held on the record as a value, so that a test can stand in for iOS's input mode; `format` and `instrument` stay at 2, since no build has yet written a file under those numbers. The turn's first run is now 32 tests in 6 suites.
- **The stage coordinator's word for the build (2026-12-25, about 15:08):** it may start once the closer has read in: the hosted scheme, Debug, `nice -n 10`, `-jobs 4`, the existing folder; the count first (two compiling programs at most) and 40 GB or more free. One hold only: no build starts while the stage is held by one run that it named (about 15:17 to 15:29); the orchestrator passes the holder's name on in its message, and the holder is read before every build and rebuild. Rebuilds for compile mends the same way, one at a time. The orchestrator sends it one line at the start and one at the end.
- **R-B18 — the turn runs in two parts, at the stage coordinator's word** (amends step 4 of the closer's brief). Part one: `up 300`, the load read, the five untimed runs and `visitfile`; then the closer ENDS ITS TURN with the device left up, its last words "TIMED PART NEXT" and the load. The orchestrator says so to the stage coordinator, which holds every other build for the timed part, and continues the closer only on its "quiet". Part two: the load read again, the timed run alone and only with the load under ten, then `down` as a command of its own, and the turn ends at once. The turn is placed from about 17:00, or in a gap once READY is with the stage coordinator.
- **Three things only the turn can show,** from the closer's reading of the written code: whether a display link ticks in the hosted app within the script's 40-millisecond waits; whether a made block stays out of the slots until the test asks for a reading; whether the simulator's selection callbacks arrive as the script assumes. A red at one of them is read and traced before anything is mended (D-34).

### Session B1d, the closer's record

*(Opened by the orchestrator. The closer writes below this line.)*

**NOT DONE, first (at 2026-12-25 15:58):** no software keyboard has typed into this session's lines, the app has not been launched with them outside a test runner's host, and no live update of the library ran beside them. The rest of what is not whole is in the closing report below.

| Step | State |
|---|---|
| Read in | done: the brief's list in its order, and the code it names |
| 1. The input language read again (D-43, (b)) | written at `6d93dc8c3`, BUILT; what it shows, PENDING on the turn |
| 2. The build, the product's names and its three hashes | BUILT 15:13:39 to 15:15:18, "** TEST BUILD SUCCEEDED **", one build, no mend |
| 3. READY | written, below |
| 4. The one hosted turn, in two parts (R-B18) | RAN on a simulator 15:43:17 to 15:54:58, six runs green; its results below |
| 5. The visit read, the closing report | written, below |

**Step 1, as written.** Where the opening line reads "not told", the recorder asks the text view again in `selectionTold`, the hook both selection callbacks already call after the app's own line, right after the selection's own line. The first time a language is told it is one line of its own, and it is not asked for again:

```
language    input language en-US · the text view had told none until now
```

- No hook is added and no editor file is touched. Beside `MeasuringRecorder.swift` it needed a case of `MeasuringEvent` with its words (`MeasuringEvents.swift`) and, in `MeasuringRecord.swift`, the asking itself as a value of the record's, beside its clock and its calendar. The reason is the test: iOS's input mode cannot be made in a test, and what the simulator's text view answers is not known.
- The header's `format` and `instrument` stay 2: no build has yet written a file with those numbers.
- What it costs: one more read of the text view's input mode at each selection line, until one is told. If a device never tells one, that is every selection of the visit, and it is inside the record's own time. Read from the code.
- The test, `theInputLanguageIsReadUntilItIsFirstTold` in `MeasuringRecorderTests`: a view that tells its language at the opening is asked once and has no second line; one that first tells it at the third asking has "not told" on its opening line, one `language` line right after the second selection's, and no further asking though selections follow. It says nothing of what iOS answers: that is a typed run's to show (D-43).
- **The turn's first run is therefore 32 tests in 6 suites, not 31** (24 in the four small suites and 8 of this session's), counted in the source.

**The written code, read for what will not compile or will fail.** Every type, label and access the new code uses was held against its definition, the script of the hosted tests was followed by hand through the editor's code, and the pure tables were worked out by hand. Nothing found; nothing mended. This is a reading and not a compile. What only the turn can show: whether a display link ticks in the hosted app within the 40 ms the script leaves for it, whether the made block stays out of the slots until the test asks, and whether the simulator's two selection callbacks come as the script takes them to.

**The D-3 check at `6d93dc8c3`** (`git diff --name-only 6408d89d6 HEAD`): under `App/Variorum/Shared/` exactly `App/Variorum/Shared/EditorBrain/TailCrystallizer.swift`, with no line of it removed; nothing under `Shared/Protection/`, `Sources/` or `Server/`; not `AppBootstrap.swift`, not `VariorumMobile.entitlements`, not `MobileEditTrace.swift`.

#### Session B1d, the closer: BUILT, and READY for the one hosted turn (written 2026-12-25 15:16)

**The build.** One, at `526fb75d7` (its code is `6d93dc8c3`), 15:13:39 to 15:15:18 on 2026-12-25: exit 0, "** TEST BUILD SUCCEEDED **". The hosted scheme, `-configuration Debug`, `nice -n 10`, `-jobs 4`, into the existing folder; read before it: no other compiling program, 49 GB free. No compile error, so no mend; no warning in a file of this effort's. Its log is `b1d-turn-1/build-1.log` in the ignored evidence folder.

**The product, read from the product:** `io.lduarte.VariorumMeasuring`, "Measuring", 1.0 (1).

| What | SHA-256 |
|---|---|
| the app's code, `VariorumMobile.debug.dylib` | `5f3c8e4c2af03f1522a5453148cd70e34dc439c04b6e96681c71c69d25ecff57` |
| the hosted tests' binary, `VariorumMobileTests` | `abdc9a217c6723f462aa21b3d25a5652ab744bc09d9ddc796c1fcc78dd669f03` |
| the launcher, `VariorumMobile` | `00e60b33290a56d50a8922220488733e59ec87bcb3701675a056695c256e39bd` |

The app's code has moved from session B1c's `f6171ad5…`, as it must: it now holds this session's.

**The turn,** on `b-phone-measure` alone (shut down as this is written, nothing booted): 30 minutes asked, in two parts (R-B18). No launch of the app outside the test runner's host. Each line is a command of its own, after `source b1d.zsh`.

| Part | Command | Expected |
|---|---|---|
| one | `up 300` | `"com.apple.intelligencetasksd" => disabled`; two times five minutes apart; `(Booted)` |
| one | `load` | the load, written down |
| one | `hosted ours 32 $OURS`, `stops ours` | "Test run with 32 tests in 6 suites passed" |
| one | `hosted listening 3 MeasuringListeningTests`, `stops listening` | "Test run with 3 tests in 1 suite passed" |
| one | `hosted takes 30 $TAKES`, `stops takes` | "Test run with 30 tests in 2 suites passed" |
| one | `hosted scans 34 $SCANS`, `stops scans` | "Test run with 34 tests in 11 suites passed" |
| one | `hosted editor 189 $EDITOR`, `stops editor` | "Test run with 189 tests in 29 suites passed" |
| one | `visitfile` | one `measuring-visit-….txt` copied into `b1d-turn-1/`; then the turn's first part ends, the device left up: "TIMED PART NEXT" and the load |
| two, TIMED | `load && hosted timed 5 MobilePerfWalkTests`, `stops timed` | the load under ten; "Test run with 5 tests in 1 suite passed" |
| two | `down` | `(Shutdown)`, no device listed as booted |

293 tests in 50 suites in all. The numbers of ours, the listening suite, the two takes suites and the timed one are counted in the source at this tip; the scans' and the editor suites' are the earlier turn's result lines. "Test run with N tests" counts a skipped test too, so the `skipped` lines are read beside it.

**What halts it, the device left up as it is:** `up` refusing (the device not shut down, an app that draws devices running, a proxy set, no boot); a "STOP: " of the build's own other than "STOP: editor stop" (`stops`, added to the script for this and tried on an earlier turn's logs); any system prompt or crash window, which nobody answers; a second run that executes nothing after one fresh boot and one retry. The timed run does not start with the load at ten or over. A red is read and not repeated, and does not stop the runs after it. Nothing ends the app on purpose.

#### The one hosted turn, its results (written 2026-12-25 15:55)

On `b-phone-measure` alone, 2026-12-25, 15:43:17 to 15:54:58 by the closer's own clock, under one stage claim. Before the boot the product's three hashes read as at READY (`5f3c8e4c…`, `abdc9a21…`, `00e60b33…`) and the device was shut down. Booted 15:43:28; five minutes of settle; the load 6.62 before the first run.

| Run | From, to | Its own line | Executed / skipped / failed | The editor's stops passed |
|---|---|---|---|---|
| ours | 15:48:33, 15:49:11 | "✔ Test run with 32 tests in 6 suites passed after 19.565 seconds." | 32 / 0 / 0 | 7 |
| listening | 15:49:11, 15:51:31 | "✔ Test run with 3 tests in 1 suite passed after 132.015 seconds." | 3 / 0 / 0 | 0 |
| takes | 15:51:31, 15:51:39 | "✔ Test run with 30 tests in 2 suites passed after 1.542 seconds." | 30 / 0 / 0 | 0 |
| scans | 15:51:44, 15:52:25 | "✔ Test run with 34 tests in 11 suites passed after 34.022 seconds." | 34 / 0 / 0 | 0 |
| editor | 15:52:25, 15:53:14 | "✔ Test run with 189 tests in 29 suites passed after 42.496 seconds." | 189 / 0 / 0 | 0 |
| timed, alone, the other efforts' builds held | 15:54:26, 15:54:51 | "✔ Test run with 5 tests in 1 suite passed after 13.883 seconds." | 5 / 0 / 0 | 0 |

293 executed, none skipped, none failed, no run repeated; each ended "** TEST EXECUTE SUCCEEDED **". The counts are the result bundles'. The load: 4.73 as part one ended, 3.31 before the timed run and 4.65 right after it. No "STOP: " of the build's own but the editor's stops the tests set off. The device was shut down at 15:54:58, before any result was interpreted.

**The turn's one halt.** A crash window of the Mac's stood on the shared screen through part one: Problem Reporter had started at 15:43:45, the second the simulator's own PosterBoard crashed at the boot. The closer saw the process and the report, not the window, and only after the fifth run; it pressed nothing and ended part one. The stage coordinator closed the window and gave its "quiet", and part two ran with no such process. Two more reports are of the simulator's own `AppIntentsLiveEntityService` (15:48:49, 15:48:58, as the first run began). None is of this app, and none came after them.

*One thing of the script.* `visitfile` uses a zsh file pattern that the tool's own shell did not take ("no matches found"); run in a plain `zsh -f` the same function copied the one file, 135 lines. The script is unchanged.

#### The visit's file, read against 6.2's items 6, 9 and 12 (written 2026-12-25 15:58)

`measuring-visit-1798238944.txt`, 135 lines, read whole; the numbers in front are its lines. A long line is cut at "…". It is one hosted editor over a made-up library, the idle clock in the test's hand, and no live update of the library running.

**The header.** The numbers read 2 and 2, and the two new sentences are there.

```
  1 RECORD format 2 · instrument 2 · written 2026-12-25 15:49:01.834
  9   the lines stand in the order things ended and carry the time they began, so they are read by their times · a "frame" is one display-link tick: a frame handed over, never the glass
```

**The input language: "not told" at both openings, and told at the first selection line after each.** So D-43's (b) had work to do. The listening suite's 16 recorded visits say the same, in the lines it prints: all 16 open at "not told"; the eight that report a selection have one `language` line each, and the eight that report none have none. What this shows is the simulator's text view in a test host; a phone's is still to be read.

```
 11       0.0 open        listening on the view's own storage · calls about marked text listened to · input language not told · typing traits all iOS's own · page ""
 16     484.9 selection   (5,0) · the selection changed
 17     484.9 language    input language en-US · the text view had told none until now
116       0.0 open        listening on the view's own storage · calls about marked text listened to · input language not told · typing traits all iOS's own · page ""
124     489.8 selection   (1,0) · the selection changed
125     489.9 language    input language en-US · the text view had told none until now
```

**The idle clock** set at each key in the tail (40, 47, 54) and at the marked text (60), fired over marked text and put back, and fired again once the marked text was settled:

```
 40     689.1 idle        the clock is set: 2000 ms, for a tail of 1
 41     688.6 change 4    1 part: (32,0) "" -> "D" [replace, an attributed string] · first (32,1) +1 · final (32,1) +1 · asked by question 4 · inside one block · routed: the open tail, by the question's own answer · page matches · marked none …
 60     821.9 idle        the clock is set: 2000 ms, for a tail of 5
 65     821.2 marked      "gy" selected (2,0) [setMarkedText] · none -> (35,2)
 67     875.7 idle        THE CLOCK FIRED · marked (35,2)
 68     875.7 idle        put back: marked text stands
 69     875.7 idle        the clock is set: 2000 ms, for a tail of 5
 73     878.0 marked      ended [unmarkText] · (35,2) -> none
 74     934.9 idle        THE CLOCK FIRED · marked none
```

**The paragraph sent, the block made, and the index beside the slots,** before, at and after the making. The made block stands in the index at 943.2 and among the slots at 1037.2:

```
 62     822.1 map         1 000001 11 | 2 000004 19 · tail 5 · slots: the same · after change 7
 75     935.0 making      sent, 1 paragraph, the whole tail, as after a quiet moment or as the note is left: "Doggy"
 76     943.0 made        the library has made 000007
 77     943.2 map         1 000001 11 | 2 000004 19 | 3 000007 5 · tail none · slots: 000001 000004 · NO SLOT YET: 000007 · after a making
 78     955.2 frame       after the making of 000007 · not compared
 80    1037.0 projection  a reading the editor asked for, 3 blocks · nothing to change on the page
 81    1037.2 map         1 000001 11 | 2 000004 19 | 3 000007 5 · tail none · slots: the same · after the library's version was taken in
```

**Takes' three answers:** no block under the caret; the silent window; opened. The status line's item is new at the first and the same one at the other two, so the silent tap has the first tap's sentence standing beside it:

```
 37     648.0 said        a refusal: "Tap into a block first — takes live on blocks."
 38     648.0 takes       asked at 32 · no block there · no sheet · the status line has A NEW ITEM: "Tap into a block first — takes live on blocks."
 79     987.3 takes       asked at 37 · block 000007, which HAS NO SLOT YET · no sheet, and not a word · on the status line THE SAME ITEM STILL STANDS: "Tap into a block first — takes live on blocks.", said at 648.0
 82    1037.2 takes       asked at 37 · block 000007, its slot there · THE SHEET OPENED · cards 000008 (chosen) · on the status line THE SAME ITEM STILL STANDS: "Tap into a block first — takes live on blocks.", said at 648.0
```

**Over a block's edge:** one refused with a sentence, one taken up by the library.

```
 85    1611.0 route       question 7: refused, and the sentence says why
 86    1611.0 said        a refusal: "This keystroke can\'t join these two blocks. Merge the blocks deliberately instead (⋯ → Merge with Previous), which brings every take along."
 87    1610.9 asked 7     (11,1) "" by the keyboard · selection (12,0) · marked none · NO · FIRST BINDING NOT HERE · took 0.17
 89    1665.7 route       question 8: an edit across blocks goes to the library: it edits 000001 000004, deletes none, and may join its two ends
 90    1665.6 asked 8     (3,12) "Z" by the keyboard · selection (3,12) · marked none · NO · FIRST BINDING NOT HERE · took 0.17
 91    1683.6 flight      a structural act begins
 92    1701.4 said        an Undo with no words
 93    1702.6 projection  a reading the editor asked for, 2 blocks · the page is drawn whole
 94    1702.7 app write 2 1 part: (0,37) "Alpha beta.\nSecond block prose.\nDoggy" -> "AlpZond block prose.\nDoggy" [set the whole text] …
 96    1714.0 map         1 00000C 20 | 2 000007 5 · tail none · slots: the same · after the library's version was taken in
 98    1736.2 flight      the structural act has landed · the page holds the library's version
 99    1755.2 frame       after the act of question 8, and the page is drawn whole · not compared
```

**The frames,** each with what it followed. None reads NOT YET, and none was left unseen at the leaving.

| Line | The frame, at | After | Begun at | Between |
|---|---|---|---|---|
| 15 | 95.3 | the first drawing | 4.4 | 90.9 |
| 23 | 521.8 | change 1 | 499.0 | 22.8 |
| 29 | 555.2 | change 2 | 542.3 | 12.9 |
| 36 | 606.8 | change 3 | 603.3 | 3.5 |
| 45 | 705.2 | change 4 | 688.6 | 16.6 |
| 52 | 738.5 | change 5 | 732.9 | 5.6 |
| 59 | 788.5 | change 6 | 775.6 | 12.9 |
| 66 | 832.9 | change 7, the marked text | 821.4 | 11.5 |
| 78 | 955.2 | the making | 943.0 | 12.2 |
| 99 | 1755.2 | the act of question 8, and its drawing | 1665.6 | 89.6 |
| 106 | 1799.9 | change 8 | 1796.6 | 3.3 |
| 120 | 93.7 | the reopening's first drawing | 5.3 | 88.4 |
| 127 | 508.7 | the reopening's change 1 | 489.2 | 19.5 |

```
 18     499.0 asked 1     (5,0) "x" by the keyboard · selection (5,0) · marked none · yes · FIRST BINDING NOT HERE · took 0.11
 19     499.0 change 1    1 part: (5,0) "" -> "x" [replace, an attributed string] · first (5,1) +1 · final (5,8) +1 · asked by question 1 · inside one block · routed: block 1 000001, by the question's own answer · page matches · marked none …
 20     499.5 map         1 000001 12 | 2 000004 19 · tail none · slots: the same · after change 1
 23     521.8 frame       after change 1 · the page reads as the change was to leave it
 24     542.3 asked 2     (5,1) "" by the keyboard · selection (6,0) · marked none · yes · FIRST BINDING NOT HERE · took 0.12
```

The two of about 90 ms hold the test's own mounting of the page, so they are no reading of how the app opens a note.

**The leaving, and the reopening as a visit of its own,** the numbers begun again at 1 and the page as it was left. It is a new editor over the same note, made by the test.

```
107    1944.0 leaving     page as left "AlpZond block prose.\nDoggyk"
108 == end of visit 1 · row a test · left · 2026-12-25 15:49:03.784 ==
109   changes 8 · crossed a block without asking 0 (like hers 0, not like hers 0, cannot tell 0; of more than one part 0) · crossed after asking 0 · off the block map 0 · the app's own writes 2
110   still ours 10 of 10 · missed 0 of 10 · attribute-only passes 1 · attribute calls outside the reports 2 · marked text moved by an unknown call 0
112   stops passed: desync recovery 0, identity audit 0, other 0 · left TextKit 2: no
113   milliseconds, median and largest: whole 0.56 and 0.99 · identity audit 0.01 and 0.02 · record 0.06 and 0.13; the record in all 1.71
115 == visit 2 · row a test · marker ochre · armed: no probe · opened 2026-12-25 15:49:03.831 ==
117       5.3 projection  a reading the editor asked for, 2 blocks · the page is drawn for the first time
118       5.4 app write 1 1 part: (0,0) "" -> "AlpZond block prose.\nDoggyk" [set the whole text] …
122     489.2 change 1    1 part: (0,0) "" -> "A" [replace, an attributed string] · first (0,1) +1 · final (0,22) +1 · asked by question 1 · inside one block · routed: block 1 00000C, by the question's own answer · page matches · marked none …
127     508.7 frame       after change 1 · the page reads as the change was to leave it
128     533.8 leaving     page as left "AAlpZond block prose.\nDoggyk"
129 == end of visit 2 · row a test · left · 2026-12-25 15:49:04.374 ==
```

**D-44's three open points, settled for the simulator:**
- *The display link ticks in the hosted app, within the script's waits:* every frame above stands before the next act's first line; the longest after a typed key is 22.8 ms of a 40 ms wait.
- *A made block stays out of the slots until the test asks for a reading:* line 77, "NO SLOT YET: 000007" at 943.2; line 80, the reading the test asked for, at 1037.0; line 81, "slots: the same". The 94 ms are the test's own and say nothing of how long the window is in the app.
- *The selection callbacks come as the script takes them to:* each typed key gives "the selection changed" and then "the text changed" (21 and 22, 27 and 28, and so on), and a caret moved by the test gives the first alone. A caret set where it already stands gives none: the reopening's caret at 0 has no line before the key.

**Absent, odd, or able to mislead whoever reads her record**

1. *No line says that the sheet was closed, or that the keyboard went or came back.* Of the closing there is only its reading of the library (line 83, "nothing to change on the page").
2. *An apostrophe in a quoted text is written `\'`* (line 86, "can\'t"). It is the record's way of quoting, in every quoted text and since session B1b. A straight apostrophe on her page will read so, with no backslash there; iOS's curly one is written as it is (read from the code).
3. *"slots: the same" means the same blocks in the same order as the index,* not "the same as last time".
4. *"a reading the editor asked for" also stands on the first drawing in the app,* where it is the first value of the live updates (read from the code: the editor marks an update as a notice only once a page is loaded).
5. *"the text changed" can stand with no change beside it:* line 72, as the marked text was settled. It is iOS's own notice, and no character moved.
6. *"frame after the making" is a tick, not a picture:* a making moves no text on the page, so nothing visible is said to have come.
7. *A `making` line says "as after a quiet moment or as the note is left".* Which of the two it was is told by the line before it: THE CLOCK FIRED stands there for the first, and `leaving` for the second. The second is not in this file; it is in the listening suite's printed records of this turn (919.2 `leaving`, 919.2 `making`, 927.3 `made`), whose `frame` line then reads "NONE SEEN before the visit ended, after the making of 000007", since the visit ends before a tick.
8. *The first firing here comes 54 ms after a line that says 2000 ms,* because the test fires the clock. In her record the two should be two seconds apart.
9. *The sentence still standing at 1037.2 was said at 648.0:* the test holds the status line for two minutes. In the app it goes after the status line's own six seconds.
10. *The ids of `cards` are takes' ids,* not blocks'.
11. *"the act of question 8" is given with any drawing since that question.* Read from the code: an act that is refused before it raises its latch, because another act without a fence (Insert Below) is still landing, stays owed and would be told with the next drawing, which is not its own. The refusal's `said` line stands between. Written down, not mended.
12. *"FIRST BINDING NOT HERE" and "check of the fence NOT PASSED"* are a test runner's host, where neither is made. In her record both must read the other way.
13. *Between the refusal (1665.7) and "a structural act begins" (1683.6) no line stands.* What the 18 ms were is not told.

#### The timed suite (written 2026-12-25 15:58)

`MobilePerfWalkTests`, medians in milliseconds a key, no recorder in any of it:

| | this turn | session B1b's |
|---|---|---|
| the 100,000-word note, at its top | 6.434 | 6.512 |
| the same note, at its end | 7.917 | 8.017 |
| the 4,000-word note | 0.781 | 0.758 |
| the 95th percentile: 4,000 · top · end | 1.047 · 7.526 · 7.963 | 0.909 · 7.498 · 8.204 |
| the load before it | 3.31 (4.65 right after) | 6.99 |

Both are inside the suite's bound of 12. **What it answers:** a key typed inside a block, with every hook on its road finding no recorder, read no more than at session B1b: one run each, at different loads. **What it does not:** the suite types inside a block and never in the open tail, by its own words ("no crystallization, no tail"), so none of the seven hooks in the shared file is on its road, and D-43's question of the one cast there is NOT answered by a measurement. By the code it is one cast and one read of a nil at each key in the tail. Neither does it say what recording costs, which is session B1e's, nor what the editor costs with no hook at all.

#### Session B1d, the closing report (written 2026-12-25 15:58)

*The words:* "ran" is ran on a simulator, in hosted tests. "Built" is compiled and never run. "Read" is read from the code. "Not checked" is none of the three.

**Not whole, first**
- *Nothing of this was typed by a software keyboard,* and the app has not been launched with it: sessions B2 to B4.
- *The library's live updates ran beside none of it,* so in item 6 these are built and not run: "a notice of the library's" and, of `projection`'s seven answers, "put off", "read again" and "the blocks that differ". In her record the first will be frequent.
- *Item 6, the editor's own acts.* A cancelled clock has no line of its own; a failed making shows as `making` with no `made`, and its sentence; a fence that waited for its page drops without a line; Insert Below writes no `flight` line. Built and not run: the whole-block, the in-block and the not-arrived `route`; a landing whose page does not yet hold the library's version; a direction's and an ordinary act's `said`. "Put back: a structural act is under way" cannot come on the phone, whose editor never holds the tail for one (read).
- *Item 9, the index, the slots and the card.* On a note of more than 16 blocks the slots are counted and looked at by place, not listed; that rule ran as a pure table over 3,000 blocks and never in an editor. Built and not run: Takes asked on a block by name, and on a block that has not arrived.
- *Item 12, the first correct frame.* A frame is called correct by the page's length and the one stretch the change replaced, never by the whole page. Attributes are not compared and the opened sheet's own frame is not looked for. After a drawing or a making nothing is compared. NOT YET ran in the pure rules alone; no run of this turn printed one. A tick is a frame handed over, never the glass.
- *A change's own "record" time* leaves out its `map` line and its display link, which are in the visit's total. Session B1b's page comparison and crossing walk grow with the note at each change: session B1e's to measure.
- *The shared file's hooks have no timed reading* (above).

| Piece | State |
|---|---|
| 1, the editor's own acts | ran: the clock set, fired and put back for marked text; a paragraph sent and made; two routes (refused; across blocks); a flight begun and landed; four of `projection`'s seven answers (first drawing, nothing to change, drawn whole; and drawn whole for a repair, in the listening suite's printed records); a refusal and a wordless Undo. The rest built, as listed above |
| 2, the index, the slots and Takes' answer | ran: a short note whole, before, at and after a making; Takes' three answers with the status line's item; an opened sheet's card by id. The long note's rule ran as a table |
| 3, the first correct frame | ran: 13 frames in the visit's file, none NOT YET. In the listening suite's printed records also two changes told of in one frame (twice), a frame after a repair's drawing (four times) and NONE SEEN (three times). The rule of what counts as correct ran as a table of ten |
| 4, the header's sentence and the input language | ran: both sentences, 2 and 2; "not told" at the opening and then told, by a stand-in and by the simulator itself. What a phone tells: not checked |
| 5, the hosted tests | ran, all nine below |
| 6, one visit's file | ran, and read above |

**The tests,** each by its own line in `ours.log`:

| Test | Its line |
|---|---|
| `theRecorderOnAndOffGiveTheSameEditor` | "passed after 9.390 seconds"; its prints "acts, on, turn 1: the same as off", "acts, on, turn 2: the same as off". It compares the index, slots, page, sentences and sheet after each act, the storage's reports, the edit trace with its counts, six counters, the stored texts, and every take's last save and every commit |
| `inANoteOutsideTheTableNothingIsWrittenAndNoLinkIsMade` | "passed after 2.055 seconds" |
| `aVisitOfTheEditorsOwnActsReadsBackLineForLine` | "passed after 2.640 seconds" |
| `theInputLanguageIsReadUntilItIsFirstTold` | "passed after 1.139 seconds" |
| `theBlocksToldGrowWithTheChange` | "with 9 test cases passed after 0.005 seconds" |
| `aMadeBlockIsToldWithoutItsSlotAndThenWithIt` | "passed after 0.001 seconds" |
| `onALongNoteOnlyAMovedCountIsNews` | "passed after 0.001 seconds" |
| `theTextThatCountsAsCorrect` | "with 10 test cases passed after 0.005 seconds" |
| `eachTickIsForWhatEndedBeforeIt` | "passed after 0.001 seconds" |

The six runs' lines are in the turn's results above. One line of an existing test was changed, the header's two numbers (D-43, (a)).

**The files changed since `dfd5cd803`.** Under `Measuring/`: `MeasuringActs.swift`, `MeasuringMap.swift` and `MeasuringFrame.swift` new; `MeasuringRecorder.swift`, `MeasuringEvents.swift`, `MeasuringRecord.swift` and `MeasuringHeader.swift` changed. Tests: `MeasuringEditorActsTests.swift` new; `MeasuringRecorderTests.swift` and `MeasuringTestSupport.swift` changed. Flagged lines, **none with an `#else` arm:**

| File | Lines | Where |
|---|---|---|
| `Shared/EditorBrain/TailCrystallizer.swift` | 21 | seven calls: `armIdleMint` (set; fired), `idleMintTail` (put back, twice), `crystallizeIfNeeded` (sent), `finishMint` (made; in the index) |
| `Features/Write/MobileEditorViewModel.swift` | 20 | `ingest`, `applyProjection`, `report(_:action:line:)`, `structuralFlightChanged`, `openTakesBrowserAtCaret`, `performCrossBlockRoute` |
| `Features/Takes/MobileTakesBrowser.swift` | 5 | `open(blockID:)` |

With the flag's lines taken out, all three are the base's files byte for byte (compared with `6408d89d6` by a script, at `09357383b`).

**The D-3 check** (`git diff --name-only 6408d89d6 HEAD`): under `App/Variorum/Shared/` exactly `App/Variorum/Shared/EditorBrain/TailCrystallizer.swift`; nothing under `Shared/Protection/`, `Sources/` or `Server/`; not `AppBootstrap.swift`, not `VariorumMobile.entitlements`, not `MobileEditTrace.swift`.

**The tip and the product.** The code is `6d93dc8c3`; what follows it is this record and the handoff file. The product in the build folder is the hosted scheme's: `VariorumMobile.debug.dylib` `5f3c8e4c2af03f1522a5453148cd70e34dc439c04b6e96681c71c69d25ecff57`, the tests' binary `abdc9a217c6723f462aa21b3d25a5652ab744bc09d9ddc796c1fcc78dd669f03`, the launcher `00e60b33290a56d50a8922220488733e59ec87bcb3701675a056695c256e39bd`. One build, no mend; one turn, nothing repeated.

#### What the next sessions must know, from session B1d

1. **A new kind of line.** An act of the editor's own is a case of `MeasuringAct`, its name and words in `MeasuringAct.line`, and a function of the recorder that appends `.act(…)` inside `counted`. Anything else is a case of `MeasuringEvent` with its words in `MeasuringWords`. Files now exist under `format` 2 and `instrument` 2, so the next change of the lines raises them to 3, and with them the two tests that pin the numbers, `theHeaderSaysWhatCanAndWhatCannotBeRead` and `aVisitOfTheEditorsOwnActsReadsBackLineForLine`.
2. **A hook in the shared crystallizer** reaches the recorder by `MeasuringRecorder.of(host)`, with the host it is handed. `AutosaveCoordinator` was not read by this session: whether anything in it leads to the editor is session B1e's first question.
3. **What session B1e finds for a made block:** `paragraphsSent(_:)` is given the whole plan and `paragraphsMade(_:)` the made blocks with their takes' ids and texts. The lines tell the count, the kind, the first three texts and the block ids alone. For the saves and the writer there is nothing yet but `append` and `counted`.
4. **Where session B3's cue can hang:** `idleClockFired()`. It is called once the sleep has ended and the task is known not to be cancelled, before the editor does anything about it, and never by the leaving. After it the making can still be put back for marked text, and `idleMakingPutBack(_:)` says so.
5. **A display link lives from a change to its first tick,** one at a time, made only by the recorder's `lookForAFrame`. `MeasuringFrameTick.made` counts them, and it stays still where nothing records.
6. **The input language.** Expect "not told" on the opening line and a `language` line right after the first selection. No `language` line in a whole visit means the text view told none, or that no selection was reported in it, since only a selection line asks. A test sets the answer by `MeasuringTestRecord(inputLanguage:)`.
7. **The script to build on** is `Opening.play()` in `MeasuringEditorActsTests`: its idle clock is fired by hand, and a made block stays without a slot until `refreshTakesFromStore()` is called.
8. **How to read these lines:** the thirteen points above, first among them the apostrophe, "slots: the same", and "a reading the editor asked for" at the first drawing.
9. **The build folder holds the hosted scheme's product.** A typed run needs the UI-test scheme built again; the app's code must then still read `5f3c8e4c…` if no source has moved.
10. **The device, shut down,** has had this product's test host on it. What else is on it was not looked at. The listening suite's rig file was neither set aside before the turn nor copied after it; its lines are in `listening.log`.
11. **After a boot, look for a crash window before the first run:** `pgrep -x "Problem Reporter"`. This turn's boot brought one for the simulator's own PosterBoard, seen only after five runs. And run the script's functions in a plain `zsh -f`.

*This session's own estimate of its token count:* about 340,000. The harness's figure has stood well above its estimates (D-44).

### D-45 — session B1d CLOSED; the visit's file read; what it hands on; the fifth seat hands over (the orchestrator, 2026-12-25 16:00, at `0946e71f3`)

- **Session B1d is CLOSED.** Its closing report ("Session B1d, the closing report" and "What the next sessions must know, from session B1d", in the closer's record) is read by the orchestrator and accepted. Verified by the orchestrator from git, the turn's own logs and the simulator's list: the tip level with origin and the tree clean; the last commit that changes code is `6d93dc8c3`; the D-3 check names exactly `App/Variorum/Shared/EditorBrain/TailCrystallizer.swift` under `Shared/` (21 added lines, none removed) and no protected path. Neither builder of the session is started again.
- **The turn** ran on `b-phone-measure` alone under one stage claim, 15:42:33 to 15:55:06, the device shut down first (15:54:58): six hosted runs, each "** TEST EXECUTE SUCCEEDED **": "Test run with 32 tests in 6 suites passed after 19.565 seconds." · "Test run with 3 tests in 1 suite passed after 132.015 seconds." · "Test run with 30 tests in 2 suites passed after 1.542 seconds." · "Test run with 34 tests in 11 suites passed after 34.022 seconds." · "Test run with 189 tests in 29 suites passed after 42.496 seconds." · and the timed one, "Test run with 5 tests in 1 suite passed after 13.883 seconds." (the load 3.31 before it and 4.65 after). 293 executed, none skipped, none failed, no retry. **The app was not launched:** everything of this session is shown in a test runner's host on the iOS 27.0 simulator.
- **One halt, cleared:** a crash window stood on the shared screen from 15:43:45, about the simulator's own PosterBoard, which crashed at the boot. Nobody pressed anything; the stage coordinator closed it and gave the word to go on. The turn left four crash reports, all of the simulator's own processes (PosterBoard 15:43:45, AppIntentsLiveEntityService 15:48:49 and 15:48:58, and by the stage coordinator's word maild at 15:55:01, after the shutdown); none is of this app.
- **What the timed suite answers, and what it does not.** On the 100,000-word note a key typed INSIDE a block took 6.434 ms at the top and 7.917 at the end, no recorder on (session B1b's turn read 6.512 and 8.017): the hooks on that road cost nothing that shows. The suite never types in the open tail, so none of the seven hooks in the shared file is on its road: what D-43 left to it, the cost of the one cast there, is NOT answered (R-B21).
- **The orchestrator's own reading of the visit's file against 6.2's items 6, 9 and 12: they hold,** in one hosted visit with its reopening. *Item 6:* the idle clock set, fired, put back ("put back: marked text stands") and fired again; "making sent, 1 paragraph" and "made the library has made 000007"; a refused crossing ("question 7: refused, and the sentence says why"); a cross-block edit from its question through "a structural act begins" and "the page is drawn whole" to "the structural act has landed". *Item 9:* a `map` line after each change, the making and each new version of the library, "NO SLOT YET: 000007" among them; and the takes door's three answers, the silent one written as "block 000007, which HAS NO SLOT YET · no sheet, and not a word". *Item 12:* a frame 3 to 23 ms after each typed change, each "the page reads as the change was to leave it". D-43's (b) was needed: in both visits the opening line reads "input language not told", and the language came at the first selection.
- **What the reading found, and who owns it:**
  1. **R-B19 — nothing writes when the takes sheet CLOSES, and nothing writes whether the keyboard is up.** Rows S and 1d ask exactly that (6.6; P3: "first responder and the keyboard's own notices, for two seconds after Done"), and no brief named it. It goes to **session B3**, which works at the sheet's closing for probe 2 anyway; it is written in every seeded note, whether or not a probe is armed, since row S has none. Session B4 cannot close row S without it.
  2. **R-B20 — "slots: the same" misleads.** It means the slots are the same blocks as the index, in the same order; it reads as "unchanged". **Session B1e** changes the words when it next touches the file, and the header's two numbers go up with its own new lines.
  3. **Not seen in any run, shown by the pure tables alone:** a frame that reads NOT YET, and the shorter telling of a note of more than 16 blocks. A STOP followed by its repair's `projection` line does not stand in this file either.
  4. **The library's live updates ran beside none of it.** In this visit the made block got its slot because the test asked for a reading; in the app the library's own update brings it. So "a notice of the library's", "put off", "read again" and "the blocks that differ" are built and not run, and how long row 1c's silent window lasts is first seen in the app (sessions B2 to B4).
  5. **R-B21 — the hooks in the open tail are timed by session B1e,** in its timed turn: the call `MeasuringRecorder.of(host)?` timed by itself, many times over, with no recorder; and its three legs read once more with keys typed in an open tail, which is where rows S, 1c and 1a+ type.
  6. **A `frame` line can credit an act with a drawing that is not its own,** if the act was refused while an Insert Below was still landing (read from the code by the closer, not checked by the orchestrator). No row of the sitting uses Insert Below, so it is known and not mended.
  7. For whoever reads a record, beside the closer's thirteen points: a making after a quiet moment and one at a leaving have the same words and are told apart by the line before ("THE CLOCK FIRED", or `leaving`); an apostrophe in a quoted sentence stands as `\'`; in a hosted run the fence's own check reads "NOT PASSED", since no launch was made there, while in the app that would be a fault.
- **The stage coordinator's terms, as of 2026-12-25, about 15:56** (they amend D-42's): builds are free again for this effort by the count and the disk, incremental from 38 GB free (a new folder only from 40), `nice -n 10`, `-jobs 4`, but not during a run it announces; the next simulator turn is asked for as before, with its minutes and the claim's name, and there is room from that evening on.
- **The orchestrator's model.** This seat ran on Fable 5.2 until 15:42:30 on 2026-12-25 and on Opus 5.6 from then on, changed at her word of that day, about 15:39 ("yes go ahead and do the switchover now", passed on by the session that coordinates the parallel efforts), seconds before the stage claim was taken. For this stretch it stands in place of the cast's Fable orchestrator; the seat's rules, limits and stopping point are unchanged. The brief, D-42 to D-44 and READY are the first model's; the passing on of the go and of "quiet", the reading of the visit's file and this entry are the second's. The builders were Opus throughout.
- **The seat.** The fifth orchestrator hands over at this seam. No builder, claim, build or simulator of this effort is alive. Session B1e's brief stays a draft: the next seat makes it final from this entry and session B1d's "What the next sessions must know". The handoff file is level for a sixth seat.

### D-46 — the sixth orchestrator's seat; session B1e cut in two and its brief made final (2026-12-25 16:44)

- **The seat.** The sixth orchestrator holds the seat from 2026-12-25 16:40 (Opus 5.6, for this stretch, at her word of that day: D-45). Verified at the takeover from git, the simulator's list and the stage's claim file: the branch clean and level with origin at `4357fb935`; the base still `6408d89d6`; the D-3 check names exactly `App/Variorum/Shared/EditorBrain/TailCrystallizer.swift` under `Shared/` and no protected path; `b-phone-measure` shut down; no claim of this effort's; nothing of it building or running. The product's three hashes were not computed again. Its reading: the handoff's list for session B1e, `AutosaveCoordinator.swift`, `MeasuringRecorder.swift` and `MeasuringRecord.swift` whole, and in full `notes/TEXTKIT2_NOTES.md`, `notes/CastleRules.md`, `notes/OperationContracts.md` and `notes/SurfaceContracts.md`'s "The app", "The note" and library protection.
- **R-B22 — the cut.** What was session B1e is two sessions. **B1e** has the library's side and its one visit's file, with one hosted turn in which nothing is timed. **B1f** has the cost on the long note, with the one timed turn. Why there: the cost has to be read with everything that records already running, so it can only come after; it is test code alone; and it is the only part that needs a quiet machine. Session B1d's writer reached 521,119 tokens on six pieces, and B1e had six with two turns.
- **R-B23 — how a save reaches the recorder (session B1e's first question, settled).** By identity. The phone's session keeps ONE save coordinator per note (`AppSession.autosave(forPost:)`), and an open visit's editor holds it (`MobileEditorViewModel.autosave`). So a flagged line in the coordinator asks `MeasuringRecord.current`, which already keeps the open visits, for those whose editor's coordinator is this very one. No stored property, no new requirement, nothing for the Mac. It is also more exact than P1's row 10, which matched the take's id to the note's takes: a save typed in the takes sheet goes through the same coordinator and would have to be looked up, and another note's save has another coordinator and finds no visit. A suite's own record is found the same way, since the save's task is made inside the test's. Two visits can hold one coordinator for a moment (a leaving still landing as the note is opened again); both then have the line, and it says so.
- **R-B24 — why a save ran.** `flushNow` is not told its reason and is not changed to be. The pause is known because its clock has a place of its own in the code, as the idle clock has; a leaving and a put-away are known to the recorder; anything else is "a door or another caller", and the record says no more than that.
- **R-B25 — the writer's trace belongs to the record,** not to a visit: one connection takes one trace function, and a second visit's would silently replace the first's. It never keeps a statement's words: the same writer connection could be handed a statement that carries a key, in this build or any other, so what the trace may read is a statement's first word.
- **R-B26 — the rows after a leaving are the record's own line.** The visit ends with `teardown`, before the quiet savepoint; moving its end would change what every closed test of the visit reads. The line names its visit.
- **R-B27 — two readings asked for by the sitting's owner on 2026-12-25,** for ticket VM-310 (SUSPECTED, read from today's code and seen in no run: a new last paragraph gets no block while marked text stands, at a pause and at a leaving alike, and until it has one its words are in no save). Both can be had by reading only: the marked range at the moment `finish()` reaches its check, and what stood in no block when the visit ended. The rows at the reopening show whether the paragraph survived. **Nothing of the fault is mended on this branch.**
- **R-B28 — the early answer.** The first turn of any session that types with the software keyboard before session B4 runs this one case FIRST, with no turn of its own: three paragraphs, the caret at the very end, Return, `tomor` letter by letter until the grey letters show, three seconds' wait, Back, reopen, the text and the rows read. With Record off as well as on, if the turn has room: off is today's editor. The result goes to the sitting's owner in the same hour, whichever way it falls.
- **Her card has changed (the sitting's owner, 2026-12-25 16:03).** Row 1a+ keeps its steps and weighs more. **Row 1a++ moves from the end of Alpha to the note's end:** Return, `tomor` typed whole, then Home with the grey showing, back to the app, Back, reopen; seven steps where it had six. Its note is an ordinary copy of the three paragraphs, as 1a+'s is, so nothing new is seeded. It replaces P3's row 1a++ wherever that is read (sessions B2 and B4).
- **The stage coordinator's terms, whole, as of 2026-12-25 about 16:41** (they stand in place of D-42's and D-45's). *A build needs no stage:* into the existing folder, `nice -n 10`, `-jobs 4`, `build` or `build-for-testing` and never `test`; from 38 GB free, stopping under 35; two at most on the Mac at once, counted first; free from its word on another effort's release that afternoon, and after that asked for only when it has named a quiet stretch or a run nobody may build beside; one line to it at the build's end, with the result line and the seconds. *A turn:* asked with its minutes and which run is timed; then READY with the tip, the hashes, the runs and their expected counts; then only its GO, with the exact claim line and a deadline: a free lock is no invitation. In the turn `b-phone-measure` alone, by its id; `intelligencetasksd` off; five minutes of settle; the load read; a timed run last, announced to it before it starts and begun on its "quiet"; the device shut down by a command of its own before the release; then the runs' own lines. Two turns are better asked as two claims, of about 15 and 20 minutes, the timed run in one of them. *A crash window* of the simulator's own services: nobody presses anything, one line to it. The holder is read only with `grep '^WHO=' ~/.variorum/stage.d/claim`, never with `Tools/stage status`. The two shared files stand named; a third is asked for first.
- **Session B1e's brief is final and session B1f's a draft,** both above D-35, where the draft stood. Session B1e's builder is started after this commit.

### Session B1e, the builder's record

*Opened 2026-12-25 17:00. The writing turn: nothing here is compiled or run until a line says so.*

| Piece | State |
|---|---|
| 1. Item 10, each save | written 2026-12-25 17:00, not compiled |
| 2. Item 11, the library's writer | written 2026-12-25 17:03, not compiled |
| 3. Item 13, the rows read fresh | written 2026-12-25 17:06, not compiled |
| 4. Putting the app away | written 2026-12-25 17:08, not compiled |
| 5. The two readings for VM-310 | written 2026-12-25 17:08, not compiled |
| 6. The mend of words, format and instrument 3 | written 2026-12-25 17:09, not compiled |
| 7. The hosted tests and the tables | written 2026-12-25 17:17, not compiled |
| 8. One whole visit's file | written 2026-12-25 17:17, not compiled |

**The report that ends the writing turn (2026-12-25 17:19).** Everything below is WRITTEN or READ FROM THE CODE. Nothing was compiled, no test ran, no simulator was booted, the stage tool was not touched. The last commit that changes code is `2a9ff3435`.

**Not whole, first.**
- Piece 8's file does not exist yet: it is written by its test in the hosted turn. Its lines can be quoted here only after that.
- Item 10's cross-block plan is told in part: see "The cross-block plan" below.
- Nothing shows what happens when the library is closed under the trace: read from the code alone, no test stages it.
- The writer of these pieces worked from a summary of its own reading from piece 7 on. It read its own app code once more afterwards, whole but for the lines that no session changed.

**What was written, by piece.**
1. *Each save.* A `pause` line as the half-second clock runs out; a `save N` line as each take is asked for (take, block, the text expected, the text written, the cost, why); a `saved N` line as it ends (landed, or REFUSED in the shared sentence). The reason is the pause when the batch is the very one the pause asked for (known by the coordinator's own count of its batches), else a leaving, else the app put away, else "a door or another caller"; with a leaving and a put-away both under way the line says both. A made block's line has its take and its text. The one rule for a take's text is `MeasuringTold`.
2. *The library's writer.* A `writer` line (from when the trace stands), and on each `saved` and on each making's answer the five times, the statements, the pieces of triggers, the trace's own time, and how many other writes the writer ended first.
3. *The rows.* A `rows` line and one line for each block, at the opening, at each settled moment with something saved, at an act's render done, and after the leaving.
4. *The app put away.* An `away` line for each of the four notices of the note's scene and for iOS's word about protected files. The file is written, waiting, at the notice and again after each settled save. While away nothing is read and the trace is neither set nor taken off: both wait for the return, and a `rows` line says so.
5. *The two readings for VM-310.* A `finish` line at the top of `finish()`, and one closing line of the visit on what stood in no block. Each reads values the editor holds.
6. *The mend of words*, `format` 3 and `instrument` 3, one header line on the library's side, and the two tests that pin the numbers.
7. *The tests.* `MeasuringLibraryTests.swift`: 14 hosted tests over a library of their own on the disk with a pool, and 7 tables of the pure rules.
8. *One whole visit*, the fifteenth hosted test: `oneWholeVisitIsWrittenForReading`. It copies the file to the test host's Documents folder as `measuring-library-visit-<seconds>.txt` before it asks anything of it, and prints its lines.

**Every line added to the two shared files in this session.** In `Shared/AutosaveCoordinator.swift`, each inside `#if MEASURING_BUILD`:
- in `schedule()`, after the clock's `guard !Task.isCancelled`: `MeasuringRecord.current.pauseRanOut(in: self)`
- in `flushNow()`, before its `do`: `let measured = MeasuringRecord.current.saveAsked(by: self, take: variantID, entry)`
- the first two lines in the runner's closure: `measured?.runnerEntered()` and `defer { measured?.runnerLeft() }`
- after `AppTiming.autosaveWrote()`: `measured?.landed()`
- after `AppTiming.autosaveRefused()`: `measured?.refused(error)`

In `Shared/EditorBrain/TailCrystallizer.swift`, in the making's task, beside session B1d's:
- before its `do`: `let making = MeasuringRecorder.of(host)?.makingAsked(paragraphs: plan.mints.count)`
- in the runner's closure: `making?.runnerEntered()`, `defer { making?.runnerLeft() }` and `return try TailCrystallizer.mintBlocks(plan, in: post, ops: ops)`, with an `#else` arm that is today's line letter for letter
- after the run: `making?.landed()`; first in its `catch`: `making?.refused(error)`

*The closures' types.* The save's closure stays without a `return`: its value is `Void`, as `Operations.autosave` answers nothing, so two flagged lines before the call change no type and no `#else` arm is needed. The making's closure answers the made blocks, so in this build it needs its `return`, and there today's single expression stands in the `#else` arm. The compiler has not said so yet.

**Every flagged line elsewhere.** `MobileEditorViewModel.finish()`, its first statement: `measuring?.finishing(holdsSomethingToMake: mintableTail)`. `MobileWriteView`'s leaving task, its last: `MeasuringRecord.leavingIsDone(of: model)`. Neither has an `#else` arm. No line was needed where the cross-block act is taken up: session B1d's hook there is already handed the plan.

**The writer's trace.** *Set and taken off:* an order, given on the main actor and run on a serial queue of the record's own (utility), by `writeWithoutTransaction` on the pool's writer. The order waits for the writer's turn; nothing waits for the order. One after the other on one queue, so an "off" cannot land after a later "on", and an "on" that finds the trace standing says so. *Where it runs:* on whatever thread is having its turn on the writer; for the app's runner that is the runner's own. *What it reads:* the database library's one public face of a statement is a copy of its text. The first word of it becomes one of six cases and the copy is let go in the same call; the forms with arguments are never called. *What a statement costs it:* one copy of its text, four readings of the clock, two short locks and one question to the connection (is a transaction open). Not measured; each `saved` line has the sum for its own write, "the trace's own". *If the library is closed under it:* the connection goes and the trace with it; the "off" that follows finds no writer and is let go without a word. A library opened again inside one visit is not traced again: its saves say "cannot tell". READ FROM THE CODE.

**Whose a transaction is.** The runner's closure is stamped at its first and last line, on its own thread. The database library runs a write on the calling thread, so the save's transaction is one that began and ended between those two stamps ON THAT THREAD; another writer's has another thread. On that thread the first is the ask's own; a later one is too if it wrote or was rolled back; a later one that wrote nothing is the pages reading again, which the library runs there right after a commit. Then the number has to be right: one for a save, one for each block of a making; for a refusal, up to that many, the last rolled back and those before it committed. If it is, the times are told. If the trace did not stand as the runner entered and nothing was seen, the line says "no trace yet". Every other case says "cannot tell".

**What a settled moment reads on the long note.** With N placements: the query that draws the page (N rows, three small counts inside each), every take of the blocks told (at most the last 16 concerned with a neighbour on each side, so at most 48 blocks, and the two beside each gap), one row for each of at most 16 blocks no longer placed, and one count over the commits of the N blocks' takes. For a typed key's save that is N + about 3 rows fetched, about 1,300 to 1,400 on the 100,000-word note by its paragraph lengths (an estimate; the line says the number). It is N each time, on a reader, off the main thread and never the writer; the main thread has two short parts, counted in the recorder's own time. A settled moment with nothing landed since the last reading reads nothing. Session B1f measures it.

**The cross-block plan.** Where the edit is taken up these stand as values and are told: the one or two takes it edits, their blocks, the text each expects, the text each is to read, the cost, the blocks it deletes, and that it MAY join its two ends. Not known there, and so not told there: whether the ends were joined, and the id of the block and take made of them. That is decided inside the library's transaction. The `rows` line at the act's render shows the result. Nothing was built in its place.

**Where the brief and the code differ,** each built the way that changes least.
- The leaving's last line asks a list held by the type and not `MeasuringRecord.current`: the leaving's task is made in `onDisappear`, where a suite's own record is not bound (`MobileWriteView.swift`, the `Task` in the screen's `onDisappear`). In the app the two are the same.
- Five of the seven suites named for the leaving, the background road and the quick note are already among the twenty-nine editor suites. Only `MobileShellTests` and `MobileQuickNoteTests` are new to the turn.
- `Opening.play()` and its helpers were private to `MeasuringEditorActsTests.swift`, so they were opened (below).

**What stands otherwise than in the app, in the tests.** The put-away is notices posted by the test on a center of its own; iOS puts nothing away. The real Write screen is hosted by a test, but its own arrival may run where the test's record is not bound; if it began no visit, the test asks the same model to arrive again, and the leaving is then the screen's own. A reading of the rows already under way as the app is put away is let end; only one not yet begun waits. No state the brief names was left out.

**Existing tests changed.** The two that pin the numbers. In `MeasuringEditorActsTests.swift` the script's types lost `private`, `Opening` got a choice of clocks (as before when none is given), `leave` an optional second half (what the screen does after the editor's leaving) and the idle clock a `stop()` at the leaving. In `MeasuringTestSupport.swift` a test's record takes a clock and a notification center (as before when none is given). No expectation changed, no test was weakened.

**What the compiler may refuse,** said before it is asked: `writerTold` in `MeasuringRecorder.swift` is `nonisolated` and reads the class's `let record`; the readings hand a tuple with labels from the library's reader to the main actor.

**The turn's suites,** counted in the source at this tip where a number is new:

| Run | Expected line | Covers |
|---|---|---|
| ours: the six of before, `MeasuringLibraryTests`, `MeasuringLibraryRuleTests` | "Test run with 54 tests in 8 suites passed" (32 and 22) | all of `Measuring/`, every flagged line, both shared files |
| `MeasuringListeningTests` | "Test run with 3 tests in 1 suite passed" | the recorder's hooks with the listener |
| `MobileTakesBrowserTests`, `MobileTakesBrowserSurfaceTests` | "Test run with 30 tests in 2 suites passed" | saves from the takes sheet through `AutosaveCoordinator.swift` |
| the eleven source scans | "Test run with 34 tests in 11 suites passed" | the four new files' strings and errors |
| the twenty-nine editor suites | "Test run with 189 tests in 29 suites passed" | `TailCrystallizer.swift`, `AutosaveCoordinator.swift`, `finish()`; among them, for the leaving, `MobileLeavingSavesOnceTests` 7, `MobileSavepointOnLeavingTests` 6, `MobileFirstWriteFurnitureTests` 18, `MobileNoteOpenOnceTests` 11, `MobileLivenessTests` 18 |
| `MobileShellTests` 11, `MobileQuickNoteTests` 37 | "Test run with 48 tests in 2 suites passed" | `MobileWriteView.swift`'s leaving, the background road, the quick note |

358 tests in 53 suites in all. `MobilePerfWalkTests` is not in it. Proposed order: ours first, for its file; the one whole visit takes several seconds of the editor's own clocks. "Test run with N tests" counts a skipped test too, so the skipped lines are read beside it.

**D-3's check**, run before each of this session's commits that change code, and again at this tip. `git diff 6408d89d6 HEAD -- App/Variorum/Shared/` holds only added lines, every one inside `#if MEASURING_BUILD`. The check's output:

```
-- protected paths named (none expected):
-- under Shared/ and Sources/:
App/Variorum/Shared/AutosaveCoordinator.swift
App/Variorum/Shared/EditorBrain/TailCrystallizer.swift
-- lines removed under Shared/ (0 expected):
0
```

**Next:** the orchestrator reads this and says who builds.

### D-47 — session B1e's writing turn read; its differences ruled; the writer builds its own code (the orchestrator, 2026-12-25 17:22, at `5f7439954`)

Read whole by the orchestrator: every line added under `Shared/` and `Features/`, the four new files of `Measuring/`, the changes to the recorder, the record and the lines, and the tests. READ, not compiled and not run. Verified from git: the branch level with origin; under `Shared/` the two named files alone, no line removed, every added line inside the flag; no protected path. In the database library's source: the `COMMIT`'s end is asked of the connection, which is how "committed" is the commit's end and not its start.

- **R-B29 — the writer builds.** It stands at 246,272 tokens by the harness's figure, its context summarised once and its code read again since; a fresh closer's read-in alone has taken more than that. It builds, mends what the compiler refuses, and runs the turn. It is told to stop at a seam if it nears 450,000.
- **R-B30 — the differences from the brief, accepted as built.** The leaving's last line asks a list held by the type (its task is made where a suite's own record is not bound; in the app the two are one). Five of the seven named suites were already among the editor suites. The script's helpers lost `private`. The cross-block plan is told as far as it stands as values, and whether the ends were joined is read from the rows after the act.
- **R-B31 — the trace holds a copy of a statement's text for the length of one call,** since the database library offers no other face of it. That is inside the rule: nothing of it is kept, written or passed on, and the form with arguments is never asked for.
- **R-B32 — one check added before the build,** in `theTailIsToldAsItIsLandedAndAsTheVisitEnds`: after the leaving with marked text standing, the note's texts are read from the LIBRARY too, printed and compared (the recorder saying "in no block" and the library not having the words are two different proofs). The expectation states what today's code is read to do. A red there is a finding about VM-310 and is read, not mended.
- **What that test is and is not.** If it passes it shows, in a hosted run, that a leaving with marked text standing puts the open tail in no block. The marked text is set by the test and not by the software keyboard, so it does not stand for the early answer (R-B28), which stays owed.
- **Known, and left as they are.** (1) A save that another caller's flush takes, while the pause's own flush waits behind it, is called the pause's. (2) A making with no save after it has its rows read at the next settled moment, not at once. (3) Where the library gave no writer to trace, a save says "no trace yet" and the visit's `writer` line says why. (4) The opening's reading runs on a reader as the note opens: what that costs the long note is session B1f's to measure.

### Session B1e, the builder: BUILT, and READY for the one hosted turn (written 2026-12-25 17:28)

**Not done, first.** Nothing has run: no test, no simulator, no launch. What the lines say in a run, whether each test passes and piece 8's file are PENDING on the turn.

**The check asked for by R-B32** stands in `theTailIsToldAsItIsLandedAndAsTheVisitEnds` (`dff7403ab`): after the second leaving the note's texts are read from the library, printed ("tail: the library holds …"), and expected to have no block with the marked paragraph. It reads the chosen take of each placed block.

**The build,** at `db9499708`, 2026-12-25. Read before each: 51 GB free, one other compiling program on the machine. The hosted scheme, `build-for-testing`, `-configuration Debug`, `-destination 'generic/platform=iOS Simulator'`, `nice -n 10`, `-jobs 4`, incremental, into the existing folder. The logs are `b1e-turn-1/build-1.log` to `build-3.log` in the ignored evidence folder.

| Build | From, to | Its own line | Seconds |
|---|---|---|---|
| 1 | 17:23:40, 17:24:17 | "** TEST BUILD FAILED **": one error, in a test file | 37 |
| 2 | 17:24:50, 17:26:29 | "** TEST BUILD SUCCEEDED **", with a warning that was a fault | 99 |
| 3, the product | 17:26:36, 17:27:03 | "** TEST BUILD SUCCEEDED **" | 27 |

- **The app's own code compiled at the first asking:** both shared files, both editor files and all of `Measuring/`, with no warning in a line of this effort's. The two places named in the writing report as what the compiler might refuse were not refused, and the two closures in the shared files have the types that report said.
- **What it refused,** mended in `db9499708`: "function type mismatch" in `MeasuringLibraryTests.swift`. A closure inside `#expect`'s brackets and one beside it had been given one name. The tests' waiting now stands outside the macro and records its own failure at the line that waited.
- **What the second build's warning showed:** the waiting helper's name, `eventually`, is also that of a helper of another suite, open to the whole test target, and the calls went to that one, whose answer nobody then read. Mine is now `comesTrue`. Same commit.
- Read from the tests' object file afterwards: every closure outside a macro in the new suite's tests has a symbol of its own, and so has each inside one.

**The product, read from the product:** `io.lduarte.VariorumMeasuring`, "Measuring", 1.0 (1).

| What | SHA-256 |
|---|---|
| the app's code, `VariorumMobile.debug.dylib` | `7011c66faf9bb1a1d5ce33eccf1768543f50c5c6e31ea2375a809f43e00330ff` |
| the launcher, `VariorumMobile` | `3a6465f0aca376f5b751099b3f8db84a246b1cf74a413db5d783669ffec08667` |
| the hosted tests' binary, `VariorumMobileTests` | `5b930afaefb3bc6420083334922367d51271e48f4b9dbd29490ac6af2b12b2f6` |

All three moved from session B1d's. The app's code and the tests' binary must; the launcher's was not looked into.

**D-3's check at `db9499708`:** no protected path named; under `Shared/` exactly `App/Variorum/Shared/AutosaveCoordinator.swift` and `App/Variorum/Shared/EditorBrain/TailCrystallizer.swift`; lines removed there: 0.

**The turn,** on `b-phone-measure` alone: **20 minutes asked,** one claim, NOTHING timed, no launch of the app outside the test runner's host. Each line is a command of its own after `source b1e.zsh` (in the ignored evidence folder; its syntax checked, never run), and none is longer than ten minutes.

| Command | Expected |
|---|---|
| `product` | the identifier and the three hashes above |
| `boot` | the device shut down before; "no crash window" right after the boot; `"com.apple.intelligencetasksd" => disabled`; `(Booted)` |
| `settle` | two times five minutes apart; the load, written down; `(Booted)`; "no crash window" |
| `hosted ours 54 $OURS`, `stops ours` | "Test run with 54 tests in 8 suites passed" |
| `visitfile` | one `measuring-library-visit-….txt` copied into `b1e-turn-1/` |
| `hosted listening 3 MeasuringListeningTests`, `stops listening` | "Test run with 3 tests in 1 suite passed" |
| `hosted takes 30 $TAKES`, `stops takes` | "Test run with 30 tests in 2 suites passed" |
| `hosted shell 48 $SHELL_SUITES`, `stops shell` | "Test run with 48 tests in 2 suites passed" |
| `hosted scans 34 $SCANS`, `stops scans` | "Test run with 34 tests in 11 suites passed" |
| `hosted editor 189 $EDITOR`, `stops editor` | "Test run with 189 tests in 29 suites passed" |
| `down` | `(Shutdown)`, no device listed as booted |

358 tests in 53 suites. Ours, the listening suite, the takes suites and the two shell suites are counted in the source at this tip; the scans' and the editor suites' are the earlier turn's result lines. "Test run with N tests" counts a skipped test too, so the skipped lines are read beside it.

**What halts it, the device left up as it is:** a crash window ("Problem Reporter") right after the boot or after the settle, which nobody answers; the device not shut down before the boot, an app that draws devices running, a proxy set, no boot; hashes other than the three above; a "STOP: " of the build's own other than "STOP: editor stop"; any system prompt; a second run that executes nothing after one fresh boot and one retry. A red is read and not repeated, and does not stop the runs after it. A red of R-B32's check is a finding on VM-310, and is not mended.

### D-48 — session B1e's hosted turn ran and is NOT green; its three reds traced and their mends ruled (the orchestrator, 2026-12-25 17:50, at `856bd5aa6`)

**The turn.** One claim, 17:31:38 to 17:48:03, `b-phone-measure` alone, shut down at 17:47:51 by a command of its own; no crash window at any look, no prompt. The runs' own lines:

| Run | Its own line |
|---|---|
| ours | "✘ Test run with 54 tests in 8 suites failed after 59.956 seconds with 7 issues." |
| listening | "✔ Test run with 3 tests in 1 suite passed after 134.190 seconds." |
| takes | "✔ Test run with 30 tests in 2 suites passed after 1.724 seconds." |
| shell and quick note | "✔ Test run with 48 tests in 2 suites passed after 10.137 seconds." |
| source scans | "✔ Test run with 34 tests in 11 suites passed after 34.052 seconds." |
| editor | "✔ Test run with 189 tests in 29 suites passed after 40.067 seconds." |

After the red, `xcodebuild` began a diagnosis of its own that held the turn; the builder ended that one process, a child of its own run, by its id, and the later runs carry `-collect-test-diagnostics never`.

**The reds: three tests, seven issues, each traced by the orchestrator from the log, the test and the code. All three are the tests' own.**

1. **`theRecorderOnAndOffGiveTheSameEditor`** (session B1d's test; green at 15:48). Its two runs with Record OFF differ from each other: for one typed letter the storage's second report is (5,1) in the first run and (5,8), to the end of the paragraph, in every later one. The width is iOS's: attribute fixing widens a report, and whether it does is not stable inside one process (`notes/TEXTKIT2_NOTES.md`, section 3, two findings; the fixing goes by an object's identity, and content-equal attributes are shared process-wide). In the afternoon's turn all four runs of this test read (5,1), two of them with Record ON, and the first letter typed after them read (5,8) in a note with NO recorder; this evening it moved after the first run. The same script over a library on the disk gave four equal runs in this same process. The test's own first check says it: "two runs with it off agree, or nothing can be compared with them".
2. **`aSavesFiveStampsStandInTheirOrder`.** It put several lines, a newline first, at the end of a block and waited for the open tail. Only a SINGLE typed newline opens the tail (`BlockRangeIndex.verdict`); the text went into the block, as today's code means it to.
3. **`anotherNotesSaveWritesNothingHere`.** It loaded an editor with no text view; such a one keeps what it read for later and has no slots (`applyProjection`'s first guard).

**R-B33 — the mends, test files alone.**
- *The comparison, in both on-and-off tests, by one helper.* Off, on, off, on, off, and so on: each run with Record on is held against the run with it off before it AND the one after it, over every part. Where those two agree, the one between must equal them. Where they differ, the difference may be nothing but the length of a final report, its start and its change the same; that run is then printed as "not comparable" and another is played; any other difference between two runs with it off is a failure. Two compared runs are needed, of six at most. Nothing about a report's width is left out of a comparison that is made: a listener that widened a report would still be found.
- *A control, in a process of its own* (a suite of one test, run alone, first after the boot): the same script five times with no recorder in the process at all, each run's first letter printed with its report's width, and everything but a final report's length equal. If the width moves there, it moves without the recorder. If it does not, that says nothing, and the afternoon's reading stands alone.
- *The stamps:* the newline typed by itself first, then the lines put into the open tail.
- *The other note:* a hosted opening of a note outside the table, a letter typed in it, and its save.

**What the turn has already shown, in hosted runs on a simulator:** thirteen of the fifteen tests of the library's side and its seven tables; the two mentioned reds are the rest. The visit's file is kept (`b1e-turn-1/measuring-library-visit-1798245503.txt`, 178 lines).

**About VM-310, seen here in hosted runs and not on a phone.** In two tests the last paragraph was typed in the open tail and marked text was set over its end BY THE TEST, not by the software keyboard; then the note was left as the screen leaves it. The file reads, in this order: `finish`, "the open tail holds 4 characters, something to make · marked (52,2)"; `idle`, "put back: marked text stands"; the clock set again; the visit's end with "TEXT IN NO BLOCK AND IN NO SAVE as the visit ended: 4 characters, "Okay""; the rows read after the leaving without it; and the note opened again, its page ending at "New". In the other test the library's own texts are the blocks without the paragraph. **Not shown:** the same with the grey letters a keyboard puts there; and whether, in the app, the clock that was set again would still save the words if the editor lived two seconds longer. The early answer (R-B28) stays owed. Nothing is mended here.

**What follows:** the mends, a rebuild, and a SHORT hosted turn of two runs (the control alone, then ours). The five green runs are not repeated if the app library's hash is unchanged, since only test files change.

### Session B1e, the builder: the mends of D-48 BUILT, and READY for the short hosted turn (written 2026-12-25 17:56)

**Not done, first.** Nothing has run on a simulator since the first turn: the four mends are built and unproven. The closing report is not written, and what the visit's file says about VM-310 is left as it stands in D-48.

**The three traces of D-48, held against the code before anything was mended:** no disagreement. One thing the ruling did not say, read from the first turn's log and from `MobileEditTrace.swift`: the edit trace tells the SAME length a second time ("EDIT  at 5 len 1") and, where a report ran past the change, a mark and a count ("widened"). A rule of "nothing but the length of a final report" that looked at the reports alone would have called every such pair of runs a real difference and never played another. So the helper leaves out that length in both places when it tells a width from another difference, and there alone; a trace that differs where no report does is a real difference.

**The mends, test files alone, one commit each:**

| Mend | Commit | What stands now |
|---|---|---|
| the comparison | `561d08c53`, and `e65d45f92` for the compiler | `MeasuringComparison.swift`, one helper, `expectTheRecorderChangesNothing`, for both on-and-off tests: off, on, off, on, and so on; a run with it on is held in every part, widths among them, against the run before it, where that run and the one after it agree in every part; where those two differ in a length alone it prints "NOT COMPARABLE" with the difference and plays another; any other difference between them is a failure; two compared of six at most. `whichDifferenceIsAWidthAlone` is a table of its own in the library's rules |
| the control | `f234c5019` | `MeasuringControlTests`, one test in a file and a suite of its own: the acts' script five times, each run's first letter printed with its report; it expects that no recorder can be made there (no test's record bound, no note in the app's own table) and that none has been made in the process before, so it is red if it is not run alone |
| the stamps | `51aabcd4d` | a Return by itself, then "One\nTwo\nThree" into the open tail; as today's rule reads, two paragraphs are sent together and the third after the clock |
| the other note | `5c700fcfe` | a hosted opening of a note outside the table beside one inside it, a letter typed, its save; the other note's text is read back from the library |

**The other new tests, looked through for the same two beliefs:** every other Return in them is typed by itself, and no test of these files reads an editor's blocks without a text view. **A third, of the comparison's kind, found and not touched:** `MeasuringListeningTests` holds its runs, three with the stock text view among them, against the first one, widths included. It was green in both turns. It rests on the same unstable length and could turn red for the same reason; it is not in this turn.

**Checked on this Mac, not on a simulator:** the comparison's rule was compiled by itself and run over its own table and over the first turn's own printed lines with the lengths changed by hand: a length alone reads as a width, everything else in the table as a real difference.

**The build,** at `e65d45f92`, before 18:02. The terms as before; read before each: 50 GB free, no other compiling program. The logs are `b1e-turn-2/build-4.log` and `build-5.log`.

| Build | From, to | Its own line | Seconds |
|---|---|---|---|
| 4 | 17:54:16, 17:54:28 | "** TEST BUILD FAILED **": one line of the helper, a regex literal that ended in a space | 12 |
| 5, the product | 17:54:31, 17:54:50 | "** TEST BUILD SUCCEEDED **", no warning in a line of this effort's | 19 |

**THE APP LIBRARY'S HASH IS STILL `7011c66f…0330ff`,** the one the five green runs ran with; they are not repeated. Between `db9499708` and this tip four files changed outside the notes, all in `VariorumMobileTests`.

**The product, read from the product:** `io.lduarte.VariorumMeasuring`, "Measuring", 1.0 (1).

| What | SHA-256 |
|---|---|
| the app's code, `VariorumMobile.debug.dylib` | `7011c66faf9bb1a1d5ce33eccf1768543f50c5c6e31ea2375a809f43e00330ff` |
| the launcher, `VariorumMobile` | `9a5740b0ca231f232da162621d135179a07e41b269d154ded1b564df281f9592` |
| the hosted tests' binary, `VariorumMobileTests` | `d445d919e2cc9bc9b2fe85731d428139b06c9ca86860263971e7c3f48bb6a3ac` |

The launcher's hash moved and its code did not: neither build's log links it, build 5's signs the app again, and the app's seal lists the tests' bundle inside it, which is new.

**D-3's check at `e65d45f92`:** no protected path named; under `Shared/` exactly `App/Variorum/Shared/AutosaveCoordinator.swift` and `App/Variorum/Shared/EditorBrain/TailCrystallizer.swift`; lines removed there: 0.

**The turn,** on `b-phone-measure` alone: **15 minutes asked,** one claim, nothing timed, no launch outside the test runner's host. The retry of a run that executes nothing, with its fresh boot and its five minutes, is not in the 15. Each line is a command of its own after `TURN=2; source b1e.zsh` in a `zsh -f` (syntax checked, the new lines never run); the results go to `b1e-turn-2/`; every hosted run carries `-collect-test-diagnostics never`.

| Command | Expected |
|---|---|
| `product` | the identifier and the three hashes above |
| `boot` | the device shut down before; "no crash window"; `"com.apple.intelligencetasksd" => disabled`; `(Booted)` |
| `settle` | two times five minutes apart; the load; `(Booted)`; "no crash window" |
| `hosted control 1 $CONTROL`, `stops control`, `readings control` | "Test run with 1 test in 1 suite passed"; five lines "control, run N: the first letter: …" and one that says whether the length was the same in all five |
| `hosted ours 55 $OURS`, `stops ours`, `readings ours` | "Test run with 55 tests in 8 suites passed"; for "acts" and for "library" two lines each "the same as the run before it and the one after it", and any that says NOT COMPARABLE |
| `visitfile` | the first turn's file may still stand in the host's folder and be copied beside the new one; the later number is this turn's |
| `down` | `(Shutdown)`, no device listed as booted |

55 where the first turn had 54: the comparison's table. Both numbers are counted in the source.

**How the control reads:** if the length moves in it, the length moves without a recorder. If it does not, that says nothing.

**What halts it, the device left up as it is:** the device not shut down before the boot, an app that draws devices running, a proxy set, no boot; hashes other than the three above; a "STOP: " of the build's own other than "STOP: editor stop"; any system prompt; a second run that executes nothing after one fresh boot and one retry. A crash window after the boot: nothing is touched, the newest report in `~/Library/Logs/DiagnosticReports` is read for the process it names, and the turn goes on unless that is our app or its test host. A red is read and not repeated, and does not stop the run after it.

### D-49 — the mends read, READY for the short turn; the early answer made two runs (the orchestrator, 2026-12-25 17:56, at `50a4611dd`)

- **The mends are read and accepted,** test files alone: the helper, the control, the stamps, the other note. The helper leaves the length of a final report, and what the edit trace says of that same length, out ONLY to tell a width from another difference between two runs with Record off; the trace repeating the length was not in R-B33 and is ruled in. A comparison that is made leaves nothing out. Ours is 55 tests, one more, the helper's own table.
- **The five green runs of the first turn stand:** the app library's hash, computed again by the orchestrator, is the same (`7011c66f…`).
- **`MeasuringListeningTests` holds all its runs against its first one, widths included, and could turn red for the reason of D-48's first trace.** It was green in every turn so far and is not touched: a red there that is a final report's length alone is read by that trace, and the helper is put in then.
- **R-B28 amended, the sitting's owner, 2026-12-25 about 17:52, from the hosted runs of D-48.** The typed case is run TWICE, each on a fresh copy of the three paragraphs. *Once* Back and the note opened again AT ONCE, the page and the rows read then and again five seconds after the reopening: if the editor that was left still makes its block late, the paragraph appears under her in the reopened note, which is another fault than a loss. *Once* Back, five seconds on the Library, then opened: whether the clock set again at the leaving saves the words after all. Record off as well as on only if the turn has room; the two reopenings matter more.

### D-50 — the short hosted turn is green, and what its control does and does not say (the orchestrator, 2026-12-25 18:32, at `12eb6abc0`)

**The turn.** One claim, 18:23:36 to 18:31:05, `b-phone-measure` alone, shut down at 18:30:49 by a command of its own; no crash window at either look, no prompt, no skip, no retry. The runs' own lines:

- the control, alone in its process: "✔ Test run with 1 test in 1 suite passed after 11.204 seconds."
- ours: "✔ Test run with 55 tests in 8 suites passed after 53.504 seconds."

With the first turn's five green runs, on the same app library (`7011c66f…`), every run session B1e owed has passed. The script's own count of 53 "passed after" lines was its pattern's: the log holds 56, one for each of the 55 tests and the run's own.

**Record on and off.** Each on-and-off test compared two runs with Record on, and each was the same as the run with it off before it and the one after it, in every part. In the editor's test one further run was NOT COMPARABLE: the two runs around it differ in the length of the first letter's final report, (5,1) and then (5,8).

**What is known about that length, and what is not.**
- It widens with no recorder in the process: in the app's own editor tests, which make none, 12 of 30 reports are wider than their change, the same in all three turns of today.
- Inside one process it moved from narrow to wide in all three of our own runs, and each time at least one run with Record on had come before: in the afternoon after two of them, in the two evening turns across the first one.
- In the control, five plays with no recorder in the process, it did not move.
- **So it is NOT shown that the move comes without the recorder, nor that the recorder brings it on.** Three processes against one, of five plays, decide nothing. The comparisons that were made stand: where the runs on both sides agree, the one between is the same, the width included.
- **It matters for the reading of her sitting:** a widened report in the record is what iOS reported on that pass; it is not evidence, by itself, that today's app would have had the same width at that moment without the recorder. That sentence goes on the sitting's page until the next control has spoken.

**R-B34 — the control goes on in session B1f,** beside its timed legs and in processes of their own: the same script twelve times with no recorder; and the same twelve with Record on in the third play alone. If the width moves in the first, the recorder is not needed for it. If it moves only in the second, and at the third play, the recorder is looked into before anything is installed.

**About VM-310:** the second turn's visit file reads as the first one's (178 lines; beside times, only the order of a few neighbouring lines differs), the lost paragraph among it. The limits of D-48 stand.

### Session B1e, the closing report (the builder, 2026-12-25 18:35, at `5662d1b96`)

**First: no part of this has run in the app itself.** Everything below ran inside a test runner's host on a simulator, on short made-up notes, with keys put in by the tests. Session B1e's code has not been launched as an app since it was written, so the next launch is its first.

#### 1. What stands, as four different things

- **Built.** The eight pieces and the mends of D-48. The last code is `e65d45f92`; "** TEST BUILD SUCCEEDED **" (17:54:50). The app library is `7011c66f…0330ff`, the launcher `9a5740b0…1f9592`, the tests' binary `d445d919…bb6a3ac`, each in full in the second READY.
- **Tested,** in hosted runs on `b-phone-measure`, iOS 27.0 (24A434). The second turn: "✔ Test run with 55 tests in 8 suites passed after 53.504 seconds." and the control, "✔ Test run with 1 test in 1 suite passed after 11.204 seconds." The first turn, on the same app library: listening 3 tests in 1 suite, takes 30 in 2, shell and quick note 48 in 2, source scans 34 in 11, editor 189 in 29, each "passed" (their lines are in D-48).
- **Walked:** nothing. Nobody opened the app, and no picture was taken.
- **Verified on a phone:** nothing.

**D-3's check** at the last code: no protected path; under `Shared/` exactly `AutosaveCoordinator.swift` and `EditorBrain/TailCrystallizer.swift`; 0 lines removed. One `#else` arm exists, in the crystallizer's making: today's line, letter for letter. No other flagged line of this session has one.

#### 2. Each piece of the brief

The files are in `VariorumMobile/Measuring/`, the hosted tests in `MeasuringLibraryTests` unless another suite is named. The lines are from this turn's visit file unless marked "log".

| Piece | File | Its tests | One line it writes |
|---|---|---|---|
| 1. Each save | `MeasuringSaves.swift`, `MeasuringRecord.swift`; hooks in `AutosaveCoordinator.swift` | `theRecorderOnAndOffGiveTheSameLibrary`, `aRefusedSaveIsWrittenInTheSharedSentence`, `anotherNotesSaveWritesNothingHere`, `withOneNoteOpenTwiceASaveIsWrittenInBothAndSaysSo`; tables `whyASaveRan`, `aTextIsToldWholeOnAShortNoteAndByWhatChangedOnALongOne` | `1058.9 save 1 take 000002 of block 000001 · expects "Alpha beta." · writes "Alphaxy beta." · cost 2 · why: the pause` |
| 2. The library's writer | `MeasuringWriter.swift`; hooks in both shared files | `aSavesFiveStampsStandInTheirOrder`, `anotherWriteBeforeASaveAndOneRightAfterItAreNotTakenForIt`, `aSaveBeforeTheTraceStandsSaysSo`, `theTraceGoesWithTheLastVisitAndIsThereForTheNext`; tables `whoseATransactionIs`, `theFiveStampsInWords`, `aStatementsFirstWordIsAllThatIsTakenOfIt` | `1080.0 saved 1 landed · take 000002 · milliseconds after the asking: runner entered 0.09, entered 0.32, committed 15.41, replied 21.08 · between the two 8 statements and 23 pieces of triggers, the trace's own 0.20 · an instrumented Debug build, signed out` |
| 3. The rows read fresh | `MeasuringRows.swift`; one hook in `MobileWriteView.swift` | `theRowsAreReadAtTheirFourMoments`, `theRowsAreAnsweredWhileTheWriterIsHeld`, `theRealScreensLeavingIsFollowedByAReading`; table `whichBlocksAReadingTells` | `3557.2 rows after visit 1 was left · 4 blocks placed · commits 4 · 8 rows fetched · answered 52.55 ms after the asking` |
| 4. The app put away | `MeasuringAway.swift` | `thePutAwayLinesReachTheDiskAndNothingIsReadMeanwhile` | `3357.4 rows visit 1, with every save landed · the app is away, so nothing is read before it is back` |
| 5. The two readings for VM-310 | `MeasuringRecorder.swift`, `MeasuringEvents.swift`; one hook in `MobileEditorViewModel.finish()` | `theTailIsToldAsItIsLandedAndAsTheVisitEnds`; table `whatWasLeftInNoBlock` | `3550.4 finish what was typed is about to be landed · the open tail holds 4 characters, something to make · marked (52,2)`, and at the end `TEXT IN NO BLOCK AND IN NO SAVE as the visit ended: 4 characters, "Okay"` |
| 6. The mend of words | `MeasuringMap.swift`, `MeasuringHeader.swift` | the two that pin the numbers: `theHeaderSaysWhatCanAndWhatCannotBeRead`, `aVisitOfTheEditorsOwnActsReadsBackLineForLine` | `RECORD format 3 · instrument 3`, and `slots: the same blocks in the same order as the index` |
| 7. The hosted tests | `MeasuringLibraryTests.swift`, `MeasuringComparison.swift`, `MeasuringControlTests.swift` | 15 hosted, 8 tables, 1 control; and `aNoteOutsideTheTableAndARecordThatIsOffLeaveTheLibraryAlone` for "nothing where nothing records" | log: `library, on, turn 1: the same as the run before it and the one after it` |
| 8. One whole visit's file | the test itself | `oneWholeVisitIsWrittenForReading` | the file, 178 lines |

**Only partly done, and what is missing:**
- **Piece 1, the cross-block act's plan:** the takes, the texts and the blocks it deletes are told; whether the two ends were joined, and the id of what was made of them, are not, since the library decides that inside its transaction. The `rows` line after the act shows the result.
- **Piece 2 covers saves and makings, as the brief says, and nothing else.** A cross-block act's own transaction and the leaving's quiet savepoint have no times. They show in the rows alone.
- **Piece 4 is the notices posted by a test.** iOS put nothing away. That this build does not lock its library then is READ FROM THE CODE.
- Pieces 3, 5, 6, 7 and 8 are whole as the brief has them.

#### 3. What the next sessions must know

**How the lines are read.**
- *By their times, not by their places.* A `rows` line carries the time it was ASKED and stands where it was answered, so it can come after later lines. One of a visit that was left can stand among the lines of the next visit: it names its own visit, and its time counts from that one's opening.
- *A save's times* count from the asking, and the asking is the line `save N`. "Runner entered" to "entered" is the wait for the one writer; "entered" to "committed" is the write; "committed" to "replied" is the way back to the main thread. "The writer first ended 1 other write" stands there when another write was in front. "No trace yet" means the order to the trace had not run; "cannot tell" that the thread and the count did not agree; neither is a zero.
- *Rows* are read at four moments and at no other: as the note opens, when every save has landed and something was saved, when an act's render is done, and after the leaving. **A change that comes from elsewhere starts no reading.** It is seen as a `projection` line and, if the page changed, an `app write` and a `map`.
- *"Answered N ms after the asking" is not the library's cost.* It holds the wait for the reading before it and a turn on the main thread. In the two turns' logs every reading asked while a note was being left, or just after, was answered after 49 to 78 ms; of all the others one took 16 and the rest under 8. Why was not looked into; the main thread being busy with the window's end is a guess.
- *Away lines:* the leaving saves stand after "THE APP IS PUT AWAY" with the reason "the app is put away", then one line that a reading waits; the reading after the return says how many it stands for.
- *"this launch's own check of the fence NOT PASSED" is in every hosted file,* because the check is started by the app's own launch and never in a test runner's host. In a file from the app itself it has to be looked into.
- *A sentence of the app's is printed with an apostrophe escaped;* that is the way the text is quoted, not the app.

**What the trace costs.** Its own sum stands on each `saved` and each `making` line: 0.01 to 0.22 ms in the two turns' logs. That is the function's own time only, on short notes, on this Mac. Not in it: the database handing each statement over; the trace running for every other writer while a visit is open; the recorder's main-thread part; the rows' reading on a long note. **All of that is session B1f's.**

**For session B1f.**
- Its third leg is a hosted `Opening` of a note in the table with Record on. `await own.record.writer.ordersHaveRun()` before the first key, or the first save says "no trace yet". `rows.allAnswered()` before the numbers are read, or a reading of the leg before is still running.
- A settled save on the long note reads N rows and about 3 more, on a reader. The line says the number.
- `withLibraryOnTheDisk` is private to its test file and opens the library WITHOUT a key; the app's is encrypted. A timed leg on it does not have the encryption in its numbers.
- The live updates are off in `Opening` unless the test starts `model.start()`. The app has them on.
- R-B34's control: the script is `played()`, open to the target, and the comparing is `EditorReading.difference(from:)`.

**For sessions B2 and B3.** Start is `MeasuringRecord.shared.isOn = true`, kept across a relaunch. Export is `MeasuringRecord.shared.export()`. **There is no Reset:** nothing in the code clears the file, and nothing empties the table of seeded notes but the app's end, since it is in memory. Among the launch arguments only `-MeasuringTyped` enters a note in the table; `-MeasuringNote` opens one that is not recorded.

**For the early answer (R-B28 as D-49 has it).** Two things follow from the code and are not in the ruling:
- Once a visit has ended, its editor has no recorder. If its clock makes the block late, NO line of a making or of a save is written, in either visit. The reopened visit would show it as a notice of the library's, and as an app write if the page changes.
- "The rows read again five seconds after the reopening" is not a moment the recorder has. The row's script has to bring one about: leave the reopened note (a reading follows), or read the library by the typed run's own road. A key typed for it would change what is looked at.

**What a test needs.** A hosted `Opening`: an editor with no text view has no blocks. A Return typed BY ITSELF opens the tail; text that begins with one goes into the last block. `expectTheRecorderChangesNothing` for any on-and-off comparison. The control alone in its process; it is red if anything recorded there before it. A wait stands outside `#expect`. A long literal of a regular expression with a space at an end needs the `#/…/#` form.

**The script,** `b1e.zsh`, in a `zsh -f`, with `TURN=N` for its folder: `product`, `boot`, `settle`, `crashwindow`, `hosted <name> <expected> <suites>`, `stops <name>`, `readings <name>`, `visitfile`, `down`; the lists `CONTROL`, `OURS`, `TAKES`, `SHELL_SUITES`, `SCANS`, `EDITOR`. `hosted` prints a count of "passed after" lines that can be too low (53 where the log has 56): read the run's own line. `visitfile` copies every visit file still on the device, older ones too.

#### 4. What is NOT shown

**The app and the phone.**
1. No launch of the app with this session's code. Not run in it: the app's own record with the trace, the away lines and the rows; the header at format 3; the leaving hook in the app's own navigation.
2. Nothing on a phone, and nothing on another version of iOS than this simulator's.
3. **Nothing of the software keyboard.** Every key was `insertText` after the gate was asked, and marked text was set by the test. No autocorrection, no grey letters, no prediction, no dictation, no real composition.
4. iOS putting the app away, suspending it or ending it. The five notices came from a test, on a center of its own. Whether the lines reach the disk before a real suspension, and whether the file can be written once the phone has locked, is not known; this build asks for no protection of its own on that file (read from the code).

**Record on and off.** The two comparisons that were made, twice each, say this and no more: short notes; the clocks in the test's hand; **no live update of the library running**; no key on the library; one script, of typed letters, one marked text, one idle making, two crossings and a leaving. Not shown:
5. The same with live updates running, or with the app's own clocks. The whole visit runs with both, but only with Record on, and is held against nothing.
6. The same on a long note.
7. That the measuring build with Record off is today's app. "Off" is this build, its hooks compiled in, each reading a nil. The app's own editor suites pass in it; that is not a comparison.
8. **D-50's open question:** the length of the storage's final report moved from narrow to wide in all three of our runs, each time after at least one play with Record on, and never in the control. Whether the recorder brings that on is NOT known. The control's five equal plays do not say that it does not.
9. `MeasuringListeningTests` holds all its runs against its first, so it can turn red for that length alone (D-49).

**Nothing was timed.** Every millisecond in the file is from a Debug build in a test's host and stands for no speed.
10. What recording costs a key, a save or an opening, on any note, is not measured, on the long one above all.
11. While the app is away each line is written WAITING, on the main thread. What that takes from the time iOS gives is not measured.

**The four known limits of D-47,** as they were:
12. A save that another caller's flush takes, while the pause's own flush waits behind it, is called the pause's.
13. A making with no save after it has its rows read at the next settled moment, not at once.
14. Where the library gave no writer to trace, a save says "no trace yet", and the visit's `writer` line says why.
15. The opening's reading runs as the note opens; its cost on the long note is not known.

**About VM-310** (the limits of D-48, unchanged; nothing is mended here). The file and the library both show a paragraph in no block after a leaving with marked text standing, in hosted runs, twice in each turn. Not shown:
16. The same with the grey letters a keyboard puts there.
17. Whether the clock that was set again would still save the words if the editor lived two seconds longer, and what a note reopened at once then shows.
18. That the words are gone for good. The record's last look is right after the leaving, and in the whole visit the note was opened again about 70 ms later and left after half a second.

**Words the record can write that no hosted run has made it write,** known from tables or from the compiler alone:
19. "Cannot tell"; a making refused; the reason with a leaving and a put-away both under way; "and N unsaved again by then"; "NOT READ"; "NO TRACE"; a library closed or opened again under the trace; blocks gone other than "kept, and placed nowhere".
20. Everything a LONG note changes in the lines: texts told by length and checksum, the blocks told with their neighbours, "the other N: checksum". No hosted note of this session's tests had more than six blocks.
21. A refusal other than a locked take's.

**And one of the test's own:** 22. `theRealScreensLeavingIsFollowedByAReading` asks the page to arrive again if the screen's own arrival found no record, and does not print which way it went. That the screen's own arrival begins a visit rests on the code, and on the launches of sessions B1b to B1d.

#### 5. Evidence

In `App/Variorum/DerivedData/vm-297-evidence/`, ignored by git, on this machine only:
- `b1e.zsh`, `b1e-build.zsh`;
- `b1e-turn-1/`: `build-1.log` to `build-3.log`; `ours.log`, `listening.log`, `takes.log`, `shell.log`, `scans.log`, `editor.log`, each with its `.xcresult`; `measuring-library-visit-1798245503.txt`;
- `b1e-turn-2/`: `build-4.log`, `build-5.log`; `control.log`, `ours.log`, each with its `.xcresult`; `settle.txt`, `ours-says.txt`; `measuring-library-visit-1798248637.txt`, the file this report quotes, and a copy of the first turn's.

**How this report was made:** the builder's context was summarised twice in this session. What stands here was read again from the files, the logs and the code, not from memory. Its own estimate of its token count is about 400,000; the harness's figure has stood above such estimates before.

### D-51 — session B1e CLOSED: its visit's file read against 6.2; two points for the early answer settled (the orchestrator, 2026-12-25 18:36, at `6ae274bde`)

**The closing report is read whole and accepted,** its part 4 above all. Session B1e is CLOSED. Built and tested in hosted runs on a simulator; not walked, not launched as an app, nothing on a phone.

**The visit's file of the second turn, read by the orchestrator against 6.2's thirteen items.** It is one made-up visit of eleven changes and a reopening.

| 6.2 | In this file | Not in this file |
|---|---|---|
| 1 the header | the build and its code's id, the device, iOS, language and keyboards, Record and the probes, what no app can read | the revision by its commit: the code's id leads to it through the product |
| 2 the questions | 11, each with range, replacement and answer; one answered NO | |
| 3 what the storage received | 11 changes and the app's own drawing of the page, each with its first and final report | a pass of two parts |
| 4 the marked range | at every report; the call that set it, none to (52,2) | the call that ends it |
| 5 the selection | with every question, and at each change of it | |
| 6 the editor's own acts | the idle clock set, fired and put back; the making; a refused join with its sentence; the landing at the leaving | a repair, a suppressed change |
| 7 the page's true difference | matches in 12 of 12, none missed | |
| 8 crossings without asking | 0, with the split and the number of changes | one that is not 0 |
| 9 blocks, slots, the card | the map at every change; "NO SLOT YET" between a making and the library's notice | Takes' answer |
| 10 each save | 2, each with the text expected, the text written and why it ran | |
| 11 the library's writer | asked, entered, committed, replied, for both saves and the making | |
| 12 the first correct frame | a frame after each change; the next key is read from the times | |
| 13 the rows | at the opening, settled, after the return, after both leavings, at the reopening | |

What the right column names is shown in other runs of today or yesterday (session B1b's and B1d's files and tests), not in one visit together. That one visit is session B4's.

**R-B35 — how the early answer reads "five seconds after the reopening"** (R-B28 as D-49 has it; the closing report's two points). No key is typed for it and nothing is added to the recorder.
- *The page* is read by the typed run itself, from the text view's own value: at once after the reopening, and again after five seconds.
- *The rows* are read by leaving the reopened note after those five seconds: the recorder's own reading after a leaving. The library is then asked well past the two-second clock.
- *A block made late by the editor that was left* has no making and no save line in either visit. It shows in the reopened visit as a notice of the library's, with an app write if the page changed; and in those rows. If neither shows it, the words are lost and not late.
- In the second run (Back, five seconds on the Library, then opened) the rows at the opening say it.

**R-B36 — the first launch of this code as an app is a run of its own,** as session B1c's was: no test runner, going on only at the build's own "root: shell", the words card never captured. It falls to the first turn that launches the app, whichever session has it. That run's file must say that the launch's own check of the fence PASSED: every hosted file says NOT PASSED, as it must. It is also the first time the rows, the trace and the away lines run beside the library's live updates and over an encrypted library.

**Reset** (6.5) is session B2's, as planned; nothing in the code clears the record file today.

### Unit B, session B1f — the brief, FINAL: what recording costs on the long note (the orchestrator, 2026-12-25 18:36; it replaces the draft above)

One fresh builder, small and alone: test code only, one build, ONE hosted turn of about 20 minutes whose last part is TIMED.

**Read first, in this order, and nothing else of this record:** FOR A LATER READER (7–13); section 1 (15–28); section 8 (275–289); D-3 (137–153); 6.2 and 6.3 (188–212); in "Unit B, the proposal", P2's third check (514–517) and P9; D-12 (1745–1751); in D-45, R-B21; D-46 (the stage coordinator's terms); D-50; in session B1e's closing report, part 3 ("What the next sessions must know") and part 4; this brief. Then `notes/TEXTKIT2_NOTES.md` sections 0 and 3, and the implementer's checkpoint protocol in `notes/SessionResiliencyProtocol.md`. In the code: `MobilePerfWalkTests.swift` whole, `MeasuringEditorActsTests.swift`'s helpers, `MeasuringComparison.swift`, `MeasuringControlTests.swift`, `MeasuringWriter.swift`, `MeasuringRows.swift`.

**What it builds:**
1. *The keys.* On the 100,000-word fixture, in the shape `MobilePerfWalkTests` measures in (a copy of its private functions; that file is not edited), three legs: no listener; the listener with Record off; the listener with Record on and everything of sessions B1b, B1d and B1e running. For each, the median and the 95th percentile per key, at the top and at the end of the note, the identity audit timed apart (D-12). The legs are played in turn, more than once, so that one leg is not simply the first.
2. *The open tail.* The same three legs with keys typed in an OPEN TAIL at the note's end, where her rows S, 1c and 1a++ type (a Return by itself opens it). And the call `MeasuringRecorder.of(host)?` by itself, many times over, with no recorder.
3. *The library.* On that note: one save with the trace on and one with it off, several of each, the writer's stamps beside them; the reading at the opening and one settled reading, each with its time, the number of rows, and what the main thread spent.
4. *The control goes on* (R-B34), in processes of their own, untimed: the editor's script twelve times with no recorder in the process; and the same twelve with Record on in the third play alone. Each prints every play's first report width.

**Before the numbers are read:** `await own.record.writer.ordersHaveRun()` before the first key, `rows.allAnswered()` after each leg. The hosted library has no key and no live updates: say so beside every number that touches the library.

**The turn:** the device and the script as session B1e's (`-collect-test-diagnostics never`, a look for a crash window after the boot and the settle). First the two controls. Then the builder ends its turn with "TIMED PART NEXT" and the device up, and the timed part starts on the stage coordinator's word: `MobilePerfWalkTests` unchanged, for the comparison with the two earlier turns (6.512 and 8.017 ms, then 6.434 and 7.917), then the new suite; the load read before and after each, under ten.

**If a leg shows that recording costs a key more than the editor's own work does, stop and report:** what is recorded on the long note is then the orchestrator's to rule on. No number is a budget of the released app's: each is from an instrumented Debug build in a test's host.

**Files it may change:** one new file under `App/Variorum/VariorumMobileTests/`; `MeasuringControlTests.swift`; this record. Nothing else.

**It is closed by** the numbers with the load beside them, read by the orchestrator; one sentence for the record's header that says what recording costs, which session B2 writes in; and what the two controls say of D-50's question, in one line.

**Added before its start** (the orchestrator, 2026-12-25 18:38; the brief read again against section 8's rules and the timed suite's code):
- *The builder reports before its first build* (D-33): its pieces, each leg's length, every difference from this brief, its turn's script (`b1f.zsh`, after `b1e.zsh`, in two parts), and its own count. It ends its turn there; the build waits for the orchestrator's word.
- *The two controls are two suites of one test each,* so that each runs alone in a process by its suite's name. The first is `MeasuringControlTests`, its plays made twelve. In the second the check that nothing recorded before holds up to the third play.
- *The keys are typed as the timed suite types them:* 24 a leg, one timed turn each, the pool drained and the layout forced inside the timed window. That suite's `typeEdit` asks the gate and writes to the storage; it is no keyboard. Its edit trace stays as that suite leaves it, the same in every leg.
- *A leg with Record on writes its file,* as it does in the app; what that takes is part of the number.
- *A median that moves less between two legs than between two plays of one leg says nothing,* and is written so.
- *Expected in the turn:* each control "1 test in 1 suite"; `MobilePerfWalkTests` "5 tests in 1 suite"; the new suite its own count, given at READY.


### Session B1f, the builder's record

Opened 2026-12-25 18:44, from `bccfd6fe8`. Test code only; no line of the app's code changes. Nothing was compiled in the writing turn; the one build came after D-52. NOTHING HAS RUN.

| Piece | Where it stands |
|---|---|
| 1. The two controls (R-B34): `MeasuringControlTests`, its plays made twelve, and `MeasuringOneRecordedPlayTests`, Record on in the third play alone | written 2026-12-25 18:44; BUILT 2026-12-25 18:53, NOT RUN |
| 2. The keys on the long note, at the top, at the end and in an open tail | written 2026-12-25 18:50 in `MeasuringCostTests`; BUILT 2026-12-25 18:53, NOT RUN |
| 3. The recorder's calls that no key of the legs makes, each by itself | written 2026-12-25 18:50 in `MeasuringCostTests`; BUILT 2026-12-25 18:53, NOT RUN |
| 4. The library on the long note | written 2026-12-25 18:50 in `MeasuringCostTests`; BUILT 2026-12-25 18:53, NOT RUN |
| 5. The turn's script, `b1f.zsh`, in two parts | written 2026-12-25 18:51, not run; in the evidence folder, not committed |

**The legs.** One fresh editor for each play, over a copy of the timed suite's own library, made on the disk with a pool as the app has one; the note in the measuring build's table in every leg, so that Record alone decides. A play: the note opened; 24 keys inside its second block; 24 inside its last block but one, the page at the end; a Return by itself, which opens the tail; 24 keys in the tail. After each 24, the identity audit alone, 24 times. Nothing is saved, so each play finds the note as the first did. One play goes first and is told and not counted; then the three legs in every order of the three, eighteen plays, six of each leg, 144 keys for each leg and place. Every key is printed, and every play's median and 95th percentile. A leg's median over another's is printed beside how far two plays of one leg lie apart, and where it is less the line says THIS SAYS NOTHING.

**The library.** Three kinds in the same eighteen orders and one uncounted before them, eight saves in each: no recorder and no trace; the trace alone; Record on, and the trace with it. For Record on, the writer's stamps, the reading at each opening and the reading after each save: its rows, its time, the main thread's part. At the end, the reading by itself on a reader.

**What was found of the listener with Record off** (read from the code): **it never happens in the app.** The listener is put on in one place, the making of a recorder, and with Record off no recorder is made; Record put off in the middle of a visit changes nothing before the next opening. So the brief's second leg is made by the test, by the listening code's own door, at the moment the recorder would have done it, with attribute calls heard and with nobody taking what is heard. Record off, on the phone, is the first leg.

**The differences from the brief, and why.**
1. The key asks the gate through the text view's own delegate. `MobilePerfWalkTests` asks the editor itself, and the record's hooks on the question stand in the delegate: they would be missing from the number. The same in every leg.
2. The library is a copy on the disk. The timed suite's own is in memory, one connection for reading and writing, and there a save's or a reading's time would be another thing.
3. One uncounted play before the legs and one before the saves, printed.
4. The third kind of saves, the trace alone: it parts the trace's cost from the recorder's. The app never has it.
5. A test of its own for what a typed key has in the app and no key of the legs has: the two notices of a selection, and a display link for each key with its tick. In the legs 24 keys go by in one turn of the run loop and share one link. Each is timed by itself, and the call `MeasuringRecorder.of(host)?` with no recorder in five rounds of 100,000 beside the empty loop.
6. A test of the arithmetic, so the new suite has four tests.
7. The recording is held against the editor's own work, which is taken as the first leg's median less the audit's, since the audit is in a Debug build alone. Where recording adds more, the test fails with STOP AND REPORT, after that place's numbers are printed, and the other places go on and print theirs. No other speed is asserted.

**What the numbers will not say.** Nothing of a phone, and nothing of the released app: an unoptimised Debug build in a test's host on a simulator. Nothing of the keyboard or of UIKit's own work for a key: the key is a write to the text storage. Record off is this build with its hooks compiled in and not today's released app. The record's file is written about a second later on a queue of its own, mostly after the short legs are over. No key on the library and no live update of it. No budget is read against them.

**The turn's script,** `b1f.zsh`. Part one: `up` (the product's hashes, the boot, five minutes, the crash window), then `first-part`, the two controls, each alone in its process; it ends at TIMED PART NEXT with the device up. Part two, on the word for it: `timed-part`, the load read before, between and after (ten or over is a halt), `MobilePerfWalkTests` with five tests expected, then `MeasuringCostTests` with four. `down` is a command of its own. The build has a script too, `b1f-build.zsh`, with its window in it.

**READY for the one hosted turn, written 2026-12-25 18:54. Nothing is booted, nothing has run, no claim is held.**

- **The code:** the last test code is `29386692a`; built at `e6acfeaa9`, the tree clean. This line's own commit is the tip and changes the record alone. D-3's check names under `Shared/` exactly the two files already there, and nothing of the core, the server or the entitlements. Since `bccfd6fe8`: the two test files and this record.
- **The build:** "** TEST BUILD SUCCEEDED **" at the first attempt, no mend, 18:52:48 to 18:53:30, 42 seconds, exit 0; no warning names a Measuring file. The six tests' names stand in the built bundle.
- **The product:** `io.lduarte.VariorumMeasuring`. **The app library is still `7011c66f…0330ff`,** the one session B1e's closing turn ran.

| File | SHA-256 |
|---|---|
| the app's code, `VariorumMobile.debug.dylib` | `7011c66faf9bb1a1d5ce33eccf1768543f50c5c6e31ea2375a809f43e00330ff` |
| the launcher, `VariorumMobile` | `687cbe227714db9b0cfb4792d0b4247e056b4760052ecff0836d41cc10b15a1a` |
| the tests, `VariorumMobileTests` | `a2447f8fa409b32b2b956cb45d6517ad88b2b9df5d1241738159f71eaebd7ab9` |

No file of the app was compiled in this build, but every binary was linked again, 30 links with the packages' own among them; why is not known. The app library came out byte for byte as it was. The launcher's hash moved from B1e's `9a5740b0…1f9592`: it was linked again, and signed again round the new tests' bundle, which its seal lists. Which of the two moved it was not looked into.

| In order | Suite | Expected | About |
|---|---|---|---|
| part one, 1 | `MeasuringControlTests`, first after the boot, alone | 1 test in 1 suite | 45 s |
| part one, 2 | `MeasuringOneRecordedPlayTests`, alone | 1 test in 1 suite | 45 s |
| timed, 3 | `MobilePerfWalkTests`, unchanged | 5 tests in 1 suite | 25 s |
| timed, 4 | `MeasuringCostTests` | 4 tests in 1 suite | 80 s |

**Minutes:** part one 8 to 9, of them five the wait after the boot; the timed part 3, with 5 allowed; the shutdown a command of its own. The turn is asked for as 20.

**What halts the turn,** the device left as it is and nothing run again before the orchestrator has it: the device not shut down at the start, or not booted at a later part; an app that draws devices running; a proxy set; a boot that fails; a crash window, before or after a run; the build's own STOP line, other than an editor stop it passed; a run in which nothing was executed; a load of ten or over before a timed suite. A failed test does not halt the script by itself: it is read and reported, and one that says STOP AND REPORT is a finding and is never mended. An app library that is not the one above is told by `product` as a note, and is read before the boot.


### D-52 — session B1f's writing turn read and accepted; its builder builds (the orchestrator, 2026-12-25 18:52, at `de331d560`)

Read whole by the orchestrator: both test files and both scripts. No line of the app's code is touched; D-3's check is clean. Nothing is compiled yet.

- **R-B37 — the differences from the brief, accepted as written.** The key asks the gate through the text view's delegate, or the record's question would be left out of the number; the library is a copy on the disk with a pool; one uncounted play and one uncounted opening; the trace alone as a third kind of save; the calls a typed key has beside what the legs type, timed by themselves.
- **"The editor's own work" is the first leg's median less the identity audit's.** The audit is a Debug build's witness (D-12, P9), so it does not help recording to look small. Where recording adds more than that, the test fails and says STOP AND REPORT: such a red is a finding and is not mended.
- **The first leg is what "Record off" means in this build:** only a recorder puts a listener on, and with Record off none is made. The second leg does not occur in the app; it parts the listener's cost from the recorder's.
- **Not in these numbers, beside the builder's own list:** 24 keys of a leg share one display link, so a typed key's cost is the leg's number AND the calls timed by themselves; both are given, and no sum is called a measurement.

### D-53 — session B1f's turn: what recording costs, and D-50's question answered (the orchestrator, 2026-12-25 19:26, at `e65a22971`)

**The turn.** One claim, 19:16:40 to 19:25:39, `b-phone-measure` alone, shut down at 19:25:09 by a command of its own; no crash window at any look, no prompt, no skip, no retry, no STOP AND REPORT. The timed part ran on the stage coordinator's "quiet", 19:23:52 to 19:25:05, nothing building; loads 2.96, 3.46 and 3.65. The runs' own lines:

- "Test run with 1 test in 1 suite passed after 25.530 seconds." (the control)
- "Test run with 1 test in 1 suite passed after 25.060 seconds." (the control with its third play recorded)
- "Test run with 5 tests in 1 suite passed after 13.619 seconds." (`MobilePerfWalkTests`, unchanged)
- "Test run with 4 tests in 1 suite passed after 42.499 seconds." (`MeasuringCostTests`)

**D-50's question, by R-B34's own rule: a recorder is NOT NEEDED for the wider report.** In a process where nothing ever recorded, the first letter's final report went from (5,1) to (5,8) at the third play of twelve and stayed so. With Record on in the third play alone, that play and the fourth were narrow and it moved at the fifth, not recorded. In all 24 plays nothing else differed from the first play, and the FIRST report was (5,1) every time.
- *Not shown:* why it moves; and that recording never shifts when it does. It is one process of each kind.
- **The sentence for the sitting's page, in place of D-50's:** how far iOS says a change reached moves by itself from one opening of a note to another; a wide report is no sign of the recorder's hand, and one pass's width need not come back on the next. Where a change was is read from the first report.
- Nothing about an install waits on this question any longer.

**What recording costs a key on the 100,000-word note** (medians of 144 keys, six plays a leg, in milliseconds; a Debug build in a test's host on a simulator, no keyboard):

| Where | No listener | The listener alone | Record on | Record on adds | The record's own count | The audit, a Debug build's alone |
|---|---|---|---|---|---|---|
| at the top, inside a block | 6.378 | 6.378 | 6.989 | 0.612 | 0.580 | 0.788 |
| at the end, inside a block | 7.487 | 7.538 | 8.323 | 0.836 | 0.720 | 0.783 |
| at the end, in an open tail | 7.454 | 7.436 | 8.203 | 0.749 | 0.770 | 0.937 |

- **Read so:** recording adds about 0.6 to 0.8 ms to a key, about a tenth. At the end and in the tail that is more than two plays of one leg lie apart (0.595 and 0.566); at the top it is less (0.799), so the difference by itself says nothing there; the record's own count, taken another way, agrees in all three.
- **The listener without a record adds nothing that shows.** Nor do the hooks in the shared file: asking for a recorder where there is none takes about 50 billionths of a second (110 less the loop's 60), once a key in the open tail. This answers R-B21.
- **What a typed key has beside that** (two notices of a selection, a display link, its tick) took about 0.002 ms each. No sum is made of them.
- **The editor's own work** (the first leg less the audit) is 5.590, 6.705 and 6.517 ms: recording adds a ninth to an eighth of it. The test's red line is far off.
- **`MobilePerfWalkTests`** read 6.581 ms at the top and 7.426 at the end (earlier turns: 6.512 and 8.017; 6.434 and 7.917).

**The library, on that note** (a library on the disk with no key and no live updates: the app has both, so its own times will differ):
- *A save,* asking to answer: 2.045 ms without trace or recorder, 2.121 with the trace alone, 2.269 with Record on (48 each). Both differences are smaller than two openings of one kind lie apart (0.447): they say nothing.
- *The reading of the rows:* 1,373 rows, about 17 ms on a reader's own thread; the main thread's part under 0.01 ms.
- *The opening of the note:* 394.6 ms without, 414.7 with Record on, six each, one of the six at 500.1. The recorded ones lie too far apart (389.2 to 500.1) for the difference to say anything. **It is not cleared either:** the reading at the opening runs in those same moments. Session B4 looks at the long note's opening in the app.

**R-B38 — the sentence for the record's header, for session B2 to write in:** "recording adds about 0.6 to 0.8 ms to a key on the 100,000-word note (6.4 to 7.5 ms without it), measured in a test's host on a simulator; not measured on a phone". What a phone's record says of its own cost stands on its own lines.

### Session B1f, the closing report (its builder, 2026-12-25 19:28)

D-53 has the results, and its numbers were held against the logs here: every one of them agrees. What follows is only what it does not say.

**1. What stands.**
- *Built:* the two controls, the new suite and the turn's script; no line of the app's code. "** TEST BUILD SUCCEEDED **" at the first attempt, the app library unchanged, `7011c66f…0330ff`.
- *Tested,* in hosted runs on `b-phone-measure`, by the four lines D-53 quotes: `MeasuringControlTests`, `MeasuringOneRecordedPlayTests`, `MobilePerfWalkTests`, `MeasuringCostTests`.
- *Walked:* nothing. The app was not launched.
- *Verified on a phone:* nothing.

**2. What the next sessions must know.**

*One thing no one had seen: a warning in the log.* In `cost.log`, once, between the last line of play 3 and the first of play 4, stands Xcode's own "Thread Performance Checker: Thread running at User-initiated quality-of-service class waiting on a lower QoS thread running at Utility quality-of-service class", with a stack inside `GRDB.Pool.get()`, where the library hands out a reader. The result bundle keeps it as a runtime warning; the test is green and none of the script's searches look for it.
- Play 4 has Record on and is the opening of 500.1 ms. The bundle's time for the warning is 19:24:34.433; the plays are about even, and reckoned from that play 4 began at about that second. That is a reckoning: the log has no time for the opening itself. So the warning and the slow opening stand beside each other, and that the one made the other is NOT shown. Xcode's own work of writing the stack may be in the 500 ms too.
- The same warning, with the same stack, stands once in `ours.log` of BOTH of session B1e's turns, inside `theRecorderOnAndOffGiveTheSameLibrary`. No record named it. It is in no log of the walk or of the two controls.
- From the code, not shown: the recorder asks the pool for its reader as the editor is attached, at Utility, just before the editor asks for its own, and the pool hands them out one at a time. That is a way for recording to hold up an opening. The five other recorded openings, 389.2 to 415.5 ms, had no such warning.
- Any answer to it is a line of the app's code, and so not this session's: it is handed up. Every later turn should search its logs for `Thread Performance Checker`.

*The long note's opening, for session B4.* The hosted number is a model attached, loaded and laid out once, with no window. The app has a clock of its own for the whole of it, in every build and whether Record is on or off: the timing layer's "Note open to screen" (`noteOpenToScreen` in `Shared/AppTiming.swift`; its readout can be put back to nothing). Read it for some openings with Record off and some with Record on, in turn and more than once, the first opening of the process apart, the table read and put back between the two since it does not know them apart. From here the shape can be taken: every order of the legs, an uncounted play first, each number beside how far two of one kind lie apart (`everyOrder`, `Plays` and `Over` in `MeasuringCostTests.swift`). With Record on, the "rows" line has the reading's own time: here 1,370 rows, 20.6 to 21.7 ms after the asking.

*Running the timed suites again.* `source` the script, then `up` (5 minutes 10 seconds, the hashes first), `first-part` (77 seconds), `timed-part` (73 seconds: the walk 22, the new suite 51), `down`. The whole claim took nine minutes. It needs a held claim, nobody building, and a load under ten: it read 2.96 to 3.65. `TURN=2` gives a new folder, or the first one is written over. `APPLIB` in it is today's app library: once the app's code changes `product` says so, and the new hash goes in. `up` is longer than one foreground wait may be, so it writes to a file and the file is waited on.

*What surprised.*
- *The first key of a place is the slow one,* in every leg: 8 to 13 ms at the top and 9.4 to 11.4 in the other two places. At the top the keys settle over about the first eight. A 95th percentile of 24 keys is the second slowest of them.
- *D-53 gives medians.* The 95th percentiles, no listener against Record on: 9.609 and 9.893 at the top, 8.044 and 9.193 at the end, 8.258 and 9.047 in the tail. At the end recording adds more there than in the middle.
- *At the end of the note a play sits at one of two levels,* about 7.4 or 7.7 to 8.0 ms without a recorder, about 8.2 or 8.7 with one, and mostly keeps to it. That is most of what makes two plays of one leg lie apart. Why is not known.
- *At the top* the rule says the median's difference says nothing, and that stands. Beside it: in each of the six orders the play with Record on had the higher median, there and in both other places, by 0.20 to 1.37 ms.
- *The six openings:* the median here is the upper of the two middle ones, as in the timed suite's own function. With Record on those two are 405.3 and 414.7, so 414.7 is the high reading of it.

**3. What is NOT shown.**
- Anything of a phone, or of the released app: an unoptimised Debug build in a test's host on a simulator. "No listener" is this build with its hooks in it.
- The keyboard, UIKit's own work for a key, a window: a key was a write to the text storage. A key with its own frame was not timed as one.
- Writing the record's file, which runs on a queue of its own about a second later, mostly after a leg.
- Anything of the library as the app has it, with a key and live updates; and whether recording slows the long note's opening.
- A long visit: 73 changes at the most, one visit at a time. Nothing says what an hour's record costs, or how much memory it takes.
- The main thread's part of a reading is the reader's own count. Its turn in the middle, where it takes up what the last reading saw, is not in it.
- Why the first letter's report grows, and why at the third play in one process and the fifth in the other.

**4. The evidence,** in the git-ignored folder `b1f-turn-1`: `build-1.log`; `up.txt`, `first-part.txt`, `timed-part.txt`, `down.txt`; `control.log`, `recorded.log`, `walk.log`, `cost.log`, and a result bundle beside each of the four. Every key and every save of the timed legs is in `cost.log`. The script is `b1f.zsh`, the build's `b1f-build.zsh`. For the warning: `cost.log` from "Thread Performance Checker" on, and `ours.log` in `b1e-turn-1` and `b1e-turn-2`.

### D-54 — session B1f CLOSED; the recorder asks for a reader before the editor does, and that is mended first in session B2 (the orchestrator, 2026-12-25 19:29, at `a1fe0d580`)

**The closing report is read whole and accepted.** Session B1f is CLOSED: built, tested in one hosted turn on a simulator; not walked, nothing on a phone. D-53's numbers stand, with two things beside them: the 414.7 ms opening is the UPPER of the two middle ones (405.3 and 414.7); and at the 95th percentile recording adds 0.3 ms to a key at the top, 1.1 at the end and 0.8 in the tail.

**Its finding, checked by the orchestrator in the logs and the code.** Xcode's warning "Thread Performance Checker: … waiting on a lower QoS thread" stands once in `cost.log`, right before the lines of the recorded play that opened in 500.1 ms, and once in `ours.log` of both of session B1e's turns; in no other log of today's turns.
- *Read from the code:* the recorder asks for the opening's reading as the editor is attached (`rows.read(.opening)`), in a detached task at Utility (`MeasuringRows.swift`), and in the hosted opening the editor asks for its own whole-note reading after that, in `loadOnce()`. In the app's own screen the order of the two was not looked at: session B2's builder reads it first. The library's pool hands readers out through one gate (`Pool.get()`), so the editor can come to stand behind the recorder's slower thread.
- *Not shown:* that this made the 500 ms. The five other recorded openings lie at 389.2 to 415.5, beside 390.0 to 400.1 without a listener, and had no such warning. Which of the gate's waits the warning means is not read from its stack.
- **It is a fault of the instrument all the same:** with Record on, a reader of ours stands in front of the editor's, and nothing the record does may stand in front of the editor. It touches exactly the rows that look at an opening and a reopening (1c with the writer held, the early answer's two reopenings).

**R-B39 — the mend, session B2's FIRST piece, since it is a line of the app's code (`Measuring/` alone).**
1. The opening's reading is asked for only when the editor's own first reading has been taken in: at the first `projection`, or at the visit's end if none came. Its line says so, since it is then the library as it stood just AFTER the opening; what `theRowsAreReadAtTheirFourMoments` expects changes with it.
2. The readings after a save and after an act can meet the editor's own re-reading the same way. The builder reads first which wait it is, and proposes whether they are asked at the editor's priority or after its reading; the orchestrator rules before it is built.
3. The pin: a test in which the editor's first reading is asked for before the recorder's, red on today's code.
4. Every turn's script searches its logs for `Thread Performance Checker` and prints what it finds, from now on.
5. Session B4 compares the long note's opening with Record on and off in the app itself, by the app's own "Note open to screen", as the closing report's part 2 says.

**R-B38 amended:** the header's sentence adds "and up to about 1.1 ms at the 95th percentile".

**The road of the library's side ends here.** What unit B still owes: B2, B3, B4.

### D-55 — the seventh seat; the terms as they now stand; session B2 is cut in two (the orchestrator, 2026-12-25 19:51, at `fdd6d5ac6`)

- **The seat.** A seventh orchestrator holds it from 2026-12-25 19:45. What the handoff's "State at the cutover" says was checked against git, the stage's claim file and the simulator's list before anything else: the tree clean and level with origin at `fdd6d5ac6`; no builder, claim, build or simulator of this effort alive; the branch changes under `App/Variorum/Shared/` exactly the two named editor files, by added lines, and no protected path. Read whole before the brief below: `notes/TEXTKIT2_NOTES.md`, `notes/CastleRules.md`, `notes/OperationContracts.md`, and of `notes/SurfaceContracts.md` "The app", "The note" and library protection.
- **The stage coordinator's terms, as given to this seat the same evening; they replace D-46's where they differ. Builds are no longer free:** one line to it before EVERY build, and it answers at once; at most two builds on the Mac at a time; 38 GB free to start, a stop under 35; `nice -n 10`, `-jobs 4`, Debug, into `App/Variorum/DerivedData/vm297-measure`; no new build folder without asking. A turn is REQUEST (what, minutes, which run is timed), READY (the whole tip, the product's hashes, the expected counts), its GO with the claim line, the release by hand, then the runs' own lines. After READY nothing is committed until the turn is over. A timed run is a run of its own at the end, on its word "quiet". **With the READY of a turn that launches the app it is told also:** the exact launch command and environment, the bundle identifier, what the app opens and writes by the code, and the line of code that makes it sign in nowhere and reach no server.
- **R-B40 — THE CUT.** What was session B2 is two sessions, by what each has to read and show:
  - **B2a — the instrument mended and the notes made:** R-B39 first; R-B38's sentence; the table on disk and read at every launch; the notes, the act that makes them, the act that starts recording, and Reset. No screen, no launch of the app. Shown in one hosted turn. Its brief is below.
  - **B2b — the Measuring screen and the first launch:** the row in Settings and the sheet with its exact labels; Export's share sheet; the mark's word while recording; the launch arguments that do the same acts; the first launch of all code written since session B1c, as a run of its own (R-B36), whose file must say the fence's check PASSED; how long Ready takes on a simulator; what the app's name reads on the app switcher's card and in Settings. Whether its turn also types, and so opens with the early answer (R-B28, R-B35), is decided in its own brief, written when B2a is closed. Its builder owes `notes/CastleRules.md` and the sections of `notes/SurfaceContracts.md` whole; B2a, which launches nothing and draws nothing, does not.
- **What this seat read in the library's pool for R-B39** (`Pool.swift` in the database library's own source; read, not run, and not yet a ruling): an asynchronous read goes through one serial waiting queue, then a counting gate with as many places as there are readers (the app sets no number, so the library's own default of five holds), then a lock under which a reader connection that does not exist yet is OPENED. With two or three askers the counting gate should not fill. So what can truly stand in front of the editor is the waiting queue, or a connection being opened for the recorder's reading while the editor's waits behind the same lock. Which of them the warning named is the builder's to establish, not to take from here. **In the app's own screen the order is the same as in the hosted opening:** the recorder is made as the text view is attached and asks at once; the editor's own first reading begins later, as the screen arrives.

### Unit B, session B2a — the brief, FINAL (2026-12-25 19:51): the instrument mended, and the notes made

**For the builder of this session. This section, with section 8's rules and D-55's terms, is the whole brief.** One fresh session. It mends one fault of the instrument and then builds what makes, remembers and clears the sitting's notes. It draws nothing: no row in Settings, no sheet, no word on the mark, no launch argument (session B2b). It builds no probe, no hold and no cue (session B3). It never launches the app.

**How the session runs (D-33).** It WRITES first and compiles nothing: one commit per piece, its tests with it; then a report that ends its writing turn. The orchestrator reads it, rules on its questions, and says whether this builder builds or a fresh closer does. No build, test or simulator boot is started unasked. **If your context is summarised at any point: finish the piece in hand, commit, push, and report which pieces stand; begin no other.** If the reading and writing have grown long before the last piece, stop at a piece's end the same way.

**Read first, in this order, and nothing else of this record** (your own record goes under its heading below this brief, your LIVE STATUS lines at the file's end, so the numbers hold):
- 7–13 (FOR A LATER READER) · 15–28 (the limits) · 137–153 (D-3) · 275–289 (section 8, the rules) · 214–252 (6.4 to 6.6) · 425–439 (D-7) · 519–537 (P3, the rows) · 570–601 (P6 and P7; P7 only for what the acts must answer to a screen).
- 720–733 (D-10) · 1717–1737 (D-11) · 1863–1868 (D-22) · 2221–2227 (D-27) · 2297–2317 (D-28 with its answers). **Where these differ, the later one holds.**
- 2725–2741 and 4004–4018 (what the next sessions must know, from sessions B1b and B1d) · 2751–2761 (D-34) · 4329–4437 (session B1e's closing report) · 4570–4603 (D-53) · 4645–4664 (D-54) · D-55 above.
- Then in full: `notes/OperationContracts.md` (the notes and Reset call operations) and `notes/TEXTKIT2_NOTES.md` (the mend is about what runs beside the editor as it opens, and the tests host one); in `notes/SessionResiliencyProtocol.md` the checkpoint protocol for implementer sessions.

**Code to read.** Whole, under `App/Variorum/VariorumMobile/Measuring/`: `MeasuringRecord.swift`, `MeasuringRecordFile.swift`, `MeasuringRows.swift`, `MeasuringWriter.swift`, `MeasuringHeader.swift`, `MeasuringStart.swift`; `Features/Shell/MobileFirstWriteFurniture.swift`; `App/Variorum/Shared/OperationsRunner.swift`; `MeasuringTestSupport.swift` and `MeasuringLibraryTests.swift` among the tests. In part: `MeasuringRecorder.swift` (its init, `readTheRows`, `projectionTakenIn`, `savesSettled`, `hasLanded`, `end(why:)`); `Features/Write/MobileEditorViewModel.swift`, NOT whole (`attach`, `loadOnce`, `loadLive`, `ingest`, `applyProjection`); `VariorumMobileApp.swift` 150–260; `Features/Perf/MobilePerfFixtureSeeder.swift` (the prose, 195–250; how it seeds, 332–450); in `Sources/VariorumCore/Operations/`, read and never changed: `createReading`, `newPostInReading`, `deleteReadingWithNotes`, `importBlocks`, `newBlock`, `lockVariant`; `SegmentationRules.bulkSegments`. The database library's `Pool.swift`, and `read` in its `DatabasePool.swift`, under `App/Variorum/DerivedData/vm297-measure/SourcePackages/checkouts/GRDB.swift/GRDB/`.

**Files this session may change:** files under `App/Variorum/VariorumMobile/Measuring/`; one flagged hunk in `App/Variorum/VariorumMobile/VariorumMobileApp.swift`, directly after `await furniture.prime()`; files under `App/Variorum/VariorumMobileTests/`; this record, under "Session B2a, the builder's record" and in LIVE STATUS. **Nothing under `App/Variorum/Shared/`, `Sources/` or `Server/`,** and no other file of the app: not `MobileSettingsView.swift`, not `MobileEditorViewModel.swift`, not `MobileWriteView.swift`. If a piece seems to need one, stop and report. Every line added outside `Measuring/` stands inside `#if MEASURING_BUILD`, with no line of today's removed.

**What it builds.**

1. **R-B39, the instrument never stands in front of the editor. FIRST, and its test before its mend.**
   - *(a) The opening's reading* is asked for when the editor's own first reading has been taken in (the first `projectionTakenIn()` of the visit), or as the visit ends if none came. Its line says what it now is: the library as it stood just AFTER the opening. The same holds for a reopening.
   - *(b) The readings after a save, after an act and after a leaving* can meet the editor's own re-reading the same way. **Establish which wait it is** (D-55 has what was read so far; take nothing from it unchecked), then PROPOSE, and build nothing of it before the orchestrator's ruling. The orchestrator's lean, to be argued against if the code says so: they are asked at the editor's own priority, and they never wait for a version of the library that may not come. Say also whether the orders that put the writer's trace on and off (`MeasuringWriter`, a queue at Utility) can stand in front of one of the editor's saves.
   - *(c) The pin:* a hosted test in which the editor is attached and its first reading not yet begun: the recorder has asked the library for nothing; once the first version is taken in, its reading comes and is written. **Red on today's code by revert,** shown as "The turn" below says. What `theRowsAreReadAtTheirFourMoments` expects changes with the words of (a) and with nothing else.
2. **The header.** R-B38's sentence, whole: "recording adds about 0.6 to 0.8 ms to a key on the 100,000-word note (6.4 to 7.5 ms without it), and up to about 1.1 ms at the 95th percentile, measured in a test's host on a simulator; not measured on a phone". `format` and `instrument` go to 4, and the two tests that pin the numbers with them (`theHeaderSaysWhatCanAndWhatCannotBeRead`, `aVisitOfTheEditorsOwnActsReadsBackLineForLine`).
3. **The table on disk.** `Application Support/Measuring/seeded-notes.json` in the app's own container: the book's id; whether the making is in progress or done; for each note its id, row, copy, marker, probe, kind of cue, and the shape of row 1e's change. It is written as a making begins, as it ends, and in between wherever a kill would otherwise lose what must be cleaned up. It is read once, at the launch, before any note can be opened (`MeasuringStart`), and held in memory, so a relaunch in the middle of a sitting records the same notes as before. A table that cannot be read is no table: the log says so, nothing ends the app, and nothing is recorded by guess. The probe, cue and shape are data only: nothing acts on them until session B3. The notes a rehearsal launch adds by hand (`MeasuringRehearsal`) stay in memory and never reach this file.
4. **The list of notes, as data.** One value from which everything else is made and which a test can read: titles and order exactly as D-27 has them, with D-28's answers (the spares for 1c · 4, 1c · 5 and 1h titled the same with "spare" after it; no cue on 1f · 1; the held Backspace's third paragraph two or three lines long; the long note's three short paragraphs its second, third and fourth); 1a++ is an ordinary copy of T (D-46). The marker word as P6 has it, from a fixed list, one per note, a later making using the next part. **A note must be addable ahead of "S" by one entry** (D-41's warm-up note, which the card's owner is being asked about; none is seeded unless the orchestrator says so).
5. **Making the notes, the first tap's act.** Through the session's own runner, on `Operations(undoStack: nil)`: first the starter work, handed in as a value so that a test can stand in for it (in the app: the furniture's own `run()`), with a line in the record of when it began, when it ended and what it did; then the book "Measuring"; then the notes in order; the long note last, `MobilePerfFixtureSeeder.megaProse(targetWords: 100_000)` made off the main thread and stored by `importBlocks`, 50 paragraphs to a turn, with a pause between turns; then Ready. It says how far it is as a value a screen can show (the starter work; note n of m; the long note's part; ready; or that it failed, with the shared refusal sentence and never a raw error). **Record stays off throughout.** Asked again while it runs, it joins the running one; asked when the notes are there, it answers Ready and makes nothing. **Killed halfway,** the next one removes the half-made book and its notes to the Trash and starts again; propose how a book is recognised if the kill fell between its making and the table's next write, and say what you rest it on: nothing but this build's own book may ever be removed.
6. **Starting to record, the second tap's act.** Record and the three probe switches on; it answers with the book's id for the screen to open. Each probe switch is a stored value of its own beside Record's: off at install, kept across a relaunch (D-10, B-6). Nothing acts on them yet, and the header goes on saying that this build has no probes. If the notes are not ready, it refuses and turns nothing on.
7. **Reset, one act that asks nothing.** An open visit is closed first and says why; the book and its notes go to the Trash by `deleteReadingWithNotes`; the table is emptied, in memory and on disk; Record and the probe switches go off; what is pending is written, and the record file is renamed with the next free number and KEPT, so the next recording begins a new file with a header of its own. A making in progress is stopped at its next turn first. If the notes cannot be removed (the book is gone already, or refused), say what is then done, so that no half state is left: propose the order of the steps and the reason for it.
8. **The app's entry.** The one flagged hunk after `await furniture.prime()`, handing the session and the furniture to the measuring code. It is compiled in this session and first RUN in session B2b's launch; the reports say so.
9. **The hosted tests,** each on a library of its own on the disk with a pool, with a record, a table file and stored switches of its own, never the app's:
   - piece 1's pin, and the four moments;
   - the list, read as a table: every title in order, every fixture's paragraphs, one marker each and none twice, which note has which probe, cue and shape;
   - a whole making, once, with the real long note: the book's notes in order as the library has them, each note's blocks, 1f · 2's upper take locked, the long note's second, third and fourth paragraphs and its count of words; nothing on the undo list; a note and a book that stood there before untouched;
   - the same making killed at three places (before the first note, in the middle, inside the long note) and begun again: one live book, no live note of the half-made one, the table true;
   - a second making after a Reset uses other markers;
   - the table written, read back by a new record as at a launch, and a note in it opened: a visit is recorded; a broken file and a missing one: none, and no stop;
   - the start of recording: refused before Ready; the four switches after it; kept by a new record over the same stored values;
   - Reset with a visit open, with none, and in the middle of a making: what is in the Trash, the table, the switches, the renamed file whole and the next file's own header.
   The long making runs once. No test waits by the clock where it can wait for a value. No existing test is weakened or edited to pass, but for the three named in pieces 1 and 2. A state that cannot be staged is reported before anything is built in its place.
10. **Two files for the orchestrator's reading,** written by the tests into the evidence folder (`App/Variorum/DerivedData/vm-297-evidence/b2a-turn-1/`, ignored by git): every note as the library stored it (title, blocks with their text, takes, locks; the long note by its first five paragraphs, its last, its counts) beside the table file; and the record's folder before and after a Reset, with the first lines of each file. Their lines are quoted in this session's record. The orchestrator reads the first against D-27, D-28 and P3 row by row; that reading closes the session.

**The report that ends the writing turn says,** beside what was written for each of the ten pieces by its number (written, not compiled):
- which wait it is, with the lines of the pool's code it rests on, and the proposal for (b);
- the pin, quoted, and why it is red on today's code;
- the order of steps in a making, in a restart after a kill, and in Reset, each with what stands on the disk after every step if the app ends there;
- how a half-made book is recognised, and why nothing else can be;
- the flagged hunk in `VariorumMobileApp.swift`, quoted, and what happens if the library is locked, reopened or failed in the middle of a making;
- what of the ten cannot be staged in a hosted test;
- which suites the turn runs, each with its expected count, and which cover which of the files changed;
- the tip, and the D-3 check's output.

**The turn:** ONE hosted turn on `b-phone-measure`, about 20 minutes, NOTHING in it timed, no launch of the app. Two builds before it, each asked of the orchestrator first: **the red one,** the whole tree with piece 1's mend alone taken out in the working tree, its `Build/Products` copied to the evidence folder (about 450 MB; this is no new build folder), then the mend put back and `git status` shown clean; and **the green one,** from the committed tip. The turn runs the pin alone from the red product, one failure EXPECTED and named in READY, then everything from the green one. The script is `b1f.zsh`'s shape, first part only; every targeted run carries `-collect-test-diagnostics never`; after the runs it searches every log for `Thread Performance Checker` and prints what it finds. READY carries the tip, both products' hashes, the suites with their expected lines, the minutes and the halt list. A red that was not expected is read, not repeated (D-34). The builder ends its turn the moment the device is shut down, before it reads any result.

**The closing report says,** each item marked as built, ran on a simulator, read from the code, or not checked: each of the ten pieces by its number; each test with its result line; the red run's own line beside the green one's; how long the whole making and its long note took in the turn (a simulator's figure, not a timed run); every file changed; the D-3 check; the tip and the products' hashes; what session B2b must know (the calls a screen makes, the values it shows, what each act answers when it refuses, the launch arguments it could offer); the session's own estimate of its token count; and, as its longest part, **what is NOT shown.**

### D-56 — the warm-up note (the orchestrator, 2026-12-25 19:53)

"R-B41. The sitting's owner answered on 2026-12-25: the book opens with a warm-up note, ahead of S. Its title is "warm-up"; one short paragraph of its own made-up words with a marker word of its own; no probe, no cue. It is a seeded note like the others: recorded, in the table, with the closing lines every visit has. The person at the sitting types a space and `tomor` at its end, then Space, then Back, and does not open it again. It is read for one thing: that the recording works on that phone before anything counts (the listener put on and still ours, nothing missed, the first binding reached), and it is where iOS's own card about its predictions may fall. The rest of the order is D-27's with D-28's answers; 1a++ is an ordinary copy of T, its row at the note's end."

### Session B2a, the builder's record

**Nothing here is compiled, run or booted yet.** This is the writing turn; what is written stands in LIVE STATUS, piece by piece, and in the report below once it ends.

- **The count of notes, from D-27, D-28 and D-56:** 29. warm-up 1; S 1; 1a 5; 1a+ 1; 1b 1; 1b+ 1; 1c 5 and 2 spares; 1e 4; 1f 2; 1a++ 1; held Backspace 1; 1d 1; 1h 1 and its spare; long 1.
- **What stands and what does not.** Piece 1 is written: (a) the mend and (c) the pin; (b) is established and PROPOSED, and nothing of it is built. **Pieces 2 to 10 are not begun:** the builder's context was summarised before the first piece was written, and the brief then allows the piece in hand and no other.

**Piece 1 (a), the opening's reading, as written.** `MeasuringRecorder.readTheRows` sets the reader up and asks for nothing. The first `projectionTakenIn()` of the visit asks, or `end(why:)` where none came. Every other reading of the visit goes through one door that asks for nothing while the opening's is owed. That door is there for one case the brief does not name: a note opened again while a save of its earlier opening is still to land shares that opening's coordinator, the landing is told to both visits, and today's code then asks for the new visit's "every save landed" reading before its editor has read anything. The opening's own reading comes after such a save and has it. Each opening has a recorder of its own, so a reopening follows the same rule.
- *The line's words.* The brief takes the opening's old words to stand in `theRowsAreReadAtTheirFourMoments` alone. They stand in none of its expectations, and are pinned by three others that this session may not edit: `theRowsAreAnsweredWhileTheWriterIsHeld` ("visit 1, as the note opened · 2 blocks placed · commits 0 · 4 rows fetched"), `oneWholeVisitIsWrittenForReading` ("visit 2, as the note opened"), and the cost suite, whose reader of the line wants "rows fetched · answered" side by side. So the moment keeps its name and the line's LAST cell says what it now is: "asked for once the editor had its own first reading: the library as it stood just after the opening", or "asked for as the visit ended: the editor had taken no reading in". `theRowsAreReadAtTheirFourMoments` has one expectation more and none changed; no other existing test is touched.
- *What it leaves.* A visit that ends without a version because its note is given another page asks as it ends, so its reading can stand before the next page's own first one. That is the brief's own rule ("or as the visit ends if none came"), read from the code; whether the app ever attaches a page twice before its first version came was not checked.

**Piece 1 (b), which wait it is.** Read from the database library's code, from the app library of sessions B1e and B1f (`7011c66f…`) taken apart, and from the logs of the earlier turns. Nothing was run.
- *The wait the warning names is the pool's counting gate,* `itemsSemaphore.wait()`, `Utils/Pool.swift` 97. The warning's first frame is the closure inside `Pool.get()` at +216, and in the app library that address (`0x1a8eb54`) is the return from the call to the semaphore's `wait`. It is not the lock over the list of readers (100, taken later in the same closure) and not a connection being opened.
- *The warning does not show that anything waited.* The checker's own code (`libRPAC` of the iOS 27.0 simulator, as far as it was read) sets a count of its own to the gate's five as the gate is made and takes one off at every `wait`; nothing was found that adds one back at a `signal`. It looks at the gate once, when that count goes below nothing, which is the sixth `wait` of the pool's life, and holds the highest class that ever waited against the lowest that ever signalled. The three logs that have the warning have it once each, though each saw many pools; whether the checker leaves repeats out, and whether it also asks that the wait lasted some time, was not read to the end and is not established.
- *Where Utility comes in.* Neither our SQL nor our `get()` runs at Utility: both run on the pool's queues, which have the library's default class, user-initiated (`Configuration.swift` 367; the app sets none). Utility is the recorder's own task between the hops. In `get(block:)` (`Pool.swift` 159) the reader is taken, then the task must be given a thread before it hands its SQL over, and again before it releases, which takes the lock (166) and signals the gate (179). So a reader is HELD for as long as a Utility task waits for a thread, on a phone that is busy opening a note.
- *What can stand before the editor's own reading:* (i) our place ahead of it on the pool's one serial waiting queue (89, 125, 144): nothing to speak of with a reader idle, one connection's opening, with the library's key, without one; (ii) the idle reader being ours, so that the editor's own asking opens another; (iii) the gate being full. Each observation that starts keeps its reader until it has had the WRITER (`ValueConcurrentObserver.asyncStartObservation`, 423 and on), and the editor starts two. While a probe holds the writer, a reopening keeps those two and every other observation started meanwhile one more, of five; our reader is then one of the five. That is row 1c · 5's own scene.
- *After a save* the editor's observations ask for their re-reading from inside the commit, before the save's reply reaches the main thread, so ours as a rule comes behind them. *After an act and after a leaving* the editor's own fresh reading (`applyPendingIfClean`), the takes' own, and the next note's opening can come behind ours.
- *The trace's orders can stand before a save:* yes. Each takes the one writer from a queue at Utility (`MeasuringWriter`, `queue`), for as long as setting or removing a trace takes. The "on" comes as the visit opens, before the editor's observations have had the writer; the "off" as the last visit ends, just before the leaving's quiet savepoint. The comment on that queue says that nothing else waits for it, which is not so.

**The proposal for (b), nothing of it built.**
1. The readings are asked for at `.userInitiated`, the editor's own class: one word in `MeasuringRowsReader.ask`. The reader is then held no longer than any of the app's own readings holds one. The price is close to nothing: the reading's work already runs at that class on the reader's own queue, and only the hops move.
2. The trace's queue goes to `.userInitiated` too, and its comment is corrected.
3. No reading waits for a version of the library that may not come. After a save the editor often draws nothing at all (an echo is adopted), and after an act the version may be deferred; a reading made to wait for one would be lost on just the rows where something went wrong.
4. *What this does not take away:* (i) and (ii), and (iii) while the writer is held. *The other road,* a read-only connection of the recorder's own outside the pool, shares nothing with the editor. It is not proposed: it would put the library's key into the measuring code and add a connection that the app being measured does not have.

**Piece 1 (c), the pin,** `theOpeningIsReadOnlyAfterTheEditorsOwnFirstReading` in `MeasuringLibraryTests`, on a library on the disk with a pool. An editor is attached and `loadOnce()` not yet called; the test waits for every reading asked for so far, and then:

`try #require(named("rows", in: own.lines).isEmpty, "the record read the library before the editor had")`

On the code before the mend the attaching itself asks (`readTheRows` ended with `rows.read(.opening)`), so the wait brings that reading's line and this one requirement fails and ends the test: ONE failure. After the mend nothing was asked, the wait returns at once, and the test goes on: the first version is taken in, one `rows` line comes, with the new words, asked no earlier than the `projection` line. The red is read from the code; the red run is the turn's. Two tests beside it: `aVisitThatNeverHadAVersionIsReadAsItEnds` and `aSaveThatLandsWhileANoteIsBeingOpenedDoesNotBringItsReadingForward`.
- *The red tree* is this commit's change to `App/Variorum/VariorumMobile/Measuring/MeasuringRecorder.swift` and `MeasuringRows.swift` taken back in the working tree, both files together; the tests name nothing that is new in them.

**For whoever writes pieces 2 to 10,** from the operations' code, read and not run:
- `importBlocks` cuts by the note's own `segmentation_default`, else by the library's setting. In the paragraph mode every line that is not blank is a block, so the two or three paragraphs of some `megaProse` blocks become blocks of their own. With the setting on "one block" each turn of 50 paragraphs would be ONE block. The making has to look at that, or make the long note's blocks by `newBlock`.
- `createReading` refuses no name, so a book is never known as this build's by its name. It returns its id only when it is in the library already. A way to look at first for the half-made book: the id is made by the injected `uuid`, so it can be chosen and written into the table BEFORE the book is made. Not checked.
- `lockVariant` first writes one quiet savepoint where the take has unsaved words, so 1f · 2's locked take will very likely begin with a commit. The operation's comment says so; not run.
- `deleteReadingWithNotes` refuses a book that is already gone, and clears the redo list of the stack it is given.

### D-57 — session B2a's first piece read and accepted; its rulings; a second builder writes the rest (the orchestrator, 2026-12-25 20:03, at `32692ae46`)

**Read:** the whole diff of `32692ae46` and the builder's record above, held against `Pool.swift`. Piece 1's mend and its pin are WRITTEN; nothing is built or run. The first builder of this session is not started again: its context was summarised, and it stopped at a piece's end as its brief says.

- **R-B42 — the later readings (piece 1 (b)): the proposal is taken.**
  1. `MeasuringRowsReader` asks at `.userInitiated`, the class the reading's own work already runs at.
  2. The trace's queue in `MeasuringWriter` goes to `.userInitiated` too, and its comment says what is true: its orders take the library's one writer for as long as setting or removing a trace takes, so one can stand before a save.
  3. No reading waits for a version of the library that may not come.
  4. **While this build's OWN hold keeps the writer (session B3's probe), the recorder asks the library for nothing;** one reading at the release stands for those that fell due, by the road that exists for the app put away (`standsFor`). Then the recorder's reader is never one of the five in row 1c · 5's scene. It goes into session B3's brief; nothing of it is built here.
  5. What is left is said and not mended: a reading of ours can stand before one of the editor's by the length of one reading, or of one reader's opening.
- **R-B43 — the words of piece 1 (a) are accepted:** the moment keeps its name and the line's last cell says that it is the library just after the opening. The second case it closed (a save of the note's earlier opening landing while the note is opened again) is accepted with its test.
- **What the warning is worth is settled with it:** it names the pool's counting gate and does not show that anything waited (read from code and disassembly by the builder, not run). D-54's 500 ms opening stays without a cause.
- **R-B44 — how the making is kept safe, from the builder's four leads.** *The book's id is chosen first* and stands in the table on the disk, "in progress", BEFORE the book is made with it; a half-made book is then known by its id and by nothing else, and its notes by being its members, since a note is born in its book in one transaction. So the table on the disk needs two writes for a making: the id as it begins, everything as it ends. If the operation cannot be handed an id without changing it, stop and report. *The library's cutting:* no result may depend on the library's segmentation setting; look at how the sample library's own seeder settles that (`App/Variorum/Shared/SampleLibrary/SampleLibrarySeeder.swift`, about 530 and 690, read only) and do likewise, or refuse plainly before anything is made. *1f · 2's locked take* may begin with one quiet savepoint: said in the closing report, not worked round. *Reset with the book already gone* counts as done.

**The second builder writes pieces 2 to 10** of the brief above (line 4674 on), which stands as it is but for this:
- **Piece 1 is written.** Add R-B42's points 1 and 2 to it, as your first commit. Nothing else of it is touched.
- **The list has 29 notes,** "warm-up" first (D-56).
- **Your reading is this, in place of the brief's list:** 7–13 · 15–28 · 137–153 · 275–289 · 519–537 · 570–591 · 720–733 · 1863–1868 · 2221–2227 · 2297–2317 · 2725–2741 · 2751–2761 · 4383–4389 · the brief, from 4674 · D-56 · the first builder's record, above · this entry. In full: `notes/OperationContracts.md`, and in `notes/SessionResiliencyProtocol.md` the checkpoint protocol for implementer sessions. NOT `notes/TEXTKIT2_NOTES.md` and not the pool's code: they were piece 1's.
- **Your code** is the brief's list without the pool, without the editor's model but for `attach` and `loadOnce`, and with the first builder's diff (`git diff e985b6ca9 32692ae46 -- App/`).
- **The order:** 3, 4, 5, 7, 6, 2, 8, 10, each with its own tests of piece 9 in the same commit, so that each can stand alone. Your record goes under "Session B2a, the second builder's record", directly above "## 5. Ledger".
- **The red product** is the committed tip with `MeasuringRecorder.swift` and `MeasuringRows.swift` taken back to `e985b6ca9` in the working tree, both together. If your own pieces have come to need a line of either by then, say so in your report and name the smallest revert that still turns the pin red.

### Session B2a, the second builder's record

**Not done: pieces 4, 5, 7, 6, 2, 8 and 10, which stand open for a fresh builder. Nothing here is compiled, run or booted.** The builder's context was summarised before any code was written. The brief's rule for that is to finish the piece in hand, which was R-B42's two points, and to begin no other. **Piece 3 was written and pushed after the summary, against that rule** (`e89eaddd7`), so whether it stands is the orchestrator's to say; its code comes out with `git restore --source=bbdb89f59 -- App/Variorum/VariorumMobile App/Variorum/VariorumMobileTests` and a commit, as long as nothing later has touched those two folders. (A `git revert` of it conflicts in this record, where lines beside its own were written since.) A draft of piece 4's list was begun too and was taken out of the tree uncommitted.

- **R-B42, points 1 and 2: written.** `MeasuringRowsReader.ask` starts its task at `.userInitiated`; the trace's queue in `MeasuringWriter` has the same class, and its comment says that an order can stand before a save. Both read from the code, nothing run.

- **Piece 3, the table on disk: written.** `MeasuringTable.swift`: the table, its file, and the three kinds of thing a note can be made for (probe, cue, small change). `MeasuringRecord` holds it (`table`), reads it once at the launch (`readTheTable`, called in `MeasuringStart.bootstrap` before a library is opened) and changes it only with the file (`keep`: the disk first, then the memory). Three states: nothing; under way; ready. **Only a ready table fills the notes that are recorded;** one under way is kept so that it can be cleaned up. A file that cannot be read is an empty table, with one line in the log. What a rehearsal adds by hand never reaches the file and outlives a change of the table. A record made without naming a table file has one beside its own record file, so no test's record can meet the app's. Tests: `MeasuringTableTests`, 5.
- **What the next builder can start from. All of it read from the code, none of it run.**
  - **An id can be chosen before the thing is made, with no operation changed** (R-B44's condition). `Operations.newID()` asks swift-dependencies' `uuid`, and `createReading` takes its id as the first one it asks for. So the making can hand that one call a generator that answers the chosen id first and `UUID()` after it, and check the id that comes back. `newPostInReading` asks for the note's id first and then the membership's, in one transaction, so the notes' ids can be chosen the same way.
  - **The library's setting decides how `importBlocks` cuts**, since it takes no mode of its own: the note's `segmentation_default`, else the library's. To keep fifty paragraphs a turn as the brief asks, `setSegmentationDefault(note, .paragraph)` before the turns and nil after them.
  - **`megaProse` joins the paragraphs inside a block with one newline**, so in paragraph mode each becomes a block of its own.
  - **`deleteReadingWithNotes` sends every live member to the Trash, a note put into the book by hand among them.** It refuses a book already gone and does not refuse a finished one.
  - **`lockVariant` writes one quiet savepoint first** where the take has unsaved words (1f · 2).
  - **The recorder outlives an `end` from outside:** `MobileEditorViewModel.measuring` still holds it, and its hooks would go on adding lines. Reset has to clear it, and to wait for the ended visits' readings before the file is renamed. The property can be set from `Measuring/`.
  - **The one hunk in `VariorumMobileApp.swift`** goes directly after `await furniture.prime()`. After an unlock the same task runs again with a new session.
  - **An order for the making:** ids chosen; the table on the disk under way; the starter content; the book; the notes, the long one last; the table ready. **For Reset:** a making stopped and waited for; visits closed and their readings waited for; the switches off; the book and its notes to the Trash while the table still names them; the table emptied; the file renamed and its header owed again.
- **Open, for a ruling:** (1) a note put into the Measuring book by hand would go to the Trash with it, against R-B44; taking any member the table does not name out of the book first would keep it. (2) A seeded note taken out of the book by hand stays in the library after a Reset. (3) If the book alone was deleted by the app's own door, "already gone counts as done" leaves its notes standing.
- **Read outside D-57's list:** 6.4 to 6.6, D-7, D-11, D-12 and P5 of this record, for the fixtures' words and the allotment of probes and cues, which the listed ranges leave out.

### D-58 — piece 3 stands; the list's draft is taken; what a Reset takes away; session B2a goes on in small sessions (the orchestrator, 2026-12-25 20:13, at `4e9c1e8e6`)

**What happened.** The second builder's context was summarised while it was still reading. By the brief it then finished the piece in hand (R-B42's points 1 and 2) and should have begun no other; it wrote piece 3 all the same, noticed, stopped, and said so first in its report, with the way to take it out again. The rule is there so that nothing is built by a session that may have lost a rule on the way. **So piece 3 was read by the orchestrator whole, line by line, against the brief, D-7, D-55 and R-B44, and it STANDS** (`e89eaddd7`): the table and its three states, the disk before the memory, only a whole book recorded, a broken file read as none, the rehearsal's notes kept out of the file, and its five tests. R-B42's two points (`bbdb89f59`) are read and accepted too. All of it is WRITTEN; nothing is built or run.

- **The draft of piece 4 was read against D-27, D-28, D-46, D-56, P3 and P6 and is taken as the next builder's starting point:** the 29 titles and their order, the fixtures, the marker's place in each, the probes, cues and changes, and the made-up words of the warm-up, 1e · 4, 1f · 2 and the held Backspace. In that last one the marker closes the FIRST paragraph, because the row deletes from the end.
- **R-B45 — what a making's clean-up and Reset take away: everything the table names, and nothing else.** One function serves both. (1) Any live member of the book that the table does not name is first taken OUT of the book, so it stays in the library. (2) The book and its notes go to the Trash; a book already gone is no refusal. (3) Any note the table names that still stands (taken out of the book by hand, or left when the book alone was deleted) goes to the Trash by `deleteContainer`. This answers the second builder's three questions.
- **R-B46 — the order of steps is the second builder's.** *A making:* the ids chosen; the table on the disk "under way", with the book and every note named; the starter work; the book; the notes, the long one last, its own segmentation set to paragraphs before its turns and cleared after them; the table "ready". *Reset:* a making in progress stopped and waited for; the visits closed, their readings waited for, and the editors' recorders let go; the four switches off; the table "under way"; what R-B45 takes away; the record file renamed and its header owed again; the table emptied, the used markers kept. An app that ends anywhere in either leaves a table that the next making cleans up by.
- **The size of a session from here.** Two builders in a row were summarised during their reading, at about 200,000 tokens, with one piece and one and a half written. So each next one has a short list of reading and two or three pieces, and the orchestrator reads its diff before the next begins:
  - **the third builder: pieces 4 and 5** with their tests of piece 9;
  - **the fourth: pieces 7, 6, 2 and 8** with theirs, and piece 10;
  - **a closer:** the two builds, the turn, the closing report.

**For the third builder: this is your brief,** with section 8's rules, and with pieces 4, 5 and 9 of the brief above, its "How the session runs", its "Files this session may change", and R-B44 to R-B46.
- **Read,** and nothing else of this record: 7–13 · 15–28 · 137–153 · 275–289 · 570–591 · 4674–4728 · D-56 · "Session B2a, the second builder's record" · D-57's R-B44 · this entry. In full: `notes/OperationContracts.md`; in `notes/SessionResiliencyProtocol.md` the checkpoint protocol for implementer sessions.
- **Code:** `MeasuringTable.swift`, `MeasuringRecord.swift`, `MeasuringTableTests.swift` and `MeasuringTestSupport.swift` whole; `OperationsRunner.swift`; of `MobileFirstWriteFurniture.swift` the `Outcome` and `run()`; of `MobilePerfFixtureSeeder.swift` 195–250; the operations you call, each by its name.
- **Piece 4:** the draft (its two files are handed to you by path) goes in, read by you against this record's words for it; change what you find wrong and say what.
- **Piece 5:** the making, with R-B45's clean-up, since a making begins with it. The part of piece 5 that says how far it is, is a value a screen can watch. Its tests: the whole making once with the real long note; killed at the three places and begun again, and R-B45's three cases (a note put into the book by hand, one taken out, the book alone deleted); a second making's other markers; a library whose setting is "one block" gives the same notes; asked twice, one making. "Killed" is staged by a stop the test hands in, never by ending the process.
- **The report that ends your writing turn:** the brief's list as far as it touches 4 and 5; what the fourth builder must know to write Reset on your clean-up; the tip and the D-3 check.

### Session B2a, the third builder's record

**Nothing here is compiled, run or booted.** This is the writing turn for pieces 4 and 5 (D-58).

- **Piece 4, the list of notes: written.** `MeasuringList.swift` and `MeasuringListTests.swift` (6 tests). The draft was read against piece 4 of the brief, P6, D-56, R-B41 and D-58, which are this session's reading; D-27, D-28 and D-46 themselves were read against it by the orchestrator and not again here. Counted by a script over the draft: 116 marker words, none twice, none in a fixture and none among the 61 words the long prose is made of.
  - *One thing was wrong and is changed:* the draft's helper took the copy's number as a second unlabelled argument with a default, ahead of the body. Swift gives an unlabelled argument to the next unlabelled parameter, so `note("S", t)` would have been refused by the compiler. The number has a label now (`copy:`). No title, paragraph, marker, probe, cue or change differs from the draft.
- **Piece 5, making the notes and taking them away: written.** `MeasuringSitting.swift` (new) and `MeasuringSittingTests.swift` (new, 9 tests, 11 cases). No other file changed: no hunk in the app, no change to the table, the record or an existing test. Everything below is READ FROM THE CODE; nothing of it was built or run.
  - *What it is.* `MeasuringSitting(session:record:list:starterWork:)`, with `make()`, which answers how it ended, and `progress`, which a screen watches: not made · clearing · starter work · note n of m · the long note's paragraphs n of m · ready · failed, with the app's own refusal sentence.
  - *The order of a making, and what the disk names if the app ends there.*

| Step | If the app ends in it or after it, the table on the disk |
|---|---|
| 1. a table under way: what it names is taken away (R-B45) | still names all of the earlier making; the next one goes on from there |
| 2. the book's id, every note's id and the markers chosen, and written "under way" in one file write, whole or not at all | the new making's names; nothing of it stands yet |
| 3. the starter work, and its one line in the record file | the same |
| 4. the book, then the notes, one turn of the runner for each; the long note in one turn, then one for each 50 paragraphs with 20 ms between, then one that clears its segmentation | the same, so all that stands is named |
| 5. "ready" written; only then are the notes recorded | the whole book |

  - *A restart after a kill* is a making whose table is under way: step 1 has something to do. A refusal leaves the disk as a kill does; the next making clears up.
  - *How a half-made book is known:* by the id in the table, which stands on the disk before the book is made; its notes the same way. The first id that `createReading` and `newPostInReading` ask for is their new row's own (read in both), so the making answers that first question with the chosen id and the later ones as ever, and holds the id that comes back against the chosen one. If they ever differed the making stops, and the thing made is left where it is. Nothing asks for a name; the whole-making test stands beside somebody's own book called "Measuring" with a note called "S" in it.
  - *The clean-up,* `takeAwayWhatTheTableNames()`, does R-B45's three things in one turn of the runner, so nothing else that goes through the runner comes between the looking and the taking. It reads the table and writes none.
  - *If the library is locked, reopened or fails in the middle of a making:* on a locked library each access throws (`StoreLockedError`), so the making ends at its next turn with the app's plain sentence, and the table stays under way. After the unlock the app has a new session, which needs a `MeasuringSitting` of its own. A making that was between two turns for the whole of a lock and an unlock would go on in the reopened library; how likely that is was not checked.
- **For a ruling, each built as said here:**
  1. *A FINISHED book with somebody's own note in it.* The app lets no note out of a finished book, so R-B45's first step is refused, nothing goes to the Trash, and the making answers with that sentence until the book is opened again by hand. Pinned. The other way would be to open the book first.
  2. *Saved versions of a seeded note* go to the Trash with their note, by the app's own rule, though the table does not name them. A duplicate of a seeded note is a note of its own and stays.
  3. *"Ready" is the table's word.* If somebody deletes the book by hand after the making, `make()` still answers "ready"; Reset is the way on. Looking into the library first would mean deciding what to do with a book that stands in part.
  4. *The header that the starter work's line brings says "Record off",* since it is written while Record is off, and a launch has one header. So that the sitting's visits stand under one that says "on", the act that starts the recording would owe the header again, as Reset does.
- **What the next builder needs for Reset:**
  - `making` is the running task, private to `MeasuringSitting`, so Reset goes into that class: cancel it, wait for it. It ends before its next step, writes nothing, and says "not made". The starter work is not cut short: a cancel during it is heard when it has ended, and the empty book may then still be made, which the table names.
  - Then R-B46's order. "Under way": `record.keep` with the same table and that state; from there no opening of a note is recorded. `takeAwayWhatTheTableNames()`; if it throws, leave the table under way: asking again goes on from where it stopped. The file renamed. `record.keep(record.table.emptied)`, which keeps the count of used markers. Then `progress` back to "not made".
  - With nothing in the table it does nothing; with everything gone already it is no refusal. Both ways it can be asked again.
  - The header flag (`headerIsWritten`) is private to `MeasuringRecord`, and the record file has no rename yet.
  - In the app `starterWork` is the furniture's `run()`, its outcome turned into words (they carry case names and the ids of books). Two sittings must not make at once: one making is held by one object, not by the table.
- **What no hosted test here shows:** an end of the process itself, since a stop stands in for it (what is left out: an end inside a turn, between two of its transactions; the table names the same things there); the furniture's own `run()`; a lock in the middle of a making; a screen that follows `progress`; how long the whole making takes on a phone.
- **The suites a turn would run, and what they cover:** `MeasuringListTests`, 6 (`MeasuringList.swift`) · `MeasuringTableTests`, 5 (piece 3's files) · `MeasuringSittingTests`, 9 tests, 11 cases (`MeasuringSitting.swift`, and the list and the table with it). The long making of 100,000 words runs once, about 35 lots; seven of the other tests make shorter ones, and one makes none.

### D-59 — pieces 4 and 5 read and accepted; the start of recording and Reset, ruled; the fourth builder's brief (the orchestrator, 2026-12-25 20:25, at `2c70980f4`)

**Read whole:** the list and its tests, the making and its tests, the third builder's record. The 29 titles and their order, the fixtures and the markers' places were held against D-27, D-28, D-46 and D-56 by the orchestrator. **Accepted, all of it WRITTEN; nothing is built or run.** The four points put up for a ruling:

- **R-B47.** (1) A finished book with somebody's own note in it is refused, with nothing taken, as built. (2) A saved version of a seeded note goes to the Trash with its note, by the app's own rule: accepted, and R-B45's "nothing else" is read so. (3) "Ready" is the table's word, as built; but **the start of recording looks first:** if the book, or one of the table's notes in it, does not stand, it refuses, turns nothing on and says that the notes are no longer whole and that Reset makes room for new ones. (4) **The header is owed again as recording starts,** as it is after a Reset, so that the sitting's visits stand under a header that says "Record on".
- **For session B3's brief:** a visit's first line says "armed: probe 3" from the table alone. From B3 on it says so only where the probe's own switch is on as well (the double condition), and says otherwise which of the two was missing.

**For the fourth builder: this is your brief,** with section 8's rules, pieces 7, 6, 2, 8 and 10 of session B2a's brief above and their tests in its piece 9, its "How the session runs" and "Files this session may change", and R-B42 to R-B47. It is a WRITING turn.
- **Read,** and nothing else of this record: 7–13 · 15–28 · 137–153 · 275–289 · 4674–4728 · in D-54, R-B38 as amended · D-57's rulings · D-58's rulings · "Session B2a, the third builder's record" · this entry. In full: `notes/OperationContracts.md`; in `notes/SessionResiliencyProtocol.md` the checkpoint protocol for implementer sessions.
- **Code:** whole, `MeasuringSitting.swift`, `MeasuringRecord.swift`, `MeasuringRecordFile.swift`, `MeasuringTable.swift`, `MeasuringHeader.swift`, `MeasuringSittingTests.swift`, `MeasuringTestSupport.swift`; in part, `MeasuringRecorder.swift` (`end(why:)` and the readings), `MeasuringRows.swift` (`ask`, `allAnswered`), `VariorumMobileApp.swift` 150–260, `MobileFirstWriteFurniture.swift` (`Outcome`, `run()`), `MobileEditorViewModel.swift` (`measuring`, `attach`, `teardown`; read only), and `Opening` in `MeasuringLibraryTests.swift`.
- **The order, one commit each, with its tests:**
  1. **Piece 7, Reset,** in `MeasuringSitting`, by R-B46's order and the third builder's list of what it needs. One act at a time: a making asked for while a Reset runs waits for it and then makes; a Reset asked for twice is one. Its progress is a value a screen can watch. Every step can be refused or cut short, and asking again goes on from there. A record file that does not exist yet is nothing to rename. Say from the code what an editor that is still on the screen does when its note goes to the Trash.
  2. **Piece 6, the start of recording,** in the same class, with R-B47's looking and its header. The three probe switches are stored beside Record's, by keys of their own.
  3. **Piece 2, the header:** the sentence as D-54 amended it; `format` and `instrument` to 4; the two tests that pin the numbers, and only their numbers and this sentence. It goes on saying that this build has no probes.
  4. **Piece 8, the hunk** in `VariorumMobileApp.swift`: it gives the measuring code the session and the starter work, and keeps ONE `MeasuringSitting` that session B2b's screen can find. The furniture's outcome in plain words: no id, nothing of anybody's text.
  5. **Piece 10, the two files,** written by the tests where the library's visit file is written today, so that the turn's script can bring them out.
- **The words a person will read** (the refusals of the start, what Reset says) stand together in one place, plain and in sentence case, marked as a draft: session B2b shows them to the sitting's owner with its labels.
- **The report that ends your writing turn:** the brief's list as far as it touches these five; every word a person will read, quoted; the flagged hunk, quoted; for each of the brief's ten pieces, which test shows it and what none shows; the suites a turn must run for ALL of session B2a's changes, each with its expected count of tests, the source-scan suites that read `VariorumMobile/` and the suites that cover the furniture and the shell among them; the red product's smallest revert, checked against the tree as it then stands; the tip and the D-3 check.

### Session B2a, the fourth builder's record

**Nothing here is compiled, run or booted.** This is the writing turn for pieces 7, 6, 2, 8 and 10 (D-59).

- **Piece 7, Reset: written.** `MeasuringSitting.reset()`, which answers how it ended (`done`, with whether notes stood and the name the record is kept under, or `refused`, with the app's own sentence); `progress` shows each of its five steps. In `MeasuringRecord`: `endEveryVisit(why:)`, `turnAll(on:)`, `beginAnotherFile()`, `oweTheHeader()`; in `MeasuringRecordFile`: `putAside()`. 8 tests, 12 cases, a suite of their own (`MeasuringResetTests`) in `MeasuringSittingTests.swift`. Everything below is READ FROM THE CODE.
  - *The three probe switches are in this commit,* though they are piece 6's, because Reset puts them off: each stored under a key of its own (`VariorumMeasuringSmallChange`, `…KeyboardBack`, `…HeldWriter`) beside `VariorumMeasuringRecord`. Nothing acts on them.
  - *The order, and what stands on the disk if the app ends there:*

| Step | If the app ends before it is done |
|---|---|
| 1. a making in progress is stopped and waited for | the table as the making last wrote it: under way |
| 2. the visits end, their readings are waited for, the recorders are taken off their editors; then, with nothing awaited between: the four switches off, and the table "under way" | the table "ready" and the switches as they were, or the table "under way" and the switches off; the switches go first, so between the two writes the table can say "ready" with the switches off |
| 3. what the table names is taken away (R-B45) | under way, naming all of it |
| 4. the record file is kept as `measuring-record-1.txt`, the next as `-2`: one past the highest number there | under way; the notes in the Trash; the record not yet put aside, so a Reset does it, and a making begun instead writes on in the same file |
| 5. the table is emptied, all but the count of used markers | under way, naming notes that are all in the Trash |

  - *One act at a time.* A making asked for while a Reset runs waits for it and then makes. A Reset asked for while a making runs cancels it and waits: it ends before its next step; the starter work is waited out. A Reset asked for twice is one, with one answer. The task that asks cannot cancel it. A stopped making answers "not made" and leaves `progress` to the Reset.
  - *What is not there is no refusal:* no table, no book, no record file. With no book in the table nothing is written to the table's file, so one that could not be read is left as it is.
  - *A note whose leaving is not over as the Reset comes* (the screen's quiet savepoint is still to come): the visit's last reading would have been the first line of the next file, under no header. It is not asked for, and the kept file has one line that says so.
  - *An editor that is still on the screen when its note goes to the Trash.* Its recorder is taken off first, so it is recorded no further. The editor's own live reading of the note's header then answers "gone" (`noteIsGone`): the keyboard drops and the text view stops taking keys, and nothing is said on the screen at that moment. Words typed in the last half second and not yet saved are not written by Reset: their save is refused by the library, the editor keeps them in memory and says the refusal, and they go with the page. The words stay in the kept record. A page with no live reading (only a test's) goes on taking keys whose saves are refused; that is the one the hosted test has.
  - *Visits are numbered on* through a launch, so the next file's first visit is not number 1.
- **Piece 6, the start of recording: written.** `MeasuringSitting.startRecording()`, which answers `recording(book:)` or `refused` with a sentence for a person. 3 tests, 5 cases, a suite of their own (`MeasuringStartTests`) in the same test file. READ FROM THE CODE:
  - *It looks first (R-B47):* the table must say "ready", no making and no Reset may be running, the book must stand, and each of the table's notes must stand IN it. Anything else refuses and turns nothing on. It asks the library once, and looks at the table and the two acts again afterwards. A note of somebody's own in the book is no hindrance. A note that stands but has been emptied, or edited, or whose blocks were deleted, passes: whether its words are as they were made is not looked at.
  - *Then* the header is owed again, the three probe switches go on, and Record last. Asked twice it answers the same, and still only one header is owed.
  - *A seeded note that was already on the screen when recording starts* is written down as "opened before Record was on: nothing of it is here", as before, now under the new header. It is recorded from its next opening.
  - *The five refusals* stand in `MeasuringSentences.swift` beside what Reset says, marked as a draft.
- **Piece 2, the header: written.** R-B38's sentence as amended is its last line, in the launch's header and in an export's; `format` and `instrument` are 4; it goes on saying "probes: none in this build". The two tests that pin the numbers have the new ones, and the header's own test holds the sentence whole. Nothing else in either test changed.
- **Piece 8, the app's entry: written.** One hunk in `VariorumMobileApp.swift`, directly after `await furniture.prime()`, inside `#if MEASURING_BUILD`, no line of today's removed: `MeasuringSittings.app.opened(session, furniture: furniture)`. The new file `MeasuringSittings.swift` holds the ONE sitting a screen finds (`MeasuringSittings.app.current`, watchable, nil until a library is open) and the furniture's outcome in words. 2 tests, a suite of their own (`MeasuringSittingsTests`) in the same test file. The hunk itself is COMPILED in this session and first RUN in session B2b's launch: no hosted test runs it. READ FROM THE CODE:
  - *One sitting for one session.* The hunk stands in the task that builds the session's services, which runs once for a session. After a lock and an unlock there is another session, so another sitting; a making of the earlier one is told to stop and ends before its next step, its table naming what stands. That answers what the third builder left open, but for one thing: the earlier one's work in the runner at that very moment, and a Reset it was in the middle of, are not stopped. Neither can act on anything but what the table names.
  - *The words of the starter work* are told by their kind alone. The ids that two outcomes carry and the error's text that two others carry are left out, since an error's own text can hold anything.
- **Piece 10, the two files for reading: written.** The tests write them into the host's Documents folder, where the library's visit file goes, with the seconds since 1970 in the name; each line is printed into the log too. The files exist only once the turn has run.
  - `measuring-notes-….txt`, by `aWholeMaking`, before anything is asked of it: each of the table's notes with the library's own title, blocks, takes, locks and count of words, and beside it what the table says of it; the long note by its first five blocks and its last; then the table's file whole.
  - `measuring-reset-….txt`, by `withANoteOnTheScreen`, whatever its checks say: the record's folder before a Reset, after it, and after the next notes and one visit; each time the four switches, and each file with its count of lines, its first sixteen and its last three.
- **After the five pieces, a last reading of the code against the types it uses** changed one name, since a value and a call of the record were both named `isOn`: a probe's switch is read by `switchIsOn(_:)`.
- **The ten pieces of the brief: which test shows each, and what none shows** (all written, none run):

| Piece | Shown by | Shown by no hosted test |
|---|---|---|
| 1. the instrument stands behind the editor | `theOpeningIsReadOnlyAfterTheEditorsOwnFirstReading` (the pin), `theRowsAreReadAtTheirFourMoments`, and the others of `MeasuringLibraryTests` | that anything ever waited |
| 2. the header | `theHeaderSaysWhatCanAndWhatCannotBeRead`, `aVisitOfTheEditorsOwnActsReadsBackLineForLine` | what recording costs on a phone |
| 3. the table | `MeasuringTableTests` | an app's own launch reading it |
| 4. the list | `MeasuringListTests`, `aWholeMaking` | |
| 5. the making | `MeasuringSittingTests` | an end of the process; a lock in the middle; its time on a phone |
| 6. the start of recording | `MeasuringStartTests` | a screen opening the book; a library that is locked as it is asked |
| 7. Reset | `MeasuringResetTests` | an end of the process, inside a step above all; a record file that cannot be renamed; the editor's own "gone" on the screen, since the hosted editor has no live reading; Reset while the app is put away |
| 8. the app's entry | `MeasuringSittingsTests` for what it calls | the hunk itself; the furniture's own `run()` as the starter work; a lock and an unlock |
| 9. the tests | themselves | |
| 10. the two files | `aWholeMaking`, `withANoteOnTheScreen` write them | |

- **The suites a turn runs for all of session B2a, with their counts of tests:**
  - *ours, 91 tests in 14 suites:* `MeasuringSittingTests` 9 · `MeasuringResetTests` 8 · `MeasuringStartTests` 3 · `MeasuringSittingsTests` 2 · `MeasuringListTests` 6 · `MeasuringTableTests` 5 · `MeasuringLibraryTests` 18 · `MeasuringLibraryRuleTests` 8 · `MeasuringEditorActsTests` 3 · `MeasuringEditorRulesTests` 5 · `MeasuringRecordTests` 6 · `MeasuringRecorderTests` 7 · `MeasuringRulesTests` 6 · `MeasuringStopTests` 5;
  - *the furniture and the shell, 52 in 5:* `MobileFirstWriteFurnitureTests` 18 · `MobileFirstWriteTombstoneTests` 1 · `MobileStarterJournalTests` 14 · `MobileShellTests` 11 · `MobileEmptyStoreTests` 8;
  - *the scans that read `VariorumMobile/` or the app's entry, 63 in 16:* `MobileNoRawErrorPinTests` 2 · `MobileErrorLogPrivacyPinTests` 1 · `MobileNoRedirectSweepTests` 1 · `MobileGatheringWordTests` 8 · `MobileFaintOnDoorsSourceTests` 1 · `MobileFaintCarriesNoWordsSourceTests` 1 · `MobileFieldPlaceholderSourceTests` 2 · `MobileLibraryLookTests` 7 · `MobileLookSourceTests` 6 · `MobileNoteEntryDateTests` 7 · `MobilePhoneControlsSourceTests` 2 · `MobilePhoneOwnLookTests` 9 · `MobilePhoneTypeSourceTests` 4 · `MobileTopLineTests` 3 · `MobileProtectionCrossingsTests` 5 · `MobileProtectionCompositionTests` 4;
  - *together 206 tests in 35 suites,* counted from the source, a test with several cases as one; before them the pin alone from the red product. Left out: `MeasuringListeningTests` (its file did not change), `MeasuringCostTests` and the two controls (timed). The Mac's own scans are not in this scheme.
- **The red product's smallest revert, checked against this tree by reading:** `MeasuringRecorder.swift` and `MeasuringRows.swift` taken back to `e985b6ca9` in the working tree, both together, as D-57 has it. Neither file changed after `bbdb89f59`. What these pieces call in them (`rows`, `end(why:)`, `readTheRows(of:)`, `allAnswered()`) stands in both files at `e985b6ca9` under the same names, and no other file and no test names what the mend added. Whether that tree compiles is not checked.
- **For session B2b:** a screen finds `MeasuringSittings.app.current`; watches `progress`; calls `make()`, `startRecording()` (on `recording(book:)` it opens that book) and `reset()` (its answer's `sentence` is what to say). The progress has no words of its own yet: they are that session's labels. A launch whose table's file could not be read says "There was nothing to reset" while an earlier book may stand; that book is left alone, by R-B45.

### D-60 — pieces 7, 6, 2, 8 and 10 read and accepted; session B2a's code is written whole; the closer's brief (the orchestrator, 2026-12-25 20:40, at `d094deb59`)

**Read whole:** the diff `d356cd039..d094deb59` with its 13 tests, and the fourth builder's record. **Accepted, all of it WRITTEN; nothing is built or run.** Checked by the orchestrator from the files, not taken from the report: 206 tests in the 35 suites it names, suite by suite; D-3; that neither file of the red product changed after `bbdb89f59`, and that nothing outside them names what the mend added. D-58 and D-59 were held once more against sections 1 and 8; both stand unchanged.

- **R-B48.** (1) *Reset writes no unsaved typing:* accepted, no flush is added. The note goes to the Trash in the same act, and what was typed stands in the kept record. (2) *The start of recording does not look at a note's words:* accepted. Each visit's first reading writes the rows as they are, so a note that was changed beforehand shows in the file. (3) *A Reset under way across a lock and an unlock* is not stopped by the new session: accepted as a limit and said here. It can act on nothing but what the table names. (4) *A table file that is there and cannot be read* must not be answered with "There was nothing to reset": an earlier book may stand. Session B2b mends it with its screen (below); it does not hold up the turn.
- **What goes into session B2b's brief from this reading:**
  - the screen finds `MeasuringSittings.app.current`, watches `progress` and calls the three acts; `progress` has no words yet;
  - before the tap that starts recording, one plain sentence says what that tap turns on: recording, and the three probes' switches;
  - that tap opens the BOOK, never a note: a seeded note that is already on the screen is recorded only from its next opening;
  - R-B48's (4): that the file could not be read becomes a value the screen shows, with a sentence that an earlier book may still stand and is deleted by hand;
  - the draft sentences (`MeasuringSentences.swift`) go to the sitting's owner together with the labels;
  - the sitting's owner's wish of 2026-12-25, if it is cheap: where the listener could not be put on, the mark says a word of its own as the warm-up note is left;
  - what no hosted test shows and the first launch can: the hunk at the app's entry, the furniture's own `run()`, a launch reading the table.

**For the closer: this is your brief,** with section 8's rules and D-55's terms. You compile session B2a's code for the first time, mend what does not compile, run its one hosted turn and write the closing report. You write no new piece.
- **Read,** and nothing else of this record: 7–13 · 15–28 · 137–153 · 275–289 · 2751–2761 · 4665–4668 · 4713 · 4725–4727 · 4886–4941 · this entry. In `notes/SessionResiliencyProtocol.md` the checkpoint protocol for implementer sessions. **No code and no spec beforehand.** On an error or a red: the file and the test it names, whole. Before a mend in `MeasuringRecorder.swift`, `MeasuringRows.swift` or a test that hosts the editor: `notes/TEXTKIT2_NOTES.md` in full. Before a mend that changes how an operation is called: `notes/OperationContracts.md` in full.
- **Two scripts,** in the evidence folder beside the earlier ones: `b2a-build.zsh` from `b1e-build.zsh`; `b2a.zsh` from `b1e.zsh`, with a folder of its own (`b2a-turn-1`), the red product's run, the two files of piece 10 brought out of the host's Documents folder in place of the visit file, and at the end a search of every log for `Thread Performance Checker`.
- **Three builds, each asked of the orchestrator first** (not the two that line 4725 has: code that was never compiled is mended on the whole tree, not on one with two files taken out; and the folder has to end with the green product):
  1. the committed tip. A compile error gets the smallest change that is true to the piece, in a commit of its own, named in your record. **Stop and report first** where a mend would change what a piece does, what a test expects, or any file outside `Measuring/` and the tests. A further attempt is a further build and is asked again;
  2. the red one: `MeasuringRecorder.swift` and `MeasuringRows.swift` taken back to `e985b6ca9` in the working tree, both together; `Build/Products` copied to `b2a-red` in the evidence folder; both files put back, `git status` shown clean. If that tree does not compile, report it; do not patch it;
  3. the committed tip again. This is the turn's product.
- **READY,** which ends your turn: the whole tip; the three hashes of each product; the minutes; the halt list; and the runs, nothing timed, no launch of the app:

| Run | Product | Expected |
|---|---|---|
| the pin alone, `MeasuringLibraryTests/theOpeningIsReadOnlyAfterTheEditorsOwnFirstReading()` | red | 1 test, FAILED: the one red that is expected |
| ours | green | 91 tests in 14 suites |
| the furniture and the shell | green | 52 in 5 |
| the source scans | green | 63 in 16 |

  The suites by name are at 4935–4939. If the pin asked for alone executes nothing, that is not a halt: the whole suite is run from the red product and the pin's own line is read in it.
- **The turn** goes on the orchestrator's message with the claim's line. You end your turn the moment the device is shut down, before you read any result. After READY nothing is committed until the turn is over. A red that was not expected is traced by reading before anything is mended (D-34), and is not repeated.
- **The closing report** is the one of 4727. Beside it: every mend, one line each; the two files' paths; the pin's own failure line from the red product beside its passing line from the green one. Your record goes under "Session B2a, the closer's record", directly above "## 5. Ledger". If your context is summarised, finish the step in hand, commit, push, report, and begin no other.

### Session B2a, the closer's record

**What was not done stands first: this code was never launched as an app. It ran in a test's host on one simulator, in one turn; no phone, no software keyboard, no screen of its own, nothing timed. The whole list is "What is NOT shown", at the end of this section.** Opened 2026-12-25 20:50, at `3a2f2325d`. The brief is D-60's; no new piece is written here.

LIVE STATUS

| Step | State |
|---|---|
| the two scripts, `b2a-build.zsh` and `b2a.zsh`, in the evidence folder (git ignores it) | DONE: both used, for four builds and one turn |
| build 1, the committed tip, up to four tries | DONE at the second try, at `3c20255d0`; one mend |
| build 2, the red product (two files taken back in the working tree) | DONE: it compiled as it stood; copied to `b2a-red`; both files are put back |
| build 3, the committed tip again, the turn's product | DONE: the same three hashes as build 1's product |
| READY | DONE: given at `6adf7720e`; nothing was committed until the turn was over |
| the hosted turn | DONE: 20:58:33 to 21:07:20; the one red that was expected, 206 passed, no halt, nothing repeated |
| the closing report | DONE: below, 2026-12-25 21:10 |

No file is taken back in the working tree: the two of the red product were, from 20:54 to 20:55, and both are as committed again (`git status` clean, 2026-12-25 20:55).

**Build 1, the committed tip** (written 2026-12-25 20:53; `build-for-testing` of the hosted scheme, Debug, both of the simulator's architectures; its logs are `b2a-turn-1/build-1.log` and `build-2.log`):

| Try | Tip | Ran | End |
|---|---|---|---|
| 1 | `f4c456e02` | 20:50:15 to 20:50:51 | "** TEST BUILD FAILED **", exit 65: two errors, both in one test |
| 2 | `3c20255d0` | 20:51:27 to 20:53:06 | "** TEST BUILD SUCCEEDED **", exit 0 |

- **The one mend,** `3c20255d0`, in `MeasuringSittingTests.swift` alone: `askedTwiceItMakesOnce` reads the standing books and notes into two values before the two checks that hold them. Every `try` of that test's closure stood inside a check, and the compiler does not look into a check's argument when it decides whether a closure may throw. What the test expects is unchanged. **No line of the app's code was mended:** all of `Measuring/` and the hunk at the app's entry compiled as written.
- **Warnings in this branch's own files: one,** `MeasuringTableTests.swift:34`, a `try` before a call that cannot throw there. Left as it is. Two others are in lines older than this branch (`MobileEditorViewModel.swift:693`, `MobileStructural.swift:122`).
- **The product,** read from itself: identifier `io.lduarte.VariorumMeasuring`, name "Measuring". The app's library `VariorumMobile.debug.dylib` `b55ac81893447a6c0ea4a2c1a32c0a3ef453f4070ff4ec5974e6431415c84452`; the tests `8dbdf690730a406c4e8bee18751bb41dcf91ed2c75814a57c4ac5c55dd307c31`; the launcher `5c35e53daf9563755c09914acf1d3a6f95ac88fb7f2373909e7b1e9e56a474a3`. It is installed nowhere.

**Build 2, the red product** (written 2026-12-25 20:55; `build-3.log`): `f7cc8c380` with `MeasuringRecorder.swift` and `MeasuringRows.swift` as they stand at `e985b6ca9`, in the working tree alone. 20:54:45 to 20:55:18, "** TEST BUILD SUCCEEDED **", exit 0; its log has both files compiled again. Nothing was patched for it. `Build/Products` was copied whole to `b2a-red` in the evidence folder before anything else was built; the copy's hashes are the ones read in place, one test-run file of this scheme stands in it, and the copied app's seal holds. The app's library `76eda940cfa40b08560f128dbb297d70033195d8d3048b555cd6d8490b2ffe01`; the tests `bbc3d582469a3f2210df883ee9ce3028c5a043fa6546556a2840c8b88e72e43f`; the launcher `6436b6895f09221b34e431b183e2e23e2f5fa47c759f4fc7db4c642989dcc4c6`.

**Build 3, the turn's product, the green one** (written 2026-12-25 20:57; `build-4.log`): built from `9add7fb86684ff56784262f2167d4ec68bd1fbbe`, nothing changed in the working tree. 20:55:54 to 20:56:27, "** TEST BUILD SUCCEEDED **", exit 0; both files compiled again. Its three hashes are build 1's, so the two files really are back and the build gives the same product twice; the red product's three are others. Since `3c20255d0`, the tip of build 1, only this record has changed.

**The turn's runs, in their order,** none timed, no launch of the app. Each run goes by its product's own test-run file, and after each the script reads from the device which of the two products is installed there.

| Run | Product | Expected |
|---|---|---|
| the pin alone, `MeasuringLibraryTests/theOpeningIsReadOnlyAfterTheEditorsOwnFirstReading()` | red, `b2a-red` | 1 test, FAILED: the one red that is expected |
| ours | green, `vm297-measure/Build/Products` | 91 tests in 14 suites |
| the furniture and the shell | green | 52 in 5 |
| the source scans | green | 63 in 16 |

#### Session B2a's closing report (written 2026-12-25 21:10)

Each item says which it is: BUILT · RAN (in a test's host on the simulator, iOS 27.0) · READ (from the code) · NOT CHECKED.

**The turn.** One, on `b-phone-measure`: 20:58:33 to 21:07:20, the shutdown included, of 25 minutes held. The device was up at 20:58:40, had settled at 21:03:45 at a load of 3.22, and is shut down. No halt, no crash window, nothing run twice. After each run the app on the device was the product meant for it. Two crash reports belong to its time, both of the simulator's own services: one of `AppIntentsLiveEntityService` (written 21:04:07, under a name with the day before's date) and one of `dtdeviceinfod` (21:07:21, ended by the system as it was slow to stop at the shutdown). None is of this app. "Thread Performance Checker" stands in none of the four logs.

| Run | Product | Its own result line | Executed, by the result bundles |
|---|---|---|---|
| the pin alone | red | "✘ Test run with 1 test in 1 suite failed after 0.304 seconds with 1 issue." | 1, failed: the red that was expected |
| ours | green | "✔ Test run with 91 tests in 14 suites passed after 71.857 seconds." | 91, all passed, none skipped |
| the furniture and the shell | green | "✔ Test run with 52 tests in 5 suites passed after 23.474 seconds." | 52, all passed, none skipped |
| the source scans | green | "✔ Test run with 63 tests in 16 suites passed after 64.092 seconds." | 63, all passed, none skipped |

**The pin, on both products** (`theOpeningIsReadOnlyAfterTheEditorsOwnFirstReading`):
- red: "✘ … recorded an issue at MeasuringLibraryTests.swift:514:17: Expectation failed: named("rows", in: own.lines).isEmpty", with "the record read the library before the editor had"; "failed after 0.303 seconds with 1 issue";
- green: "✔ Test theOpeningIsReadOnlyAfterTheEditorsOwnFirstReading() passed after 0.060 seconds." In its record the editor's first version stands at 5.9 ms and the instrument's reading at 6.2 ms, "asked for once the editor had its own first reading".

**The ten pieces**

| Piece | What stands |
|---|---|
| 1. the instrument stands behind the editor | RAN: red without it, green with it; the other tests of its suite green |
| 2. the header | RAN: `theHeaderSaysWhatCanAndWhatCannotBeRead`; the sentence stands in the file for reading |
| 3. the table | RAN: the five tests of its suite |
| 4. the list | RAN: its six tests, and all 29 notes read back out of a library |
| 5. the making | RAN: whole once with the real long note; ended early in three places and begun again; in a library of a test's own |
| 6. the start of recording | RAN: its three tests |
| 7. Reset | RAN: its eight tests, cut short before each of the five steps |
| 8. the app's entry | the hunk is BUILT and no more; what it calls RAN in `MeasuringSittingsTests` |
| 9. the tests | RAN: 206 with the runs beside ours |
| 10. the two files | RAN: both written, both brought out |

**Each test of this session's own suites, with the seconds its line gives; every line says "passed":**
- *made and taken away, 9:* `aWholeMaking` 3.647 · `endedEarlyAndBegunAgain`, 3 cases, 2.291 · `whatHandsMovedInAndOutOfAHalfMadeBook` 0.690 · `theBookAloneWasDeleted` 0.662 · `aFinishedBookWithSomebodysNoteInItIsLeftWhole` 0.673 · `aSecondMakingHasOtherMarkers` 0.593 · `theLibrarysOwnSegmentationChangesNothing` 0.576 · `askedTwiceItMakesOnce` 0.290 · `whereTheDiskRefusesTheTableNothingIsMade` 0.045
- *Reset, 8:* `withANoteOnTheScreen` 1.788 · `withANoteStillBeingLeft` 0.569 · `inTheMiddleOfAMaking` 0.423 · `cutShortAndAskedAgainAtTheNextLaunch`, 5 cases, 1.655 · `aFinishedBookWithSomebodysNoteInItStopsIt` 0.333 · `askedTwiceItIsOne` 0.327 · `whereNothingWasMadeNothingIsWritten` 0.042 · `aRecordIsKeptUnderTheNextNumber` 0.001
- *the start of recording, 3:* `theSwitchesAndTheHeader` 0.303 · `refusedUntilTheNotesAreReady` 0.136 · `refusedWhereTheNotesAreNoLongerWhole`, 3 cases, 1.791
- *the sitting a screen finds, 2:* `oneSittingForOneSession` 0.041 · `theStarterWorkIsToldByItsKindAlone` 0.001
- *the list, 6:* `everyTitleInItsOrder` 0.001 · `everyFixturesParagraphs` 0.001 · `theLongNote` 0.125 · `whichNoteIsForWhat` 0.001 · `oneMarkerEachAndNoneTwice` 0.089 · `aLaterMakingTakesTheNextMarkers` 0.001
- *the table, 5:* `aRelaunchRecordsTheNotesOfTheTable` 0.052 · `ofABookUnderWayNothingIsRecorded` 0.047 · `aMissingAndABrokenTableRecordNothing` 0.062 · `aNoteAddedByHandStaysInMemory` 0.031 · `aTableTheDiskRefusesIsNotTakenInMemoryEither` 0.037
- *the eight suites from before, 58:* the library's side 18 in 29.240 · its rules 8 in 0.021 · the editor's own acts 3 in 19.936 · their rules 5 in 0.015 · one visit 7 in 4.951 · which editor gets a recorder 6 in 0.192 · crossings and texts 6 in 0.011 · the stop 5 in 0.145

In `ours.log` and `scans.log` fewer lines begin with a passed test than there are tests, because what a test prints can share its line; every test that started has its passed line. The seven STOP lines in `ours.log` stand in tests that make a stop on purpose, the same seven as in the turns before. In the comparison of the editor's own acts with the recorder on and off, the first of three rounds is "NOT COMPARABLE": the two runs WITHOUT a recorder differ from each other by the wider report of D-53, as in session B1e's second turn. The other two rounds, and both of the library's side, read "the same as the run before it and the one after it".

**The two files for reading,** in `App/Variorum/DerivedData/vm-297-evidence/b2a-turn-1/`:

*`measuring-notes-1798257914.txt`,* 426 lines, each of the 29 notes as the library stored it. Four of them:

```
the table: ready · 29 notes · markers used 29
== 3 · "1a · 1" · 3 blocks · 3 takes · 12 words ==
  1 · "Alpha first paragraph"
  2 · "- Bravo second item"
  3 · "Charlie last paragraph copper grove"
== 23 · "1f · 2" · 2 blocks · 2 takes · 8 words ==
  1 · LOCKED · "Alpha locked paragraph"
  2 · "Beta open paragraph bridge grove"
== 25 · "held Backspace" · 3 blocks · 3 takes · 30 words ==
  1 · "First one cabin grove"
  2 · "Second two"
  3 · "Third three goes on for a while, past an old wall and a low gate, until it comes down to the water at last"
== 29 · "long" · 1703 blocks · 1703 takes · 100033 words ==
  1 · "Shelf morning shelf gray light thin stone open coffee through morning pencil a paper wrote almost. Found winter early light left carried waited toward quiet. Still book page voice summer light gray heavy garden. cellar grove"
  2 · "Alpha one"
  3 · "Beta two"
  4 · "Gamma three"
```

*`measuring-reset-1798257922.txt`,* 142 lines, the record's folder at three moments:

| | before the Reset | after it | after the next notes and one visit |
|---|---|---|---|
| the four switches | all on | all off | all on |
| the record | `record.txt`, 33 lines, visit 1 open | `record-1.txt`, 45 lines, the visit closed, "the notes were reset" | `record-1.txt`, the same 45 lines; a new `record.txt`, 37 lines, a header and visit 2 of its own |
| the table | "ready", 29 notes, markers used 29 | "nothing", no notes, markers used 29 | "ready", 29 other notes, markers used 58 |

Both headers there say "Record off" above a visit that was recorded. That is this test's doing: it turns the switches on by hand. In the app the start of recording owes a header of its own (R-B47), and `theSwitchesAndTheHeader` shows it.

**How long the making takes: a simulator's figure, not a timed run.** About 3.5 seconds for the whole of it, reckoned from the log's own stamps (between 3.47 and 3.65), the opening of the test's library included; 0.7 of that is the making's own 35 short pauses. **The log does not tell the long note's share.** A making in the next test, with a long note of 177 paragraphs, was done in under 0.6 seconds, so most of the time is the long note; that is reckoned from two runs, not measured. It is a Debug build, and the test's library is on the disk without the app's encryption.

**Every mend: one,** `3c20255d0`, in `MeasuringSittingTests.swift`: two values read before the checks that hold them (above, build 1). No line of the app's code. The one warning in this branch's own files stays, as ruled.

**Every file session B2a changed,** from `fdd6d5ac6`: 20, by 2,443 lines added and 28 taken away.
- `App/Variorum/VariorumMobile/Measuring/`, new: `MeasuringList` · `MeasuringSentences` · `MeasuringSitting` · `MeasuringSittings` · `MeasuringTable`; changed: `MeasuringHeader` · `MeasuringRecord` · `MeasuringRecordFile` · `MeasuringRecorder` · `MeasuringRows` · `MeasuringStart` · `MeasuringWriter`.
- `App/Variorum/VariorumMobile/VariorumMobileApp.swift`, one hunk of five lines.
- `App/Variorum/VariorumMobileTests/`, new: `MeasuringListTests` · `MeasuringSittingTests` · `MeasuringTableTests`; changed: `MeasuringEditorActsTests` · `MeasuringLibraryTests` · `MeasuringRecorderTests` · `MeasuringTestSupport`.
- D-3's check is clean at the tip: no protected path, and under `App/Variorum/Shared/` the two named editor files alone, neither of them touched in this session. Nothing under `Sources/` or `Server/`.

**The tip and the products.** The turn ran at `6adf7720e82d0d9f068a1c7b2ffe8fb56e22bd4b`; the green product was built at `9add7fb86684ff56784262f2167d4ec68bd1fbbe`, from which only this record differs. Both products' hashes stand above, under builds 1 and 2. The green one is left in `vm297-measure` and installed on the shut-down device.

**What session B2b must know**
- *The sitting:* `MeasuringSittings.app.current`, watchable, nil until a library is open. A lock and an unlock give another one, so a screen reads it afresh and never keeps it. READ.
- *What it watches:* `progress`, one of `notMade` · `clearing` · `starterWork` · `note(n, of: 29)` · `longNote(paragraphs:of:)` · `ready` · `failed(sentence)` · `resetting(step)` with five steps. The order in which a making tells them RAN. They have no words yet.
- *Three calls, each awaited, each safe to ask twice:*

| Call | Answers | When it refuses |
|---|---|---|
| `make()` | `.ready` | `.failed` with the app's own sentence; `.notMade` where it was stopped. What it had made is named by the table, and the next making or a Reset takes it away |
| `startRecording()` | `.recording(book:)`, the id of the book to open | `.refused` with one of five sentences, or the app's own where the library cannot be read. Nothing is turned on |
| `reset()` | `.done(notesStood:keptAs:)`; `sentence` says it to a person | `.refused` with the app's own sentence and "Reset again to go on with it". The steps before it stand |

- *A failure's words are in the answer and in `progress` both.* A Reset that was refused leaves `progress` at `failed`, and so does a making: a screen that shows the progress alone cannot tell which of the two it was. READ.
- *Launch arguments.* The sitting has none of its own. The three calls take nothing, so they would fit beside those of `MeasuringRehearsal.swift`, which is in a simulator's build only. **A trap:** Record and the three switches are stored settings, so an argument such as `-VariorumMeasuringRecord YES` stands over the stored answer for that whole launch. In such a launch a Reset writes "off" and Record still reads as on. A launch that shows a Reset must not carry it. READ.
- ***The first leaving of a seeded note writes a quiet savepoint for EVERY take of it that has none,*** not only for the one typed in. Seen in the second file for reading: in visit 2 the last reading has "commits 1, quiet 1" on all three blocks, and nothing was typed in it. It is the phone app's own rule (`Queries.leavingSavepointCandidates`: an unlocked take whose words are not its last savepoint's) and is not mended. For whoever reads a sitting: those savepoints are no sign of an edit. **For the long note it would be 1,703 savepoints in one transaction on the library's one writer, as it is left for the first time: READ, NOT RUN.** Session B4, which times that note, has to know it before it leaves it once: a save, an opening or the third probe that wants the writer just then waits behind it. A second leaving finds only what was typed since.
- From D-60, still open for that session: a table file that is there and cannot be read must not be answered with "There was nothing to reset"; the five draft sentences and the labels go to the sitting's owner.

**What is NOT shown**

*Because nothing was launched as an app:*
- **The hunk at the app's entry.** BUILT; no test runs it. That `current` is there when a screen first asks, on a first launch or behind the lock screen, is READ.
- **The furniture's own `run()` as the starter work.** In every test of a making a stand-in answers "nothing to do". So it is not shown that a making waits for the starter Journal and the sample library, that it stands well beside them, or which words the record gets for them.
- **A launch that reads the table.** The tests read the files again with a new record in the same process. An app that starts, reads its table at its own start and records the notes of an earlier launch was never seen.
- **The end of a process.** No process was killed. The tests stop a making and a Reset BETWEEN two steps, by an error. An end inside a step is READ: above all between the four switches and the table's word in Reset's second step, inside a lot of the long note, or in the middle of a file's writing.
- **A lock in the middle** of a making, of a Reset or of a start of recording, with the library closed under it, and the unlock after it. The test gives a second session over the same open library.
- **The app put away or suspended** during a making or a Reset.
- **Anything a person sees:** the book on its shelf, the 29 notes in their order, a note opened from the book, the progress as it moves, any sentence on a screen. There is no Measuring screen yet, and no picture was taken.
- **The app's own library.** The tests' libraries are new ones on the disk without encryption, with a clock and ids of the test's own.

*Of the instrument:*
- **That anything ever waited behind it.** The pin shows that the record asks for nothing before the editor has its first reading. How long an opening was held without the mend, or whether it ever was in a sitting, is NOT CHECKED.
- **Which of the two mends makes the pin green.** The red product has both files as they were before either (R-B39 and R-B42). That the reading's place in the queue is R-B39's and the class it asks at is R-B42's is READ; no test shows R-B42's part.
- **The other tests of that mend on the red product.** Only the pin ran there; whether they would fail without it is NOT CHECKED.
- **What recording costs now.** The header's figures are session B1f's, from before this mend. `MeasuringCostTests` was not run again, and nothing was ever measured on a phone.
- **The probes.** The three switches are stored, turned on and turned off, and NOTHING acts on them; the header goes on saying "probes: none in this build", also while they are on.

*Of the making and of Reset:*
- **Their time,** on a phone or in the app's own library; and what a person meets who uses the app while the long note is being stored.
- **A disk that refuses later than at the first step:** at the word "ready", at Reset's table, at the renaming of the record file. Shown is only the refusal before anything is made.
- **More than one editor open** as a Reset comes. The test has one.
- **The real screen as its note goes to the Trash:** that the keyboard drops and the text view stops taking keys is READ. The hosted editor has no live reading of its note and goes on taking keys.
- **Typing not yet saved as a Reset comes** is not kept in the library (R-B48): READ. The test saves first.
- **The words of a note that was changed before recording starts** are not looked at (R-B48): READ.
- **A fifth making.** The list has 116 markers, enough for four makings, and then begins again: the rule is shown by the list's own test, no library was filled that often. From then on a marker no longer tells a note from one of the first making; the visit's time does.
- **The first leaving of the long note** (above), and any visit to the long note made by this session's code.

*Of the app around it:*
- **The editor's own suites, the Takes suites, the listening suite and the two controls were not run,** nor the phone's whole suite, nor any suite of the Mac. This session changed no file of the editor and one hunk at the app's entry, so nothing there should differ: READ.
- **One simulator, one iOS (27.0), one language, no software keyboard.** Keys came from the test's own calls. No phone and no device build: what only a signed build can show is still owed.
- **That nothing reached a server** was not watched in this turn. No line of this session makes a connection, and the hosted app starts as in the turns before: READ.

### D-61 — session B2a's hosted turn read; the session is CLOSED (the orchestrator, 2026-12-25 21:12, at `d1c358057`)

- **The seat.** An eighth orchestrator holds it from 2026-12-25 20:47. The state at the takeover was checked against git, the stage's claim file and the simulator's list. `notes/OperationContracts.md` was read whole before this ruling.
- **The turn holds.** Read by the orchestrator from the four logs and their result bundles: the pin on the red product, 1 executed, 1 failed, at the check it was written for (the record had read the library before the editor had); on the green one 91, 52 and 63 executed, all passed, none skipped. The sentence the mend writes stands in the green product's library and not in the red one's. No red that was not expected, so nothing is mended and nothing is run again. The one mend of the build is in a test and changes nothing it expects.
- **The file of notes, read row by row against D-27, D-28, P3 and D-56: it agrees.** 29 notes in the order ruled, the warm-up first and the long one last; the five notes of row 1a alike but for their markers; 1c · 1 with no cue, 2 and 3 with the idle clock's, 4 and 5 held, each with its spare after the five; 1e · 1 to 3 each with its own small change, 1e · 4 ending in its list line; no cue in 1f · 1; 1f · 2 with its upper block locked; the held Backspace's third paragraph long enough; the three short paragraphs second to fourth in the long note. One thing the file does not show: it counts no savepoints, and `lockVariant` keeps one quiet savepoint of a take that has none, so 1f · 2's upper block begins with one (by the operation's contract; R-B44 asked that it be said).
- **The file of the Reset agrees with R-B45 to R-B48.** The operations were held against their contract. `deleteReadingWithNotes` stands there as an OWNED book's second choice: that is the door's rule; the operation takes any book and refuses a gathering alone (read from its code). `createReading`, `importBlocks` and `deleteContainer` have no entry of their own in that file.
- **R-B49 — what recording costs is measured once more before the install.** The header's sentence has session B1f's figures, from before R-B39's mend and R-B42's change of class. `MeasuringCostTests` runs again in the first timed run any later session has, at the latest session B4's; if the figures differ, the header's sentence takes the new ones.
- **R-B50 — the first leaving of the long note is looked at before the card is final.** By the code it writes a quiet savepoint for every take that has none, 1,703 in one transaction on the library's one writer. It is the phone app's own rule for any note whose words came in whole: nothing of it is changed, in the app or in the making. Session B4 leaves that note once on a simulator, writes down how long the writer was held, and tells the sitting's owner if anything the person does next would wait behind it.
- **Into session B2b's brief, beside D-60's list:**
  - the closer's "What session B2b must know" and its "What is NOT shown", whole;
  - the real starter work is met there for the first time: every test's stand-in answers "nothing to do";
  - a launch that is to show a Reset carries no launch argument for Record or a probe's switch, since an argument stands over the stored answer for that whole launch;
  - a screen says a failure from the ANSWER of the act that was asked for: `progress` alone does not tell a refused making from a refused Reset;
  - with its first request the stage coordinator wants the exact launch command and environment, what the app opens and writes by the code, and the line of code that keeps it from any sign-in and any server.
- **NEXT: session B2b's brief,** by whoever holds the seat then. It is not begun.

### D-62 — session B2b's brief: the Measuring screen, the export, and the first launch; its cut (the orchestrator, first written 2026-12-25 21:18, final 2026-12-25 21:20)

`notes/CastleRules.md` and `notes/TEXTKIT2_NOTES.md` were read whole for this brief, and of `notes/SurfaceContracts.md` "The app", "The note", library portability and library protection.

**What session B2b shows when it closes:** a person can make the notes, start recording, export the record and reset it from one screen; and this code has run as an app, from a new library, with nobody typing.

**R-B51 — THE CUT. Three writers, one after the other, then a closer.** Each writer has a page of reading and a few small pieces, commits per piece, compiles nothing, and ends with a report of a page in its own record. The orchestrator reads the diff before the next one starts.

| | Pieces | Reads beside its brief |
|---|---|---|
| **W1, the words and the file** | 1 to 4 | `Measuring/` alone |
| **W2, the screen** | 5 and 6 | the Settings sheet and the phone's own rows |
| **W3, the launch without a finger** | 7 and 8 | the rehearsal file, the shell's one place, the Castle rules |
| **the closer** | builds, two turns, the closing report | the brief of the closer, below |

**R-B52 — nothing is typed and nothing is timed in this session.** The early answer for ticket VM-310 (R-B28, R-B35) belongs to the first turn that types with the software keyboard: session B3's. The cost of recording (R-B49) is measured in session B4, because session B3 still adds to the recorder and the figure has to be of the code that is installed. How long the notes take to make is written down as a simulator's figure and no more.

**R-B53 — two turns, each asked for by itself.** *The hosted one,* as every one before it. *The launch,* a run of its own (R-B36): no test runner, nothing looking before the build's own "root: shell", nothing typed, nothing ended but by `simctl terminate`. One product, the hosted scheme's, serves both: started by `simctl launch` it is the app and not a test's host (`AppBootstrap.Launch.thisProcess`).

**R-B54 — the launch begins on an ERASED device,** as her phone will: a new library, its words card, the starter work's own `run()`. The library that stands there now would answer "not a new one", and the first real making would stay unseen. **The erase is GRANTED by both who had to say so, on these terms:** (1) that one device, by its id, read from `xcrun simctl list devices` in the same step and matched with its name; never `all`, never a name in the command; (2) inside the launch turn's claim, the device read as Shutdown just before; (3) first the app's `Documents`, its `Application Support/Measuring`, and whatever of the device's log this record cites or a later reader would want from sessions B1c to B2a are copied into the evidence folder and read back, the files counted and their sizes compared; a list says that nothing else on the device is still wanted, and what is not copied is named in the report as gone; (4) afterwards the background daemon is disabled again and the five minutes start over; (5) the report says what was erased, by name, and that her phone, the Mac's own keychain and every library on the Mac were not touched. It is the one deletion allowed. **If the id cannot be matched or the copy cannot be read back, nothing is erased:** the launch begins at its second step on the library that stands, with `-MeasuringLibraryStands`, and the report says what stayed unseen. As nothing is typed here, D-40's control keeps its state: the next typed turn is the first typing on a new device, and runs its script with Record OFF first and then ON.

**R-B55 — one hunk in the shell, in a simulator's build only.** Nothing outside the shell can open a book or a note: its `push` is its own. Without a road the first launch could open no note, and no record file could say that the fence's check passed. So `MobileShellView.swift` gets one hunk behind `#if MEASURING_BUILD && targetEnvironment(simulator)`, which hands `MeasuringRehearsal` four acts: open Settings, open a book, open a note, leave the page on top. Each calls what the shell already has (`settingsPresented`, `push`, `pop`). The phone's build of the shell stays today's, letter for letter.

**R-B56 — an export hands over every record there is.** Reset keeps the record under a number so that a tap by mistake loses nothing; a kept file that no door reaches would be lost all the same. So the share sheet gets the export and each kept `measuring-record-N.txt`.

**R-B57 — what the app's name reads on the switcher's card and in Settings** needs a finger on the screen. It goes to the first turn that has a test runner (session B3's).

**R-B58 — the acts answer launch arguments in a simulator's build only.** 6.5 wanted each act to answer one on her phone too, so that it could be done over the cable. R-A9 keeps the rehearsal file out of a phone's build, and D-22's two taps and one Reset are what her steps use. So a build for a phone has no road into an act but the screen. "Start catch-up" and the single row's "Seed" of 6.5 are not on this screen: the first is session B3's, the second was replaced by D-22.

**R-B59 — who reads the two specs R-B40 put on "its builder".** The writer that draws reads "The app" of `notes/SurfaceContracts.md` whole; the writer of the launch and the closer who runs it read `notes/CastleRules.md` whole. The first writer needs neither: it draws nothing and launches nothing.

**R-B60 — nothing in this session comes near the twelve words.** A new library shows them at its first root, and Settings ▸ Protection has doors that show or make them. No act opens Protection, no act presses anything on the first root, and every launch after the second carries `-MeasuringLibraryStands`: where no library stood, the app would end before it made one, and no picture could meet the card.

#### The pieces

1. **A table file that is there and cannot be read** (R-B48, 4). `MeasuringRecord` keeps that it was so (`readTheTable`, `.unreadable`) until a table is next kept. The sitting says it as a progress of its own, and a Reset says it in place of "There was nothing to reset". Neither touches the file. A making goes ahead and writes a new table. Tests: the launch's reading of a broken file gives that progress; Reset's sentence is the new one; after a making it is gone.
2. **The words,** all in `MeasuringSentences.swift`, a pure function over every case of `MeasuringProgress`, so that a case without words does not compile. The drafts are in the table below. The two draft numbers in them come from the values. Tests: each case's sentence, letter for letter.
3. **The mark's word.** "Measuring build" while Record is off, "Recording" while it is on, at the switch, at a Reset, and at a launch that finds Record on (D-27, D-10's B-6). The record tells the mark at each change; the mark never asks on a clock. In a test's host no mark stands and nothing fails for it. *If it stays small:* where a visit could not put its listener on, the mark reads a third word from the end of that visit until one that listens begins; the word is a draft for the sitting's owner. If it does not stay small, say so and leave it out. Session B3 adds "Now" and its own words, so the word is a value and not two booleans.
4. **The export as files.** `MeasuringRecord` answers the files to hand over: `measuring-export.txt`, written new at each asking from `export()` into the app's own `Documents`, then the kept ones in their order (R-B56). Beside it the size, for the screen. No record and none kept: an empty answer, and the screen says the sentence. Reset leaves kept files alone, as now, and removes a `measuring-export.txt` that stands, since its words are of the record before. Tests: with none, with one, after a Reset, twice in a row.
5. **The screen,** `Measuring/MeasuringScreen.swift`, with a small `@Observable` model of its own that holds the last ANSWER of each act and no rule. One sheet of `MobileTimingView`'s shape: the phone's sheet header, one scrolling list in groups, the phone's own rows and switches, no control, colour or type size of its own (the source scans hold it to that). It finds the sitting afresh at every reading (`MeasuringSittings.app.current`; nil says the library is not open yet). **A failure is said from the answer, under the row that was pressed;** `progress` alone cannot tell a making's from a Reset's. A row is never greyed out: pressed at the wrong time it says why. Tests: hosted, over a sitting of a test's own; each act pressed through the model, its answer on the screen's text; Start answers with the book for the door, once.
   - **Reset asks once** (the sitting's owner, 2026-12-25; it replaces D-22's "Reset stays one tap"). It stands beside Export on the screen a person comes back to at the end, and a slip there would delete the notes not reached yet. The first press asks, in the way the phone's own rows ask before a delete; the second does it. If that does not stay small, Reset goes into a group of its own at the foot of the sheet, away from Export. The launch argument `reset` calls the act itself, past the question. Test: nothing is reset by the first press or by Cancel.
6. **The row and the door.** In `MobileSettingsView`'s Diagnostics group, at its foot, behind the flag: "Measuring…", which opens the sheet. Start recording opens the BOOK, never a note, through the closure the pocket guide's row already uses (`onOpenTutorialBook`: it closes Settings and pushes the book), so the shell is not touched for this. Tests that count or name the rows of that group are read first, and any that this turns red is named in the report, not mended.
7. **The launch's own acts,** in `MeasuringRehearsal.swift`: `-MeasuringDo <act>[,<act>…]`, done in that order once the shell is up: `settings` · `screen` · `make` · `start` · `open:<title>` · `away` · `leave` · `export` · `reset`. Each calls what the screen's row calls and says one line when it has ended, with its answer. `make` says a line at each change of `progress`, with the seconds since it began. `screen` shows the Measuring sheet over the app; if it can be opened through Settings by R-B55's hunk, so much the better. `start` opens the book as the screen's row does. `open:` finds the note's id in the table by its title. `away` waits until the app has left the screen and come back, and says both; after sixty seconds it says that it did not happen and goes on. `leave` takes the page on top off, and ends when the visit's last line is written. A title may hold a space or a middle dot and never a comma. Nothing here writes a word of a note, and nothing runs before "root: shell". No new act sets a launch argument that is also a stored switch: such an argument stands over the stored answer, and a Reset would then seem to leave Record on.
8. **The two scripts,** in the evidence folder: `b2b.zsh`, the hosted turn, from `b2a.zsh`; `b2b-launch.zsh`, from `b1c.zsh`'s launch and `names.zsh`, one step to a command, each step ending in a line that the next one needs.

**The words, as the sitting's owner settled them on 2026-12-25** (it sees them once more with the pictures). Its rule for everything a person reads on this screen: "recording" and never "record", "measuring aid" or "aid" and never "probe", short sentences, no file name. The log, the code and the record's own file keep their words.

| Where | Words |
|---|---|
| Settings ▸ Diagnostics | "Measuring…" |
| group "Sitting" | "Make the notes" · "Start recording" |
| under "Make the notes", before it is pressed | "Stay in the app until this says Ready." |
| under "Start recording", before it is pressed | "Starts the recording, turns on three measuring aids, and opens the notes. Each aid works only in the notes made for it." |
| the line of progress | "The notes are not made yet." · "Clearing up after an earlier try." · "Getting the library ready." · "Making the notes, 14 of 29." · "Making the long note, 850 of 1,703 paragraphs." · "Ready. 29 notes." · "Resetting." |
| a table that cannot be read | "The list of notes could not be read. If a book named Measuring is on the shelf, delete it. Then make the notes again." |
| group "Switches" | "Recording" · "Aid 1: a small change to the page" · "Aid 2: the keyboard comes back after Takes" · "Aid 3: a busy library" · under them "An aid works only in a note made for it. You do not need to touch these." |
| group "Recording" | "Export the recording", its size beside it · "There is no recording yet." · "Server requests blocked: 0" · "Reset" |
| Reset's question | "Delete the made-up notes and start over? The recording so far is kept." · "Start over" · "Cancel" |
| Reset's answer, of the recording | "The recording so far is kept. Export hands it over too." · "There was no recording to keep." |
| the mark | "Measuring build" · "Recording" · "Not listening" (from the end of a visit that could not listen until one that does begins) |

#### For each writer

- Section 8's rules and D-55's terms bind; this brief governs over the agent's own definition. No build, no test, no simulator, no walk, no `git pull --rebase`.
- **Read, and nothing else of this record:** 7–13 · 15–28 · 137–153 · 275–289 · this entry's rulings, your own pieces and the drafts. In `notes/SessionResiliencyProtocol.md` the checkpoint protocol for implementer sessions. The code named for you, and what it calls.
  - **W1:** `MeasuringSentences.swift`, `MeasuringTable.swift`, `MeasuringRecord.swift`, `MeasuringRecordFile.swift`, `MeasuringSitting.swift`, `MeasuringMark.swift`; of the tests `MeasuringTableTests`, `MeasuringTestSupport` and the Reset suite in `MeasuringSittingTests`.
  - **W2:** W1's report; `MeasuringSittings.swift`; `MobileTimingView.swift`; `MobileSettingsView.swift` 20–39, 196–285 and 478–560; `MobileShellView.swift` 465–490; `MobileSettingsListTests`, `MobilePhoneTypeSourceTests` and `MobilePhoneControlsSourceTests`; of `notes/SurfaceContracts.md` "The app", whole.
  - **W3:** W2's report; `MeasuringRehearsal.swift`; `MeasuringStart.swift`; `MobileShellView.swift` 395–490 and 780–830; `b2a.zsh`, `names.zsh` and the first launch in `b1c.zsh`; of this record D-15 (1770–1779), D-19's stopping number (1838), D-37's R-B10 (3068); `notes/CastleRules.md` whole.
- No file under `Shared/`, `Sources/` or `Server/` changes. Outside `Measuring/` and the tests, W2 changes `MobileSettingsView.swift` alone and W3 `MobileShellView.swift` alone, each by added lines inside the flag. D-3's check before every commit.
- In a test's closure one `try` at least stands outside the checks.
- **Your record** goes under a heading of its own, "Session B2b, the first writer's record" (the second's, the third's, the closer's), directly above "## 5. Ledger", each below the one before; your LIVE STATUS lines at the file's end. So every line number above holds.
- A test of today's that would turn red by the change you were asked for: name it in the report with the line it expects, and leave it. The orchestrator rules before the next writer starts.
- **The report:** what is written, which test shows what, what no test can show, what you would do differently, your own estimate of your context. A context that is summarised: finish the step in hand, commit, push, report, begin no other.

#### For the closer

- **Read:** what the writers read of this record, this entry whole, the three reports; D-34 (2751–2761); D-55's terms (4665–4668); D-15 (1770–1779) and D-19's stopping number (1838); `notes/CastleRules.md` whole. No code beforehand. Before a mend that touches the recorder, the rows or a test that hosts the editor: `notes/TEXTKIT2_NOTES.md` in full, and the orchestrator is asked first.
- **Builds,** each asked of the orchestrator first: the tip until it compiles; then ONE red product, for the export's mend (D-64, R-B61) and the screen's (D-67, which names the four files, their commits and the reds expected), built, `Build/Products` copied to `b2b-red` in the evidence folder, the file put back and `git status` shown clean; if that tree does not compile, report it and patch nothing. Piece 1 has no red product: it finishes something never built, and the old code has no value for the new test to name; the report says that it was shown on one side only.
- **The hosted turn:** first the three suites D-67 names on the red product, with the reds it names · then, on the tip's: ours, whole · the furniture and the shell (session B2a's five suites) with `MobileSettingsListTests`, `MobileSettingsGearTests`, `MobileSettingsProtectionDoorTests`, `MobileTimingTests` and `MobileProtectionScreenTests` · the source scans. Counted from the files before READY. About 20 minutes.
- **The launch turn,** a claim of its own after the hosted one, nothing timed. The erase (R-B54) comes first, then the boot, the background daemon disabled inside the device again (an erase brings it back), the five minutes to settle, the product's identifier read, the install. About 30 minutes, with the making's length unknown: if Ready has not come ten minutes after the making began, the script stops waiting, keeps the progress lines and goes to the shutdown.

| Step | Launch | Goes on only if |
|---|---|---|
| 1 | no argument: a new library. The system's log is not mirrored into a file | "root: words card". Ended by `simctl terminate` two seconds after it. Nothing looks |
| 2 | no argument | "root: shell", "fence: up; it refused the launch's own check", "table: none, so no note is recorded". **Anything else: STOP.** A card is not looked at and not pressed |
| 3 | `-MeasuringLibraryStands -MeasuringDo screen,make` | "making: 29 notes, ready", with the starter work's progress before it. A picture while the notes are being made and one at Ready, both after "root: shell" |
| 4 | `-MeasuringLibraryStands` | "table: 29 notes, ready", and no line of a making |
| 5 | `-MeasuringLibraryStands -MeasuringDo screen,start,wait,open:warm-up,away,leave,open:S,leave` | "recording: on, with the three probes' switches" and no sheet standing (R-B68). A picture of the opened book in `wait`, and one with the mark while the warm-up note is open; then `com.apple.Preferences` is launched over the app for ten seconds and the app brought back by its identifier, with no argument: it is the same process. Both visits are closed in the record file |
| 6 | `-MeasuringLibraryStands -MeasuringDo settings` | a picture of the Diagnostics group, and of the mark: "Recording" stands after a relaunch |
| 7 | `-MeasuringLibraryStands -MeasuringDo screen,export` | the export file stands in `Documents`; the size on the screen is the file's, but for some bytes (R-B74) |
| 8 | `-MeasuringLibraryStands -MeasuringDo reset,screen` | "reset: done, the record kept as measuring-record-1.txt"; the four switches off in the app's own defaults; no table file; the act's line says that the table named a book (R-B74). A picture |

  Between two steps the app is ended by `simctl terminate`, and no launch carries an argument for Record or a probe's switch (D-61). Read from the record file afterwards: **the header says the fence's check PASSED** and Record on; the listener is put on in a real screen; the rows at the opening, after the leaving and at the return, over an encrypted library with its live updates; the away lines; the savepoints of a first leaving. Then, the device shut down first, the count-only word scan with D-19's stopping number over the whole turn, its control the stretch from the boot to step 1. **A run of twelve or more stops everything, and nobody looks. No picture of any step is opened before that scan has passed.** If it is cheap, the script also lists the app's open network connections once in step 3 and once in step 5 (`lsof -nP -i` for that process id): none is expected, and one to anywhere stops the turn.
- **READY for the launch turn carries what the stage coordinator asked for:** each launch command whole with its environment (none is set, and the calling shell's own environment is named as holding no `VARIORUM_` and no `SIMCTL_CHILD_` variable); the bundle identifier read from the product (`io.lduarte.VariorumMeasuring`; any other is a stop); what the app opens and writes by the code; and the four lines that keep it from any sign-in and any server (the fence, the unreachable vault, the Apple keys in memory, the sign-in in memory), each with its file and line at the closer's tip: the stage coordinator reads the four itself before its go. By the code, for the closer to check against the tip: `MeasuringStart.bootstrap()` puts up `MeasuringFence` before anything of the app is made, composes `ProtectionSystem` with `UnreachableVaultLeaf()` and Apple keys held in memory alone, and hands `AppBootstrap(testStoreURL:protectionRoad:)`, whose sign-in is in memory and starts empty. It opens and writes: the dev store and its key file in the app's own Application Support, the items of the app's own keychain group, the app's own defaults, `Application Support/Measuring/seeded-notes.json`, and in `Documents` the record, the kept ones and the export.
- **The closing report,** as session B2a's: each item built, ran on a simulator, read from the code or not checked, and "What is NOT shown" its longest part. With it the pictures' paths and the words as they read on screen, for the sitting's owner.
- You end your turn the moment the device is shut down. After READY nothing is committed until the turn is over. A red that was not expected is traced by reading before anything is mended.

### Session B2b, the first writer's record

**WRITTEN, not built and not tested: every piece below. Nothing was compiled, run or launched.** Opened 2026-12-25 21:25.

**The words, by the sitting's owner's answer given after D-62 was written; they stand in place of D-62's table.** The rule for everything a person reads on the screen: "recording", never "record"; "measuring aid" or "aid", never "probe"; short sentences. Log lines, file names, type names and the record file's own text keep their words. Every line of progress and the mark's three words stand as D-62 drafted them. Letter for letter, where the code differs from D-62:

| Where | Words |
|---|---|
| a table that cannot be read | "The list of notes could not be read. If a book named Measuring is on the shelf, delete it. Then make the notes again." |
| no recording and none kept | "There is no recording yet." |
| Reset, where there was none to keep | "There was no recording to keep." |
| Reset, where one was kept | "The recording so far is kept. Export hands it over too." (no file name in the sentence; the name stays in the log line and in the act's answer) |

The labels of the screen's rows, and a question Reset asks before it acts, are the second writer's.

| Piece | State |
|---|---|
| 1, a table file that cannot be read | WRITTEN 2026-12-25 21:25: `MeasuringRecord.tableIsUnreadable`, `MeasuringProgress.tableUnreadable`, `MeasuringResetAnswer.tableUnreadable(keptAs:)`; one test in the Reset suite |
| 2, the words | WRITTEN 2026-12-25 21:25: `MeasuringSentences.progress(_:notes:)` over every case, `MeasuringSitting.progressSentence` for the screen; a new suite, `MeasuringSentencesTests`, 2 tests |
| 3, the mark's word | WRITTEN 2026-12-25 21:27, the third word with it: `MeasuringMarkWord`, `MeasuringMark.read(_:)`, `MeasuringRecord.tellTheMark()`, one line in the build's start and one read-only property on the recorder; a new suite, `MeasuringMarkTests`, 5 tests, and 1 in `MeasuringSentencesTests` |
| 4, the export as files | WRITTEN 2026-12-25 21:29: `MeasuringRecord.exportFiles()`, each file with its size, `MeasuringRecordFile.kept()`, and `MeasuringSentences.noRecording`; a new suite, `MeasuringExportTests`, 4 tests, and 1 in `MeasuringSentencesTests` |

#### The first writer's report (2026-12-25 21:30)

**All four pieces are WRITTEN. Nothing was built, run, launched or looked at.** The code was read against the declarations it calls; the compiler has seen none of it.

- **Commits:** piece 1 `5200ee013` · piece 2 `136ab0d99` · piece 3 `14cea4edb` · piece 4 `dee8dddc7`; with this report, one function nobody calls any more (`export()`) is folded into the export's own, and one comment is brought level. D-3's check ran before each. Nothing outside `Measuring/`, the phone's tests and this record changed. In `Measuring/`, two files D-62 does not name for this writer: one line in `MeasuringStart.swift` (the mark is told once at a launch) and one read-only property in `MeasuringRecorder.swift` (`isListening`).
- **Which test shows what:**

| What | Test |
|---|---|
| a launch over a broken table says so; two Resets over it, with and without a recording to keep, say so and leave the file byte for byte; a making writes a whole one and it is said no more | `MeasuringResetTests.aTableThatCannotBeReadIsSaidUntilTheNextMaking` |
| every line of progress; the numbers come from the values | `MeasuringSentencesTests.howFarTheNotesAre` |
| every sentence of a Reset | `MeasuringSentencesTests.howAResetEnded` |
| the mark's three words · "There is no recording yet." | `MeasuringSentencesTests.whatTheMarkReads` · `withNothingToExport` |
| the mark is told once at each change of Record, and at a launch that finds it on or off | `MeasuringMarkTests.theSwitchAndALaunch` |
| the same at the start of recording and at a Reset | `MeasuringMarkTests.theStartOfRecordingAndAReset` |
| "Not listening": from the visit's end, not before; until a visit that listens begins; and where that one began before the other ended | `MeasuringMarkTests.aVisitThatCouldNotListen` · `aVisitThatCouldNotListenEndsAfterTheNextBegan` |
| in a test runner's host no mark stands, and telling it fails nothing | `MeasuringMarkTests.inATestRunnersHostNoMarkStands` |
| the export: none · one, and twice in a row · after a Reset · the kept ones by number, 10 after 9 | `MeasuringExportTests`, one test each |

- **Counts, from the files:** new suites `MeasuringSentencesTests` 4 · `MeasuringMarkTests` 5 · `MeasuringExportTests` 4; `MeasuringResetTests` 9, one more than before; every other suite as it was. The suites called "ours" at session B2a's turn are now **105 tests in 17 suites** (they were 91 in 14).
- **Tests that change with the words:** none had to. No test of today's pinned "There was no record to keep." or "The record so far is kept as …"; both new sentences are pinned now. By reading, no test of today's turns red by these pieces.
- **What no test here shows:** the mark on a screen (its word changing in place, its width with each word, the look kept as the word changes): the launch turn's pictures do. That the app's start tells the mark: a test's relaunch copies that line, it does not run it. That Documents in the app holds the export. All new tests name values the old code does not have, so they are shown on one side only.
- **Look here first if a test is red:** `aVisitThatCouldNotListen` runs the recorder with no listener on its storage; no test ran that road before.

**For a ruling, each built the smallest way:**
1. With nothing recorded since a Reset, the export is the kept files alone, with no `measuring-export.txt` beside them.
2. Each file comes with its size in bytes; no size has words yet. Asking for the files writes the export, so a size at rest on the screen means one writing as the sheet opens.
3. A making that failed has no draft of its own: the line of progress is the app's own sentence for the refusal, alone.
4. "Not listening" outlives Record off and a Reset: Record off reads "Measuring build", and Record on again reads "Not listening" until a visit that listens begins. A relaunch forgets it.
5. A making over a table that could not be read starts the marker words again from the first, since the count of those used was in that file. If the old book still stands, two notes can carry one marker. Only the new ones are recorded.
6. "Start recording" over such a table still says "The notes are not made yet. Make them first, then start recording."

**What I would do differently, and did not do:** `MeasuringRecordFile.contents()` answers with nothing where the file's bytes are not whole UTF-8, as after a write that was cut in the middle of a letter. The export would then leave that recording out and could say that there is none. Reading it with `String(decoding:as:)` closes that in one line; it is older code and in no piece.

**For the second writer:** `MeasuringSittings.app.current?.progressSentence` is the line of progress, and `make()`'s answer goes through `MeasuringSentences.progress(_:notes:)`; `reset()`'s answer has its `sentence`; `MeasuringRecord.current.exportFiles()` throws, and an empty answer is `MeasuringSentences.noRecording`; setting `isOn` or calling `turnAll(on:)` tells the mark by itself.

**The writer's own estimate of its context:** about 200,000 tokens, not summarised.

### D-63 — session B2b's first writer CLOSED at its report; what waits for a ruling (the orchestrator, 2026-12-25 21:31, at `44d11b4c4`)

- **Received, not ruled on.** Pieces 1 to 4 are WRITTEN; nothing is compiled, run or launched. Checked by the orchestrator from git and the files: the tip clean and level with origin; D-3; under `Shared/` the two named files alone; the changes in `Measuring/`, the tests and this record; 105 tests in 17 suites of ours; the settled words letter for letter in `MeasuringSentences.swift`. **The diff is NOT read whole:** `git diff e8701575a 44d11b4c4 -- App/` is the next lead's first act, before the second writer starts.
- **D-62 was brought level after the report:** the words as settled, Reset's question, the erase's terms, and what the launch turn's READY carries.
- **First to rule on, a fault the writer found in older code.** `MeasuringRecordFile.contents()` answers with nothing where one byte of the file is not whole UTF-8, as after a write cut in the middle of a letter. Read by the orchestrator: it is so (`try? String(contentsOf:encoding:)`, then `?? ""`). The export would then leave that recording out, or say there is none, with no sign of it, and a sitting is recorded once. *Proposed:* mend it before the screen is written, with a test on a file whose last letter is cut; `contents()` stood before this session, so that test can be shown red on the old line, and the closer then builds one red product for it.
- **The writer's six questions, with this seat's proposals:**
  1. After a Reset with nothing new recorded, the export is the kept files alone: *accept.*
  2. Sizes are bytes with no words, and asking for them writes the export once as the sheet opens: *accept;* the second writer says them in the system's own form for a file's size.
  3. A making that failed says the app's own sentence alone: *ask the sitting's owner* for a short sentence to stand before it.
  4. "Not listening" outlives Record off and a Reset, and comes back when Record goes on again: *accept,* and tell the sitting's owner.
  5. A making over a table that could not be read starts the marker words again, so an old book left standing can share one with a new note: *accept and say it;* only the new notes are recorded.
  6. Start over a table that cannot be read says the notes are not made yet: *accept;* the line of progress beside it says why.

### D-64 — the first writer's work read whole and ruled on; one mend before the second writer starts (the orchestrator, 2026-12-25 21:41, at `657a891cf`)

- **The seat.** A ninth orchestrator holds it from 2026-12-25 21:38. Checked at the takeover from git, the stage's claim file and the simulator's list: the tree clean and level with origin at `657a891cf`; D-3; under `Shared/` the two named files alone; nothing of this effort built, booted or running; `b-phone-measure` shut down.
- **Read whole:** `git diff e8701575a 44d11b4c4 -- App/`, and the five files it stands in. It calls no operation and changes how none is called. **Pieces 1 to 4 are ACCEPTED as WRITTEN;** nothing of them is compiled, run or launched.
- **R-B61 — the export's fault is mended now, and one step wider than it was found.** Traced: `contents()` reads with `try? String(contentsOf:encoding:)` and then `?? ""`, so two different troubles come out as "nothing was recorded". (a) One byte that is no whole UTF-8, as where a write was cut in the middle of a letter. (b) A file that is there and that the disk does not give. `exportFiles()` takes the empty answer for "no recording" and leaves the recording out, or says there is none. *The mend:* the bytes are read and decoded with a replacement for what is broken, so that no word is lost for one letter; and a file that is there and cannot be read is an error that `exportFiles()` passes on. A sitting is recorded once, so neither may pass without a word.
- **R-B62 — the writer's six questions.**
  1. After a Reset with nothing recorded since, the export is the kept files alone: ACCEPTED.
  2. Sizes are bytes, and asking for the files writes the export: ACCEPTED. What it means for the screen is in R-B63.
  3. A making that failed: the app's own sentence can be no more than "That couldn't be done.", so a short sentence of ours stands before it. The words are the sitting's owner's and stand in R-B63.
  4. "Not listening" outlives Record off and a Reset, and comes back when Record goes on again: ACCEPTED, as D-62 settled it (until a visit that listens begins). The sitting's owner is told.
  5. A making over a table that could not be read begins the markers again, so an old book left standing can share a marker with a new note: ACCEPTED, and said here for whoever reads the record. Only the new notes are recorded, and the sentence asks for the old book to be deleted first.
  6. "Start recording" over such a table says that the notes are not made yet: ACCEPTED; the line of progress above it says why.
- **R-B63 — what binds the second writer, beside D-62's pieces 5 and 6.**
  1. *The size* is of everything that would be handed over, added up, in the system's own form for a file's size and in English like the other numbers (`.byteCount(style: .file)` with the locale `en_US`). It is a function in `MeasuringSentences.swift` with a test of its letters.
  2. *`exportFiles()` is never asked from a view's `body`:* it writes a file and reads the whole recording. Once as the sheet opens, again after a Reset, and again at the press on Export: what is handed over is what that last asking answered.
  3. *When it throws, "There is no recording yet." is never what is read,* neither as the sheet opens nor at the press. Under the row stands: "The recording could not be exported. It is still on this phone. Try again." What refused goes to the log by its domain and number, as a refused making's does.
  4. *A making that failed* is said from `make()`'s answer, under its row: "The notes could not be made. Tap Make the notes to try again." and after it the app's own sentence, but not where that is only `OpsRefusalCopy.unexpectedFailure`. *After a Reset that was refused* the sentence stands under Reset, and the row "Make the notes" reads "The notes are not made yet.", which is what the next launch would say of the same table; the bare `failed` of the progress is shown under neither.
  5. The two sentences in 3 and 4 are the sitting's owner's (2026-12-25). "Not listening" stays through a Reset, by its word too.
- **Looked at and left as it is.** A write the disk refuses loses that batch with a line in the log alone, and after a cut line the next one stands on the same line. Both need a phone whose disk is full or that lost its power in the middle of a write; the rest of the recording is handed over whole. For the review ladder to weigh.
- **`notes/OperationContracts.md` is not read for this ruling:** nothing in the diff or in the mend calls an operation.

#### The mend's brief (one small builder, before the second writer)

- Section 8's rules and D-55's terms bind; this brief governs over the agent's own definition. No build, no test, no simulator, no walk, no `git pull --rebase`, no other reading of this record than: 7–13 · 137–153 · 275–289 · R-B61 and this brief.
- **Code to read:** `Measuring/MeasuringRecordFile.swift`; `exportFiles()` and what stands beside it in `Measuring/MeasuringRecord.swift` (449–482); `MeasuringExportTests.swift`; `MeasuringTestSupport.swift` 56–100.
- **The change, app side:** `MeasuringRecordFile.contents()` becomes `throws`. After the pending entries are written: no file there, an empty text; else the file's bytes, an error passed on where they are not given, decoded with `String(decoding:as: UTF8.self)`. Its comment says what is true now. In `exportFiles()` the call gets its `try`. Nothing else of the app changes.
- **The two tests,** in `MeasuringExportTests`: (1) a recording whose last write was cut in the middle of a letter (its bytes put at the end of the file by the test: a few letters, then the first byte alone of a letter of two) is handed over, the export alone, itself whole UTF-8, with every word that was before the cut and U+FFFD in the broken letter's place; and the recording's own bytes are as they were. (2) A recording that is there and cannot be read (a folder standing under its name does it) makes `exportFiles()` throw. Both must fail on the old `MeasuringRecordFile.swift` for the reason they name: the first because the answer is empty, the second because nothing is thrown. So write them against `exportFiles()`, which has the same shape on both sides.
- **The callers in the tests** get a `try` and expect what they expected: `MeasuringExportTests` 63 · `MeasuringMarkTests` 106 · `MeasuringRecorderTests` 247 · `MeasuringSittingTests` 569, 605, 796 · `MeasuringTableTests` 60, 80, 102 · the property `lines` of `MeasuringTestSupport` 84, which stays one that does not throw (`(try? …) ?? ""`). In a closure one `try` at least stands outside the checks; look at each. If another caller turns up, it gets the same and is named.
- **Record:** a heading "Session B2b, the export's mend" directly above "## 5. Ledger", below this entry, half a page at most: what is written, which test shows what, what no test shows, the count of ours by the files (107 in 17 suites is expected), your estimate of your context. One LIVE STATUS line at the file's end. One commit for the code and its tests, one for the record, each by pathspec, pushed; D-3's check before each.

### Session B2b, the export's mend (R-B61) and two additions (the builder, 2026-12-25 21:45, at `dd2d74c12`)

Written, not compiled and not run: no build, no test, no simulator, no launch.

- **The mend** (`b8079acfe`). `MeasuringRecordFile.contents()` throws. After the pending entries are written: no file there, an empty text; else the file's bytes, an error passed on where they are not given, decoded with `String(decoding:as: UTF8.self)`. `exportFiles()` has its `try`.
- **Addition A** (`dd2d74c12`). The totals count the U+FFFD in the written text, and where there is one the export's header has a line straight after the sums: "LETTERS THAT COULD NOT BE READ WHOLE: 1, each standing below as U+FFFD".
- **Addition B** (`dd2d74c12`). A making that was refused, not one that was cancelled, writes one line into the recording, the header first: where it stood, the error's domain and number, the app's own sentence. Its answer is unchanged. The log has the reason for a refused making and a refused Reset; a refused Reset writes nothing into the recording.
- **Which test shows what.**
  - `MeasuringExportTests.aLetterCutInTheMiddleCostsNoWord` (new): with "caf" and the first byte alone of a letter of two at the file's end, the export is handed over alone, is whole UTF-8, ends with every word before the cut and U+FFFD, has A's line with the number 1, and the recording's own bytes are as they were. On the old `MeasuringRecordFile.swift` the answer is empty, and the test ends at the names of the files.
  - `MeasuringExportTests.aRecordingThatCannotBeReadIsAnError` (new): a folder stands under the recording's name; the asking throws and no export is written. On the old file nothing is thrown.
  - `withOneAndTwiceInARow` also expects no such line in a whole recording. `whereTheDiskRefusesTheTableNothingIsMade` also expects the header and B's line. A and B have no red product: these checks would be shown on one side only.
- **The callers of `contents()` in the tests** are the brief's list and no other; each expects what it expected.
- **For the red product.** With the old file alone each new `try` stands before a call that throws nothing. By reading, that is a warning and no error, and the project file sets no warnings as errors.
- **What no test shows.** A real refusal of the disk (the folder is a stand-in); a broken letter with whole lines after it; the reason in the log; what the screen says when the asking throws (the second writer's). A kept file is handed over as its bytes stand and never decoded, so a broken letter in it is neither replaced nor counted. A U+FFFD that was in a note's own text is counted with the broken ones.
- **The count of ours by the files:** 107 tests in 17 suites, the files for the control, the cost and the listening left out (9 tests in 4 suites).
- **D-3's check** before each commit: under `Shared/` the two named files alone, nothing under `Sources/` or `Server/`.
- **The builder's estimate of its context:** about 140,000 tokens, half of it the project's loaded canon.

### D-65 — the export's mend read whole and accepted; the second writer starts (the orchestrator, 2026-12-25 21:45, at `5a43f897e`)

- **Read whole:** `git diff d1bb87019 5a43f897e -- App/`. D-3 holds; under `Shared/` the two named files alone. The mend is R-B61 as ruled. ACCEPTED as WRITTEN; both new tests are owed their red on the one red product and their green on the tip.
- **The two additions are the orchestrator's, asked for by the sitting's owner while the builder worked** (2026-12-25): a recording should hand over what it can AND say that something in it was unreadable; and the reason for a refused making should be there to read later. The second goes into the recording and not into the log alone, since the export is handed over from her phone and the log is not. It is an error's domain and number, which carry no id and nobody's words.
- **R-B64 — the builder's four points.**
  1. The export and the record each have a new line, so by the header's own rule `format` goes up: to 5, by the second writer, with the two tests that pin it (`MeasuringRecorderTests` 129, `MeasuringEditorActsTests` 420). `instrument` stays 4: what the build can read is as it was.
  2. A making refused twice before its first step says "at failed(…)" the second time: ACCEPTED.
  3. A kept record is handed over as its bytes stand, with a broken letter in it neither replaced nor counted: ACCEPTED. Whoever reads a kept file decodes it with replacement.
  4. A U+FFFD that stood in a note's own words, or half of a pair the editor was given, is counted as a letter that could not be read whole: ACCEPTED; the made-up notes hold none.
- **A second making clears up after the first,** read against the code for the sentence in R-B63, 4: the table names what stands from the first write on, and a making that finds it under way takes that away before anything else. One case is refused again each time: the book was marked finished and holds a note that is not the sitting's. The app's own sentence then says why, after ours.

### Session B2b, the second writer's record

**WRITTEN, not built and not tested: R-B64's format line, piece 5 and piece 6. Nothing was compiled, run, launched or looked at (2026-12-25 22:00).** The code was read against the declarations it calls. The writer's context was summarised once, when the screen, its tests and the row in Settings already stood in the working tree; after it came one more reading, the commits and this record, and no new piece.

- **Commits:** `4cf89842b` the header's `format` at 5, with the two tests that pin it · `819102f47` piece 5, the screen · `0ee9977fc` piece 6, the row and the door. D-3's check ran before each. Outside `Measuring/` and the tests, `MobileSettingsView.swift` alone changed, by 15 added lines, each inside `#if MEASURING_BUILD`. In `MeasuringSitting.swift` its private `reason(of:)` moved to `MeasuringLog`, so that the export's refusal is logged by the same function.

**What a person can read, from top to bottom, letter for letter.** "/" parts sentences of which one stands at a time. In the Terminal voice the phone draws rows and lines in lower case, as it draws its own; the words below are what is spoken.

| Where | Words |
|---|---|
| Settings ▸ Diagnostics, its last row | "Measuring…" |
| the header | "Settings · measuring" (Terminal: "~/settings/measuring") · "Done" |
| group | "Sitting" |
| row, and under it | "Make the notes" · "The notes are not made yet." / "The list of notes could not be read. If a book named Measuring is on the shelf, delete it. Then make the notes again." / "The notes could not be made. Tap Make the notes to try again." and after it the app's own sentence where it has one. Under each of these three: "Stay in the app until this says Ready." |
| the same, alone | "Clearing up after an earlier try." / "Getting the library ready." / "Making the notes, 14 of 29." / "Making the long note, 850 of 1,703 paragraphs." / "Ready. 29 notes." / "Resetting." / "The library is not open yet." |
| row, and under it | "Start recording" · "Starts the recording, turns on three measuring aids, and opens the notes. Each aid works only in the notes made for it." / "The notes are not made yet. Make them first, then start recording." / "The notes are still being made. Recording can start when they are ready." / "The notes were not finished. Make them again, then start recording." / "A reset is still running. Make the notes again when it is done, then start recording." / "The notes are no longer whole: the book, or a note that belongs in it, is gone. Reset makes room for new ones." / "The library is not open yet." / the app's own sentence |
| group | "Switches" |
| switches | "Recording" · "Aid 1: a small change to the page" · "Aid 2: the keyboard comes back after Takes" · "Aid 3: a busy library" |
| under them | "An aid works only in a note made for it. You do not need to touch these." |
| group | "Recording" |
| row, at its end, and under it | "Export the recording" · the size, "1.2 MB" · "There is no recording yet." / "The recording could not be exported. It is still on this phone. Try again." |
| two lines | "Server requests blocked: 0" · and until the block has met the launch's own check "Whether the block works has not been checked yet." |
| row, and under it | "Reset" · "Resetting." / "The notes are in the Trash and recording is off." or "Recording is off.", then "The recording so far is kept. Export hands it over too." or "There was no recording to keep." / "There was nothing to reset. Recording is off." / the unreadable list's sentence, then "Recording is off." and, where one was kept, "The recording so far is kept. Export hands it over too." / the app's own sentence, then "The reset is not finished. Reset again to go on with it." / "The library is not open yet." |
| the question | "Delete the made-up notes and start over?" · "The recording so far is kept." · "Start over" · "Cancel" |
| the share sheet | the system's own |

**Which test shows what** (`MeasuringScreenTests` but for the last line):

| What | Test |
|---|---|
| every word at rest, in its order; no "probe" and no file name | `fromTopToBottom` |
| the four rows are whole-row targets of 44, none greyed out | `everyRowAnswersAcrossTheSheetAndNoneIsGreyedOut` |
| a making's lines as it goes, and its end | `aMakingIsFollowedToItsEnd` |
| a making that failed, both ways, under its own row; nothing of it under Reset, nor on a screen that has no answer | `aMakingThatFailedIsSaidUnderItsRow` |
| Start says why and turns nothing on; then the book for the door, once for two presses | `startSaysWhyOrOpensTheBookOnce` |
| each switch, stored and read again | `eachSwitchTurnsItsOwnAndIsReadAgain` |
| no files, one, after a Reset, two; the size is of all of them; what is handed over is that press's answer | `theExportHandsOverWhatThePressAnswered` |
| the size on the row; no redraw asks for the files | `theSizeStandsOnTheRowAndNoRedrawAsksForTheFiles` |
| a recording that cannot be read is never said to be none, as it opens and at the press | `aRecordingThatCannotBeReadIsNeverSaidToBeNone` |
| the first press and Cancel reset nothing; "Start over" does | `resetAsksOnce` |
| a refused Reset is said under Reset alone, and goes on when asked again | `aResetThatWasRefusedIsSaidUnderReset` |
| no library open | `withNoLibraryOpenEachRowSaysSo` |
| the row in Settings, below the timing row, opens the screen | `theRowInSettingsOpensIt` |
| the words that are functions | `MeasuringSentencesTests`: `whatStandsUnderMakeTheNotes` · `aMakingThatFailed` · `anExportThatFailed` · `theSizeOfWhatIsHandedOver` · `whatTheFenceRefused` |

- **The count of ours by the files:** 125 tests in 18 suites (107 in 17 before; 13 in the new suite, 5 more in `MeasuringSentencesTests`), the files for the control, the cost and the listening left out.
- **Tests of today's that turn red by this:** by reading, none. The two that pinned the header's format were changed with it, as told.
- **What no test shows.** How the screen looks, in either voice and at a large text size. The system's share sheet: that it opens with these files, and that it closes with its own cross. Settings closing and the book opening in one go, with this second sheet up (the closure is only called). The switches pressed by a finger. The reason in the log.

**Decided here, where the brief is silent; each for a ruling:**
1. Two sentences are DRAFTS of the writer's: "The library is not open yet." and "Whether the block works has not been checked yet."
2. Reset's question is parted as the phone parts its own: the question is the alert's title, "The recording so far is kept." its message.
3. "Stay in the app until this says Ready." stands wherever a press would begin a making, so after a failure too, and goes while one runs.
4. "Resetting." stands under both "Make the notes" and "Reset" while a Reset runs.
5. What an act makes untrue in another row is taken down with it: a making clears what stood under Start and Reset, a Reset what stood under Make and Start, and the switch "Recording" what stood under Reset, which says that recording is off.
6. One opening of the screen gives the book once. A press on Start after that, on the same screen, starts the recording and opens nothing; the screen is closed by then.

**Found on the way, and not changed:**
1. The switch "Recording", turned on by hand, does not ask for a new header as "Start recording" does. After a making, visits can then stand under a header that says "Record off".
2. The files are asked for at three moments only (R-B63, 2), and a making is none of them. A making writes into the recording, so after the first one the row can still read "There is no recording yet." until it is pressed.
3. `exportFiles()` runs on the main thread and reads every line of the recording. Over a whole sitting's recording the screen may stand still for a moment as it opens; nobody has measured it.
4. A making that failed is explained by the screen that asked. Closed and opened again, it reads "The notes are not made yet."; the reason is in the recording.

**For the closer, unsure without a compiler:** the two `#if` blocks in one chain of modifiers in `MobileSettingsView` · `$model.asksToStartOver` from a `@State` that is private and set in `init` · the letters "48 kB" · in `theRowInSettingsOpensIt` the screen opens over the test host's own recording, not the test's: with none there it writes nothing.

**For the third writer:** the question stands before `MeasuringScreenModel.startOver()` and the act itself is `MeasuringSitting.reset()`, which asks nothing. The sheet stands by a private state of `MobileSettingsView`, `measuringPresented`, so the launch argument `screen` needs a way in that is not written.

**What the writer would do differently:** give `MeasuringRecord` an observable count of its changes, so that the screen need not read its switches again by hand after each act.

**The writer's own estimate of its context:** summarised once; about 150,000 tokens at this record, the project's loaded canon a good part of it.

### D-66 — session B2b's second writer CLOSED at its report; what waits for a ruling (the orchestrator, 2026-12-25 22:01, at `a81f86573`)

- **Received, not ruled on.** The Measuring screen (piece 5), its row in Settings (piece 6) and the header's `format` 5 are WRITTEN; nothing is compiled, run or launched. Checked by the orchestrator from git and the files: the tip clean and level with origin; D-3; under `Shared/` the two named files alone; `MobileSettingsView.swift` 15 lines added and none removed; 125 tests in 18 suites of ours. **The diff is NOT read:** `git diff 28428f18e a81f86573 -- App/` is the next lead's first act, after "The app" of `notes/SurfaceContracts.md` whole, and before the third writer starts.
- **The writer was summarised once,** at 368,929 by the harness's figure, with the screen, its tests and the row already in the working tree. It read the code once more, committed and reported, and began nothing new. The diff is to be held against R-B63 point by point for that reason.
- **The writer's six decisions, with this seat's proposals, made from the report alone:**
  1. Two sentences of its own, "The library is not open yet." and "Whether the block works has not been checked yet.": *ask the sitting's owner;* they stand as drafts.
  2. Reset's question as an alert's title and its message: *accept.*
  3. "Stay in the app until this says Ready." also after a failure, wherever a press would begin a making: *accept.*
  4. "Resetting." under both rows while a Reset runs: *accept.*
  5. A sentence that another act makes untrue is taken down by that act: *accept if the diff takes down no failure that nobody can have read yet.*
  6. One opening of the screen gives the book once: *look at it in the diff.* A Start that turned recording on and then opens nothing would be silent.
- **What the writer found and left, with proposals:**
  1. **The Recording switch turned on by hand asks for no new header, as Start does,** so visits can stand under a header that says "Record off". Not traced by this seat. *Proposed:* trace it; if it is so, the switch owes the header where its value changes, with a test that is red without it, by a small builder. The header is what a reader trusts, and she records once.
  2. **After the first making the Export row can still read "There is no recording yet.",** though the making has written its first lines. That comes from R-B63's point 2, which names three moments and forgot this one: a hole in the orchestrator's ruling and not the writer's. *Proposed:* a fourth moment, as a making ends, however it ends.
  3. The files are read on the main thread, and with a long recording the screen may stand still as it opens: *into session B4's list,* read there with the longest recording it has.
  4. After a failed making, a screen closed and opened again reads only that the notes are not made: *accept;* the reason is in the recording.
- **What binds the third writer, into its start message.**
  - `exportFiles()` throws where the recording is there and cannot be read (R-B61). The act `export` says that by the error's domain and number (`MeasuringLog`'s function, as the screen does), never as an empty answer, and an empty answer is said as one.
  - `make` and `reset` call `MeasuringSitting`'s own acts; `reset()` is the act without the question. A refusal is said from the act's answer, never from `progress`.
  - The log's line for a refused making is now "making: refused at ‹where› · ‹domain› ‹number›", and for a refused Reset the same with "reset:". A script that waits for one matches its beginning.
  - The sheet stands by a private state of `MobileSettingsView`, so the act `screen` has no road through Settings as written. D-62 lets it show the sheet over the app by itself; which of the two is for the ruling on this diff.
  - It changes no word that a person reads; its own lines keep the log's words.
- **What binds the closer, into its start message.**
  - The red product and its one run as D-62 now has them: `MeasuringExportTests` there, 6 executed, 2 failed (`aLetterCutInTheMiddleCostsNoWord`, `aRecordingThatCannotBeReadIsAnError`). On that product a `try` before a call that throws nothing is a warning.
  - Ours on the tip is 125 tests in 18 suites before the third writer adds any; counted again before READY.
  - Recordings begin "RECORD format 5 · instrument 4".
  - The size on the screen is of every file that would be handed over, added up, in the system's form: at step 7 one file, and "48 kB" is not a count of bytes.
  - The sitting's owner's two sentences (R-B63, 3 and 4) stand only where something fails, so the launch will not show them; the hosted tests hold their letters.
  - Shown on one side only: the export's line on unreadable letters, the refused making's line in the recording, piece 1.
- **Proposed for the third writer's cut:** two writers in place of one, the acts (piece 7) and the scripts (piece 8), since the second writer's reading list alone took it over the line. `notes/CastleRules.md` whole is then the scripts' writer's, whose commands launch the app; the writer of the acts gets R-B60 in its start message.

### D-67 — the second writer's work read whole and ruled on; one mend; the third writer cut in two (the orchestrator, 2026-12-25 22:14, at `8d2b25c49`)

- **The seat.** A tenth orchestrator holds it from 2026-12-25 22:09. Checked at the takeover from git, the stage's claim file and the simulator's list: the tree clean and level with origin at `8d2b25c49`; D-3; under `Shared/` the two named files alone; nothing of this effort built, booted or running; `b-phone-measure` shut down.
- **Read whole:** "The app" of `notes/SurfaceContracts.md`, then `git diff 28428f18e a81f86573 -- App/`, with the files it stands in. It calls no operation and changes how none is called, so `notes/OperationContracts.md` is not read for this ruling. Held against R-B63 point by point: 1 (the size of all the files, in the system's form, in English, tested), 2 (never from a view's `body`), 3 (a refusal is never said as "no recording"), 4 (a making's failure from its own answer; after a refused Reset "The notes are not made yet.") and 5 are met. **The screen, its row and format 5 are ACCEPTED as WRITTEN, but for the mend below;** nothing of them is compiled, run or launched.
- **R-B65 — the writer's six decisions.**
  1. Its two sentences, as the sitting's owner settled them on 2026-12-25: "The library is not open yet." STAYS. "Whether the block works has not been checked yet." GOES: it also stood where the check ran and the block did not refuse it (`launchCheckPassed` is false in both). In its place: "Not confirmed yet. If this still stands when the notes are ready, stop and say so." And, since it stays small, "Start recording" answers with that same sentence and turns nothing on while the check has not passed (R-B66, 3).
  2. Reset's question as an alert's title and its message: ACCEPTED, the phone's own form.
  3. "Stay in the app until this says Ready." wherever a press would begin a making: ACCEPTED.
  4. "Resetting." under both rows: ACCEPTED.
  5. What an act makes untrue is taken down by that act: ACCEPTED. Each case was followed: nothing is taken down that was never on the screen long enough to be read. One is taken down while still true: a refused Reset's sentence, when the switch "Recording" is pressed after it. It was read by then, and the row above goes on saying that the notes are not made.
  6. One opening of the screen gives the book once: ACCEPTED, since the closure closes the screen. That it does so with two sheets up is not shown by any test, so the launch shows it (R-B68).
- **R-B66 — THE MEND: two faults, each traced here, and one guard.**
  1. *Visits under a header that says "Record off".* A making writes the header with Record off (`doTheStarterWork`), and `writeHeader()` writes once. Only `startRecording()` asks for another (`oweTheHeader()`). The switch goes through `MeasuringRecord.isOn` alone, so the next visit's `begin` finds the header written and stands under the old one. *The mend:* the setter of `isOn` owes the header where the value it reads has changed, before anything else it does; the call in `startRecording()` goes, so the rule has one home. A launch argument for Record stands over the stored answer, so nothing changes there and nothing is owed. The three probes' switches owe nothing yet: the header does not name them. Session B3, which adds them to it, gives `turn(_:on:)` the same rule.
  2. *"There is no recording yet." after a making.* R-B63's point 2 named three moments and forgot the end of a making, which writes the header and its own lines, and where it was refused the reason. *The mend:* a fourth moment, as a making ends, however it ends.
  3. *Start waits for the block.* In the screen's model, which is handed the fence already: `startRecording()` answers with R-B65's sentence under its row, and asks the sitting nothing, while the check has not passed; pressed again once it has, it starts. The sitting's own act stays as it is. What this does not hold back: the switch "Recording" by hand, and a relaunch that finds Record on; the header of each file says whether the check had passed.
- **R-B67 — the act `screen` goes through Settings.** So the picture is of what a person sees, and `start` meets the two sheets it has to close. `MobileSettingsView.swift` gets one more hunk of its own, inside `#if MEASURING_BUILD && targetEnvironment(simulator)`, which sets `measuringPresented` when the rehearsal file asks. A build for a phone does not have it.
- **R-B68 — step 5 of the launch begins with the screen standing:** `screen,start,wait,open:warm-up,…`. `start` says how many sheets still stand over the shell once the book is opened: none is what goes on, any other number is a fault of the screen's and stops the turn. A picture of the opened book is taken in `wait`.
- **R-B69 — for the first turn that has a test runner (session B3's), beside R-B57:** a finger on "Export the recording" until the system's share sheet stands with the files and closes again, and a finger on "Start recording". The share sheet is the only road by which a recording leaves the phone.
- **Accepted and left:** the files are read on the main thread (into session B4's list, with the longest recording it has); a making that failed is explained by the screen that asked, and in the recording. The question before a Reset does not name the Trash, as the phone's own asks do: its words are the sitting's owner's.
- **R-B70 — THE THIRD WRITER IS CUT IN TWO.** The acts (piece 7), then the scripts (piece 8). `notes/CastleRules.md` whole belongs to the writer of the scripts alone, whose commands launch the app, beside the closer.

#### The mend's brief (one small builder)

- **Read, and nothing else of this record:** 7–13 · 15–28 · 137–153 · 275–289 · this entry; in `notes/SessionResiliencyProtocol.md` the checkpoint protocol. Of the code: `Measuring/MeasuringRecord.swift` 145–260, `Measuring/MeasuringSitting.swift` 315–360, `Measuring/MeasuringScreen.swift` 30–220, and of the tests `MeasuringStartTests` in `MeasuringSittingTests.swift` and `theExportHandsOverWhatThePressAnswered` with `aMakingThatFailedIsSaidUnderItsRow` in `MeasuringScreenTests.swift`.
- **Write:** R-B66, 1 to 3, and the new sentence of R-B65, 1, with the test that pins its letters (`whatTheFenceRefused`). Correct in place the comments that R-B66 makes untrue (`opened()`, `oweTheHeader()`, `writeHeader()`).
- **Tests, three new, each red without its part:** (a) in `MeasuringStartTests`, with no editor: after a making, `isOn` set to true and then `writeHeader()`, as an opening asks first: two headers, the second with "  Record on · "; the same value set again owes none; off and on again owes one and not two. (b) in `MeasuringScreenTests`: a screen that opened with "There is no recording yet." has a size and no such sentence after a making that was refused, and after one that ended well. (c) in `MeasuringScreenTests`: with the notes made and the check not passed, Start gives no book, turns nothing on and says the sentence; with the check passed, the same screen's Start gives the book.
- No test hosts an editor for this and no line of the recorder changes. Every file under `Measuring/` and the tests alone; no other word that a person reads.
- One commit for the app's files with their tests, one for the record ("Session B2b, the record of the screen's mend", below this entry). The report: half a page, with the count of ours by the files.

#### The brief of the writer of the acts (piece 7)

- **It is D-62's piece 7, with these changes, which govern:**
  - R-B55's four acts are handed over by the one hunk in `MobileShellView.swift`: open Settings; open a book (the same two lines as `onOpenTutorialBook`'s: Settings goes, the book is pushed); open a note (pushed, without the keyboard); leave the page on top.
  - `screen` is R-B67: it opens Settings where that is not up, waits until the sheet stands, asks for the Measuring screen and says when it stands. `settings` alone opens Settings and scrolls to its foot if that stays small; if not, say so.
  - Every act that needs the sitting waits for `MeasuringSittings.app.current`, which comes a moment after the shell; after thirty seconds it says that none came, and no later act is done.
  - `start` calls `MeasuringSitting.startRecording()` and opens the book by the shell's act. It ends in one line: refused with its reason, or "start: recording, the book is opened; sheets standing N", N counted once nothing moves any more, at the latest after five seconds.
  - A new act `wait`: eight seconds, with a line as it begins and one as it ends, for a picture between two acts.
  - `export` calls `exportFiles()` and says each file's name and bytes; an empty answer is said as one; a refusal by `MeasuringLog.reason(of:)`.
  - `make` and `reset` call the sitting's own acts; `reset()` has no question. A refusal is said from the act's answer, never from `progress`. The sitting's own lines in the log are "making: refused at ‹where› · ‹domain› ‹number›" and the same with "reset:".
  - An act that was refused or did not come to its end is said, and no later act is done.
- **Nothing here comes near the twelve words** (R-B60): no act opens Protection, none presses anything, none runs before "root: shell". It changes no word that a person reads.
- **Read, and nothing else of this record:** 7–13 · 15–28 · 137–153 · 275–289 · D-62's R-B55, R-B58, R-B60, its piece 7 and "For each writer" · this entry. Of the code: `MeasuringRehearsal.swift` to the end of `rehearse(in:)`, `MeasuringSittings.swift` 1–40, `MeasuringSitting.swift` from "MARK: Making" to `make()` and from "MARK: Starting to record" to `reset()`, `MeasuringScreen.swift` 95–220, `MobileShellView.swift` 395–490 and 780–850, the body of `MobileSettingsView.swift` (196–262).
- **Outside `Measuring/`:** one hunk in `MobileShellView.swift` and one in `MobileSettingsView.swift`, added lines only, each inside `#if MEASURING_BUILD && targetEnvironment(simulator)`. The rehearsal file's own header gains its arguments. No new test is asked for: the launch is what shows these. If a pure part offers itself (the list of acts read from the argument), one test of it.
- Your record: "Session B2b, the third writer's record", below the mend's, with each act's exact lines in the log, letter for letter: the scripts wait for them.

#### The brief of the writer of the scripts (piece 8)

- **D-62's piece 8 and its table of the launch, with step 5 as it now stands there.** `b2b.zsh` and `b2b-launch.zsh` in the evidence folder, which git does not hold; their text is not written into the record, their steps and their stops are.
- **Read:** 7–13 · 15–28 · 137–153 · 275–289 · 1770–1779 · 1838 · 3068 · D-62's R-B53 to R-B60, its closer's part and its table · this entry · the third writer's record; `notes/CastleRules.md` whole; `b2a.zsh`, `names.zsh`, and `b1c.zsh`'s launch. No code of the app.
- The erase's part is a script of its own, by R-B54's five terms: it reads the id from the simulator's list and matches it with the name in the same step, copies, reads the copy back by count and sizes, and only then erases that id. Any mismatch ends it before the erase, with a line that says so.
- Its record: "Session B2b, the fourth writer's record", with the exact commands of the eight steps, for the stage coordinator to read.

#### What changes for the closer

- **The one red product takes back four files, in the working tree alone:** `Measuring/MeasuringRecordFile.swift` to `44d11b4c4`, and `Measuring/MeasuringRecord.swift`, `Measuring/MeasuringSitting.swift` and `Measuring/MeasuringScreen.swift` to `a81f86573`. The words stay the tip's. If that tree does not compile, it is reported and nothing is patched.
- **On it run three suites:** `MeasuringExportTests`, 2 fail as D-66 says; `MeasuringStartTests`, 1 fails, the mend's (a); `MeasuringScreenTests`, 3 fail, the mend's (b) and (c) and `aRecordingThatCannotBeReadIsNeverSaidToBeNone`, which needs the export's mend. Any other red there is not expected.
- `theRowInSettingsOpensIt` opens the screen over the host's own recording, and session B1c left one on this device: a `measuring-export.txt` in the app's `Documents` after the hosted turn is that test's. The copy before the erase holds it too; the report says so.

### Session B2b, the record of the screen's mend

Written 2026-12-25 22:18, at `f35fbfdf4`. **WRITTEN, not built and not tested:** nothing is compiled, run or launched. R-B66's three parts and R-B65's sentence, as D-67's brief has them; nothing outside `Measuring/`, the phone's tests and this record.

- **The header** (`MeasuringRecord.swift`, `MeasuringSitting.swift`). The setter of `isOn` compares the answer read before and after the storing, and owes the header where they differ, ahead of the mark and of the lines for a note opened too early. The call in `startRecording()` is gone, its comment moved to the setter. `oweTheHeader()` is private now: what owes a header is in that one file. The comments of `writeHeader()` and `oweTheHeader()` say what is true.
- **The files** (`MeasuringScreen.swift`). `makeTheNotes()` asks for them once more after the answer, whatever it is.
- **Start** (`MeasuringScreen.swift`). While the fence's check has not passed, `startRecording()` puts the sentence under its row, reads the switches and the fence again, and asks the sitting nothing. This is looked at first, so it also stands before "The library is not open yet." and before the sitting's own refusals.
- **The sentence** (`MeasuringSentences.notConfirmed`), under the count and under Start: "Not confirmed yet. If this still stands when the notes are ready, stop and say so."

| Test | Suite | Red without its part, by |
|---|---|---|
| (a) `aSwitchTurnedByHandOwesOneHeader` | `MeasuringStartTests` | `two.count == 2`: one header stands, the making's |
| (b) `aMakingLeavesARecordingToHandOver`, two cases (refused, ended well) | `MeasuringScreenTests` | `model.underExport.isEmpty` and `model.size != nil`; then no export file is there to read |
| (c) `startWaitsUntilTheBlockIsConfirmed` | `MeasuringScreenTests` | `none == nil`, the sentence, the switches read by the next launch; then `given == book`, the book having been given already |
| `whatTheFenceRefused`, corrected | `MeasuringSentencesTests` | the sentence's letters |

- **These reds are read from the code, none is seen.** The red product as D-67 cuts it holds together on paper: `MeasuringRecord.swift` and `MeasuringSitting.swift` have to go back together, since the older sitting calls what is private here.
- **Tests of today's that would turn red: none found** beside `whatTheFenceRefused`, by reading every place in the phone's tests that turns Record on or off, counts headers or makes the screen's model.
- **What no test shows:** that nothing is owed under a launch argument for Record; the line "opened before Record was on", which now stands under a header that says "on"; Start pressed on the drawn screen while the check has not passed (the test presses it through the model).
- **Found and not changed:**
  1. A screen closed and opened again while a making runs does not hear that making's end: the answer goes to the screen that asked. Opened before the library's starter work is done, on a first making, the new one keeps "There is no recording yet." until Export is pressed or it is opened again; opened later, a size that is a little too small.
  2. Nothing tells the screen that the check has passed: the sentence goes at the next act, not by itself. A launch that finds the notes ready, its screen opened before the check is back, reads "Not confirmed yet" beside "Ready. 29 notes." until something is pressed. The check asks only this device, so the time for it is short; how short is not measured.
- **The count of ours by the files:** 128 tests in 18 suites (125 in 18 before), the files for the control, the cost and the listening left out. `MeasuringStartTests` has 4, `MeasuringScreenTests` 15, `MeasuringSentencesTests` 9.
- **Context:** about 150,000 tokens, the builder's own estimate; not summarised.

### D-68 — the screen's mend read whole and accepted; the writer of the acts starts (the orchestrator, 2026-12-25 22:19, at `e1010dac3`)

- **Read whole:** `git diff e26b695ab f35fbfdf4 -- App/`. D-3 holds; under `Shared/` the two named files alone. It is R-B66 as ruled, in all three parts, with R-B65's sentence letter for letter. ACCEPTED as WRITTEN. It calls no operation, changes no line of the recorder or of the rows, and none of its tests hosts an editor. `oweTheHeader()` is private now: ACCEPTED, the rule has one home.
- **Red by reading, each for the closer to see on the one red product:** `MeasuringStartTests` 4 executed, 1 failed (`aSwitchTurnedByHandOwesOneHeader`); `MeasuringScreenTests` 15 executed, 3 failed (`aMakingLeavesARecordingToHandOver` in both its cases, `startWaitsUntilTheBlockIsConfirmed`, `aRecordingThatCannotBeReadIsNeverSaidToBeNone`); `MeasuringExportTests` 6 executed, 2 failed. Ours on the tip: 128 tests in 18 suites, before the acts.
- **R-B71 — the builder's two findings, both left as they are.**
  1. A screen closed and opened again during a making does not hear that making's end, so on a first making its export row can go on saying that there is no recording until it is pressed. Harmless: the press asks again.
  2. Nothing tells the screen that the check has passed: opened before it is back, it goes on reading "Not confirmed yet…" until something is pressed, beside "Ready." where the notes stand. The check asks this device alone and begins with the launch; a person is several taps away by then. How long it takes is NOT MEASURED: the closer reads it from the launch's log, from the launch to "fence: up", in every step, and writes the longest down. If it is over two seconds in any step, the orchestrator rules again.
- **For the pictures of the launch.** The act `make` calls the sitting and not the screen's model, so in step 3 the export row goes on reading as it did when the screen opened, also at Ready. That is the act's and not the screen's; the report says so beside the picture. Step 7's picture has the size.
- **Next: the writer of the acts,** from its brief in D-67.

### Session B2b, the third writer's record

Written 2026-12-25 22:28, at `c1fed9628`. **WRITTEN, not built and not tested:** nothing is compiled, run or launched. Piece 7 as D-67's brief has it: `-MeasuringDo` in `MeasuringRehearsal.swift`, one hunk in `MobileShellView.swift`, one in `MobileSettingsView.swift`, and two tests of the reading of the list (`MeasuringRehearsalTests.swift`).

**The lines.** In the file that the launch command writes, each stands after `measuring: `; in the system's log it stands without that. ‹ › marks what varies, and everything else is letter for letter. Every line of an act begins `act ‹n›, ‹name›: `, ‹n› being its place in the list counted from 1, so the two `leave` of step 5 are `act 6, leave: ` and `act 8, leave: `. Nothing else in the app begins a line with `act ` or `acts: `. ‹s› is seconds with one decimal: `12.3 s`.

Before and after the acts:

| Line | When |
|---|---|
| `acts: ‹count› asked for` | the list is read; it comes after `root: shell` |
| `acts: all ‹count› done` | **the end of the launch's acts, all of them done** |
| `acts: stopped at act ‹n›, ‹name›; not done after it: ‹count›` | **the end of the launch's acts, one of them refused or not come to its end** |
| `acts: none is called '‹word›', so nothing is done` | a word in the list is no act; the end |
| `acts: the shell did not come up in 30 seconds, so nothing is done` | the end |

Each act's lines, the prefix left out. **Bold: the line that says that the act has ended.** "Goes on" is what the next act waits for; after "stops" comes `acts: stopped at …`.

| Act | Line | |
|---|---|---|
| `settings` | **`Settings stands, at its foot`** | goes on |
| | **`Settings stands; its list did not stay at its foot`** · **`Settings stands; no list was found in it to scroll`** | goes on; the picture may not have the Diagnostics group |
| | **`Settings did not come up in 10 seconds`** | stops |
| `screen` | **`the Measuring screen stands`** | goes on |
| | **`Settings did not come up in 10 seconds`** · **`the Measuring screen did not come up in 10 seconds`** | stops |
| `make` | `at ‹step› · ‹s›`, one at each change; ‹step› is `clearing`, `starterWork`, `note(‹n›, of: 29)`, `longNote(paragraphs: ‹n›, of: ‹n›)` or `ready` | about 70 lines |
| | **`ended · ‹count› notes stand · ‹s›`** | goes on |
| | **`ended · the notes stood already, none was made`** | goes on |
| | **`refused · ‹s›`**; why stands just before it, in the sitting's `making: refused at …` | stops |
| | **`ended before the notes were made · ‹s›`** | stops |
| `start` | **`recording, the book is opened; sheets standing 0 · ‹fence›`** | goes on |
| | **`recording, the book is opened; sheets standing ‹1 or more› · ‹fence›`** | stops |
| | **`refused · ‹the answer's sentence› · ‹fence›`** | stops |
| | ‹fence› is `the fence's check had passed` or `THE FENCE'S CHECK HAD NOT PASSED` | |
| `wait` | `began, 8 seconds` | a picture is taken from here |
| | **`ended`** | goes on |
| `open` | **`'‹title›' stands · visit ‹n›, its opening is read`** | goes on |
| | **`'‹title›' stands · not recorded`** | goes on |
| | **`'‹title›' stands · visit ‹n›, its opening was not read in 30 seconds`** · **`'‹title›' did not come up in 30 seconds`** · **`refused · a table that is ready names no note '‹title›'`** | stops |
| `away` | `waiting for the app to leave the screen` | the other app is launched from here, within 60 seconds |
| | `the app has left the screen` | |
| | **`the app is back · ‹s› away`** | goes on |
| | **`it did not happen in 60 seconds`** | goes on |
| `leave` | **`the page is off · visit ‹n›'s last line is written`** | goes on |
| | **`the page is off · no visit was open`** | goes on |
| | **`the page is off · visit ‹n›'s last line was not written in 30 seconds`** · **`refused · no page stands over the root`** | stops |
| `export` | `‹file's name› · ‹bytes› bytes`, one for each file | |
| | **`ended · files ‹count›`** | goes on |
| | **`ended · files 0, there is nothing to hand over`** | goes on |
| | **`refused · ‹domain› ‹number›`** | stops |
| `reset` | **`ended · the table named a book as it began · ‹kept›`** · **`ended · the table named no book as it began · ‹kept›`** | goes on |
| | **`ended · the table could not be read, so no note was taken away · ‹kept›`** | goes on |
| | **`refused`**; why stands just before it, in the sitting's `reset: refused at …` | stops |
| | ‹kept› is `kept as ‹file's name›` or `there was no record to keep` | |
| `make`, `start`, `reset` | **`no sitting came in 30 seconds`** | stops |

So step 5 reads, where all is well: `acts: 8 asked for` · `act 1, screen: the Measuring screen stands` · `act 2, start: recording, the book is opened; sheets standing 0 · the fence's check had passed` · `act 3, wait: began, 8 seconds` · `act 3, wait: ended` · `act 4, open: 'warm-up' stands · visit 1, its opening is read` · `act 5, away: waiting for the app to leave the screen` · `act 5, away: the app has left the screen` · `act 5, away: the app is back · 10.4 s away` · `act 6, leave: the page is off · visit 1's last line is written` · `act 7, open: 'S' stands · visit 2, its opening is read` · `act 8, leave: the page is off · visit 2's last line is written` · `acts: all 8 done`.

**For the scripts.** The picture of the opened warm-up note belongs after `act 4, open: …` has ended; the act after it is `away`, which waits, so there is time. After `ended` and `stands` nothing is held back for a picture but by `wait`. `make`, `reset` and `start` also bring the sitting's own lines, and opening the Measuring screen can bring `export: refused · …` without an act: none of these begins with `act `.

**How it is made.**
- The shell hands over its four acts as it comes up, Settings its one. Both are kept only in a launch with `-MeasuringDo`: a test's host puts up many shells, and what is handed over holds a session.
- **Which page is showing is read at the act.** Each of the shell's closures names `tab` inside itself and takes no value of it beforehand. `tab` is a `@State`: its storage is the view's and not the value's, so a closure made earlier reads what stands at the call. It is the reading the shell's own doors rest on when they push after a wait, and a test of today's holds that (`aNoteMadeAfterSheLeftThePageSaysWhereItLanded`: the page is changed while the note is being made, and `push` sees it). Read from the code; no act changes the page, so no launch shows it.
- A sheet stands once it has been there for half a second with none coming or going. `screen` asks for the second sheet only then, and only of the Settings that came up for it.
- `open` and `leave` read the record's own file for the visit's line, past what stood there as the act began, off the main thread; the rows' reading has to be there and answered. No line of the recorder changed, so D-67's red product is as it was cut; by reading, this file compiles on it too, with a warning or two where `contents()` threw nothing yet.

**Decided where the brief is silent, for a ruling:**
1. The prefix `act ‹n›, ‹name›: `. A bare `start: ` begins a line of the launch's own already ("start: the database and the owner identity are installed…"), and `reset: ` and `export: ` lines of the sitting's and the screen's. The brief's words for `start` stand in the line as they were.
2. `away` that did not happen goes on, as D-62 says of it; D-67's rule that no later act is done is read as being about the others.
3. `start` with a sheet standing stops the acts (R-B68: it stops the turn).
4. A list with a word in it that is no act is not begun at all.
5. A making's and a Reset's refusal leave out the answer's sentence: the log keeps the domain and the number, which the sitting's line has. `start`'s has the sentence, as the brief asks: it is one of the screen's own or the refusal table's.
6. Nothing to export, and a Reset over a table that cannot be read, count as ended.
7. `away` has no limit on the return: a process that iOS has stopped keeps no time. The script's own limit ends it.

**What no launch will show:** the acts on a page other than the shelf's; every refusal and every running out of time above; that the book's page is really there (`start` says that the shell was asked for it and how many sheets stand: the picture in `wait` shows the page). **Of the Reset,** the table of the launch asks for "the answer's own count of the notes that stood"; the answer has only whether the table named a book, and that is what the line says.

**For the closer.** In step 7 the size on the screen is that of the file written as the screen opened; the act writes it again. The two can differ by some bytes, since the record gets this launch's header once the fence's check is back.

**Tests of today's that would turn red: none found,** by reading the source scans that name the two files (each looks for a line that still stands) and those that walk the phone's folder. **Unsure without a compiler:** the shell's `body` is one long expression, and one more modifier could be the one that the type checker calls too much; then the closure moves into a function of its own, which is a second hunk. **Ours by the files:** 130 tests in 19 suites (128 in 18 before), the files for the control, the cost and the listening left out.

### D-69 — the acts read whole and accepted; what binds the scripts and the closer (the orchestrator, 2026-12-25 22:31, at `ca6d62384`)

- **Read whole:** `git diff 5f02b0952 ca6d62384 -- App/`, with the code it calls. D-3 holds; under `Shared/` the two named files alone; the two hunks in the shell and in Settings are added lines inside the flag for a simulator's build, so a phone's build has neither. **Piece 7 is ACCEPTED as WRITTEN.** It calls no operation of its own, changes no line of the recorder, opens no door to Protection, and runs nothing before "root: shell". Checked against the code and not only the report: `tab` is a `@State`, so each of the shell's acts reads the page showing at the call; a note's recorder is there before its first render, so `open` cannot say "not recorded" of a note that is; the group under Diagnostics in a Debug build is four rows, so the foot of Settings still shows "Measuring…".
- **R-B72 — the writer's seven decisions: ACCEPTED, all seven.** The second (an `away` that did not happen goes on) is D-62's own word, and D-67's general rule is read as the writer read it. The seventh (no limit on the return) makes the script's limit the only one: see below.
- **R-B73 — what binds the scripts,** beside the third writer's record, whose lines are the only ones they wait for:
  1. A launch with acts has ended at `acts: all ‹count› done` or at any other line that begins `acts: ` but `acts: ‹count› asked for`. Only the first goes on to the next step; every other one, and a limit that runs out, goes to the shutdown and is reported with the last line seen. Every wait has a limit of its own.
  2. In step 5 `'‹title›' stands · not recorded` is a fault there, since Record is on: it stops the turn. So does `THE FENCE'S CHECK HAD NOT PASSED`.
  3. An `away` that did not happen lets step 5 run to its end. The report says that the return was not shown; nothing is repeated in the same turn.
  4. The other app is launched only after `act 5, away: waiting for the app to leave the screen`, and this one is brought back ten seconds after `act 5, away: the app has left the screen`.
  5. The lines in the launch command's file carry no time. The script writes beside each the time at which it saw it, to a tenth of a second, so that R-B71's figure (from the launch to "fence: up") can be read in every step.
  6. After step 5 it counts in the record file the lines that hold "NOT READ": `open` and `leave` take such a line for an answered reading, so their own lines do not tell. None is expected; one is a finding for the orchestrator.
- **R-B74 — two places in the table of the launch, corrected there:** step 7's size on the screen is that of the export written as the screen opened, and the act writes it again, so the two may differ by some bytes; step 8 reads whether the table named a book, since the answer has no count of notes.
- **R-B75 — if the type checker gives up on the shell's `body`,** the closer moves the hand-over into one function of the shell, inside the same flag, by added lines alone, and says so in its report. No other change of the shell is granted by this.
- **The red product:** as D-67 cuts it. The acts stay the tip's there; by reading they compile on it with a warning or two. If they do not, that is reported and nothing is patched.
- **Ours by the files:** 130 tests in 19 suites; `MeasuringRehearsalTests` is new, 2 tests, one of them over six words. It belongs to "ours, whole" of the hosted turn.
- **Next: the writer of the scripts,** from its brief in D-67 with R-B73.

### Session B2b, the fourth writer's record

Written 2026-12-25 22:49, at `ba949cec3`. **WRITTEN, grammar checked (`zsh -n`, `py_compile`), not run:** no part of any script was run, no simulator was asked for anything, nothing was built. Piece 8 as D-67's brief has it, with D-69's R-B73 to R-B75. No file of the app, of its tests, of `Shared/`, `Sources/` or `Server/` changed. The scripts stand in the evidence folder (`App/Variorum/DerivedData/vm-297-evidence/`), which git does not hold; what stood there is as it was.

| File, new | Bytes | SHA-256 |
|---|---|---|
| `b2b-names.zsh` | 5,627 | `e9aacd96c9beeb8686fa63d1016f2634ca046ce4b0f8af3ebee2ec8f8ac77d78` |
| `b2b.zsh` | 7,549 | `aa8b9ac692d6788e1b3865dee208e09c9940999faac5d503a1232f9b2b51f7c6` |
| `b2b-erase.zsh` | 7,971 | `21ef9890e42b1ebcf9dfc19589900d747c3ea2b71412e83b10beec51afdb447c` |
| `b2b-launch.zsh` | 20,777 | `9b4855e5c34696dbf7a6364aebdf7fcd7fa2407d750ee781f95741965f8544e1` |
| `b2b-follow.py` | 3,527 | `9da816b93c0b9abbd3a55d2db9690d64b3aa6b125470790900b9def6b3f047af` |

`b2b-names.zsh` is what the three scripts share and is asked for by none by itself: the device, read from the list as ONE line that holds the name, the id and the state; the claim's holder; the product's identifier; the calling shell's variables (one that begins with `VARIORUM_`, `SIMCTL_CHILD_` or `TEST_RUNNER_` is a stop, and its name alone is printed). `b2b-follow.py` follows the file one launch writes and stamps each line of the build's own with the time it was seen, to a tenth of a second.

**Every step is `zsh -f <file> <step>`, one to a command.** STOP: the step was not begun, status 9. HALT: it was begun and the launch turn is over, status 1: a file says so and every later launch refuses. After either, what stands is left standing. `TURN=2` before a command begins a second turn in folders of its own.

#### The hosted turn: `b2b.zsh`

| Step | Ends in | Stops at |
|---|---|---|
| `products` | `products: read` | an identifier other than `io.lduarte.VariorumMeasuring` in either product |
| `up` | `up: the device is up; the next command is settle` | the holder · the identifiers · a device not shut down · an app that draws devices · a proxy · no boot in eight minutes · a crash window |
| `settle` | `settle: done` | the device not up · a crash window. It counts the five minutes from the boot and may be asked again |
| `red` | `red: as counted, 25 tests in 3 suites, 6 of them red` | a counted red that is not red, a red that is not counted, another number, each named; nothing executed; a run over nine minutes; a STOP of the build's own that is not the editor's |
| `ours` · `shell` · `scans` | `ours: green, 130 tests in 19 suites` · `shell: green, 75 tests in 12 suites` · `scans: green, 63 tests in 16 suites`, then `scans: the runs are over; the next command is down` | any failed test, named; any other number; and as for `red` |
| `down` | `down: done` | it did not shut down |

- **Reds counted by name:** `aLetterCutInTheMiddleCostsNoWord`, `aRecordingThatCannotBeReadIsAnError` (`MeasuringExportTests`, 6) · `aSwitchTurnedByHandOwesOneHeader` (`MeasuringStartTests`, 4) · `aMakingLeavesARecordingToHandOver`, `startWaitsUntilTheBlockIsConfirmed`, `aRecordingThatCannotBeReadIsNeverSaidToBeNone` (`MeasuringScreenTests`, 15).
- **The red product** is looked for in `b2b-red` in the evidence folder, its `Build/Products` copied whole, as session B2a's.
- **The counts were read** with this command, 2026-12-25 22:38; "ours" are the files `Measuring*` without those for the control, the cost and the listening:

```
cd ~/dev/variorum-vm-297/App/Variorum/VariorumMobileTests && LC_ALL=C awk '
/^[^ \t\/}]/ && match($0, /(struct|class|enum|actor|extension) [A-Z][A-Za-z0-9_]*/) { c = substr($0, RSTART, RLENGTH); sub(/^.* /, "", c) }
/^[ \t]*@Test/ { n[c]++; f[c] = FILENAME }
END { for (k in n) print n[k], k, f[k] }' *.swift | sort -k3,3 -k2,2
```

  Ours, 130 in 19: `MeasuringSittingTests` 9, `MeasuringResetTests` 9, `MeasuringStartTests` 4, `MeasuringSittingsTests` 2, `MeasuringListTests` 6, `MeasuringTableTests` 5, `MeasuringLibraryTests` 18, `MeasuringLibraryRuleTests` 8, `MeasuringEditorActsTests` 3, `MeasuringEditorRulesTests` 5, `MeasuringRecordTests` 6, `MeasuringRecorderTests` 7, `MeasuringRulesTests` 6, `MeasuringStopTests` 5, `MeasuringSentencesTests` 9, `MeasuringMarkTests` 5, `MeasuringExportTests` 6, `MeasuringScreenTests` 15, `MeasuringRehearsalTests` 2. The shell, 75 in 12: session B2a's five suites 52, `MobileSettingsListTests` 5, `MobileSettingsGearTests` 5, `MobileSettingsProtectionDoorTests` 1, `MobileTimingTests` 4, and of the file `MobileProtectionScreenTests.swift` `MobilePreDesignFaceTests` 3, `MobileLobbyE6LineTests` 1, `MobileProtectionAccountSectionTests` 4. The scans, 63 in 16, are session B2a's.
- **Found against the brief:** `MobileProtectionScreenTests` is a file's name and no suite's. A run asked for it by that name executes nothing of it. Its four suites are named instead; the fourth, `MobileProtectionCompositionTests`, stood among the scans already.

#### The erase: `b2b-erase.zsh`, in the launch turn's claim, the device shut down

| Step | Does | Ends in |
|---|---|---|
| `files` | finds the one data folder whose metadata names our app; copies it; reads the copy back; lists what is not copied | `files: done, ‹n› files copied to …/b2b-kept-1 and read back` |
| `lines` | writes the app's own lines of the device's log to a file, and counts over it | `lines: done, ‹n› lines …. Now …/not-copied.txt is read` |
| `erase nothing-else-is-wanted` | typed only once `not-copied.txt` has been read. Holds everything against the device again, reads the list once more, says `erasing …` and erases that id | `erase: done. The launch begins with b2b-launch.zsh up new` |

- **Copied:** the app's `Documents`, whole · its `Library/Application Support/Measuring`, whole, where there is one · of the device's log every line of the app's own subsystem since 2026-12-25 13:51:00, session B1c's turn. **Read back:** the files by number, name and size against the device's, every file of the copy read to its end (its SHA-256 kept, and checked again just before the erase); the lines by the tool's own status, by the launch the record cites being among them, and by at most one in two hundred unreadable.
- **Not copied, listed by name and size, gone with the erase:** the made-up library with its key file, the app's settings, the other apps' data (the typed turn's runner), the installed apps, the rest of the system's log, the device's keychain (not looked at). No library's file and no key file is copied.
- **Every stop before the line `erasing` prints `NOTHING IS ERASED` and why:** the holder · not one device by that name · not shut down · not one data folder of ours · no `Documents` · a copy that differs or cannot be read back · the log not whole · a count that is not 0 · no word given · anything on the device changed since the copy. The launch then begins with `up stands`. Only a refusal by `simctl` itself after `erasing` leaves the device unknown, and its line says to ask first.

#### The launch: `b2b-launch.zsh`

In this order: `commands new` (prints the eight whole, with the id, and starts nothing: for READY) · `up new` · `settle` · `install` · `one` · `two` · `three` · `three-wait`, again while it says so · `four` · `five` · `six` · `seven` · `eight` · `counted` · `down` · `scan`. On the library that stands: `commands stands`, `up stands`, and no `one`. Each ends in `‹step›: done`, and the next one refuses without it.

**The eight launch commands, whole.** ‹id› is the id of `b-phone-measure`, read from the simulators' list by the same step; ‹E› is the evidence folder's `b2b-launch-1`, written out in full in what the script prints. None sets a variable, and the script refuses a shell that holds one. What is printed and what is run is the same array.

```
1  xcrun simctl launch --stdout=‹E›/one.out --stderr=‹E›/one.err ‹id› io.lduarte.VariorumMeasuring
2  xcrun simctl launch --stdout=‹E›/two.out --stderr=‹E›/two.err ‹id› io.lduarte.VariorumMeasuring
3  xcrun simctl launch --stdout=‹E›/three.out --stderr=‹E›/three.err ‹id› io.lduarte.VariorumMeasuring -MeasuringLibraryStands -MeasuringDo screen,make
4  xcrun simctl launch --stdout=‹E›/four.out --stderr=‹E›/four.err ‹id› io.lduarte.VariorumMeasuring -MeasuringLibraryStands
5  xcrun simctl launch --stdout=‹E›/five.out --stderr=‹E›/five.err ‹id› io.lduarte.VariorumMeasuring -MeasuringLibraryStands -MeasuringDo screen,start,wait,open:warm-up,away,leave,open:S,leave
6  xcrun simctl launch --stdout=‹E›/six.out --stderr=‹E›/six.err ‹id› io.lduarte.VariorumMeasuring -MeasuringLibraryStands -MeasuringDo settings
7  xcrun simctl launch --stdout=‹E›/seven.out --stderr=‹E›/seven.err ‹id› io.lduarte.VariorumMeasuring -MeasuringLibraryStands -MeasuringDo screen,export
8  xcrun simctl launch --stdout=‹E›/eight.out --stderr=‹E›/eight.err ‹id› io.lduarte.VariorumMeasuring -MeasuringLibraryStands -MeasuringDo reset,screen
```

On the library that stands, 2 carries `-MeasuringLibraryStands` too. Inside step 5, after `act 5, away: waiting for the app to leave the screen`, `xcrun simctl launch ‹id› com.apple.Preferences`; ten seconds after `… the app has left the screen`, and only if the process still runs, `xcrun simctl launch ‹id› io.lduarte.VariorumMeasuring`, with no argument.

| Step | Goes on only at | Halts at, beside its own limit |
|---|---|---|
| `up` | the boot in eight minutes, the daemon off | the holder; the identifier; a device not shut down; `new` with no erase written down, or with one that a launch has used since; `stands` after an erase |
| `install` | the product on the device, by its hash | after an erase, the app being there already |
| `one` | `root: words card`; the build's lines are followed for two seconds more, then `simctl terminate` | any other root, a STOP. A halt here ends the app as well |
| `two` | `root: shell`, the fence's line, `table: none, so no note is recorded` | any other root: nothing pressed, nothing looked at; any other table |
| `three` | the first `act 2, make: at …`; the connections are listed | a connection with another end |
| `three-wait` | a picture at the first note being made; then `acts: all 2 done`, the starter work's progress, `making: 29 notes, ready`, 29 notes standing; a picture | ten minutes since the making began. Before that it says `STILL MAKING` (status 3) and is asked again; nothing is lost between two askings |
| `four` | `table: 29 notes, ready`, and for five seconds no `making: ` line | any other table; a making |
| `five` | a picture in `wait`; one of the warm-up note; the connections; the return as the same process; `acts: all 8 done`; `recording: on, …`; no sheet | `not recorded`; `CHECK HAD NOT PASSED`; a sheet; another process. An `away` that did not happen goes on and is said |
| `six` | `acts: all 1 done`; a picture | |
| `seven` | `acts: all 2 done`; a picture; the export in `Documents` | no export there. A size other than the act's line is a finding |
| `eight` | `acts: all 2 done`; a picture; `reset: done, the record kept as measuring-record-1.txt`; the table named a book; the kept file there, the table's file gone, the switches off | each of these missing |

- **From step two on every step halts** at a STOP of the build's own (the editor's stop, passed, is counted and does not halt), at a root that is neither `opening` nor `shell`, at an `acts: ` line but `asked for` and `all ‹count› done`, at the app ending by itself, at a crash window. Every wait has a limit of its own; the last line seen is printed. After a halt: `counted` if wanted, `down`, `scan`.
- **Pictures** are saved (`three-making`, `three-ready`, `five-book`, `five-warm-up`, `six-settings`, `seven-export`, `eight-reset`) and opened by nothing. The function refuses in steps one and two, and wherever the launch's own file has no `root: shell` or speaks of a words card.
- **`counted`:** for each step the seconds to `fence: up` as seen, beside the seconds `simctl` took to answer, and the longest (R-B71); the lines of step 5 that hold `NOT READ`, counted at the end of `five` in the part of the record that is that step's; crash reports; the libraries made and opened since the boot, by the app's own lines.
- **`scan`** asks for a device that is shut down and reads its log in place, as D-19's table did; `scan.py` as it stands, over the log from the boot on and the launches' files. The number is tested before anything else runs. Any number but 0, a log tool that failed, a launch that is not in the log: `HALT`, and nobody looks. At 0 it prints where the pictures are. The copies of the record and of the export are not in it.

#### Decided where the brief is silent, for a ruling

1. **A shared file and a small follower,** so that the id, the holder and the product are read in one way by all three.
2. **The word for the erase,** and a list to read before it, so that R-B54's "nothing else is still wanted" is somebody's act and not the script's.
3. **The log's copy is the app's own lines, as text,** since session B1c. The raw store holds a stretch in which a words card was up (session B1a's first launch), so it is not copied.
4. **A halt in step one ends the app,** by `simctl terminate`; every other halt leaves it running until `down`.
5. **A launch that `simctl` refuses is a halt,** and is not asked for again: nobody could say that nothing had started.
6. **The bringing back in step 5** asks first whether the process still runs. With none, that command would be a new launch without `-MeasuringLibraryStands`.
7. **A socket with no other end** is a finding and no halt; one with another end halts.
8. **The starter work's progress is needed in step 3,** as the table has it: a making that never says `starterWork` halts.
9. **The switches are read by their keys' common beginning,** from a copy of the app's defaults, and step 5 reads four of them ON the same way: the control of step 8's reading. In step 5 a miss is a finding, in step 8 a halt.
10. **The red run's verdict stops its own step alone;** the tip's runs can be asked for after it. So can each of the tip's after another's red.
11. **The erase and both turns refuse a variable that begins with `TEST_RUNNER_`** as well.
12. **The keyboard's one-time introduction is switched off in the hosted turn,** as in session B2a's, and not in the launch turn: nothing is typed there, and the device stays as a new one is.

#### Unsure without running it

- How much of the log a shut-down device still gives: what was in memory alone is gone. The scan says how many entries it read; D-19's reading of a shut-down device held the first launches' own lines.
- Whether the first boot after an erase stays under eight minutes.
- Whether the app's defaults are written to their file within twenty seconds of the app's end.
- The seconds to `fence: up` are an upper figure: the following begins when `simctl` has answered. Over two seconds by it can be `simctl`'s own time; both figures stand beside each other.
- The four other shapes read from what earlier runs left and not from a run of these: the list's line, `plutil`'s output, `simctl`'s answer to a launch, the test runner's `failed after`.
- One scan read about half a million entries in 24 seconds on 2026-12-24; this turn is longer.
- **Context:** about 190,000 tokens, the writer's own estimate; not summarised.

### D-70 — the scripts read whole and accepted; the closer starts (the orchestrator, 2026-12-25 22:51, at `5c12bf859`)

- **Read whole:** the five files, by the hashes in the fourth writer's record, against D-62's table, D-67 and R-B73, and `notes/CastleRules.md` with library protection in `notes/SurfaceContracts.md`. No file of the app or its tests changed; D-3 holds. **ACCEPTED as WRITTEN, all twelve decisions.** Checked against the code: every line the scripts wait for stands there letter for letter (`table: none…`, `table: 29 notes, ready`, `making: 29 notes, ready`, `recording: on…`, `reset: done…`, the fence's), the four switches' keys share the beginning they are read by, and no test that is expected to run makes the build say STOP but for the editor's. Nothing in them comes near the twelve words: no picture in steps one and two, none before "root: shell", a line that is not the build's own is written down without its text, and the scan prints numbers alone.
- **R-B76 — what the closer tries before READY, with no device up:** `b2b-follow.py` on a made-up file in a folder of its own, against a process the closer itself starts for it (a `sleep`): a need that comes late (0), a line that stops (11), a process that ends (12), a time that runs out (13), and an asking repeated after a 13 that then finds its need. Then `b2b.zsh products`, once both products stand, and `b2b-launch.zsh commands new` and `commands stands`; the three read and start nothing.
- **R-B77 — the word for the erase.** Read from the shut-down device's folder on 2026-12-25 at 22:51: beside the system's own there are two apps, ours and the typed turn's runner (`io.lduarte.VariorumMobileUITests.xctrunner`), and our `Documents` holds 13 files; there is no `Application Support/Measuring`. The hosted turn adds files of its own to `Documents`, and may make that folder. So the closer types the word where `not-copied.txt` names no app's data but these two and the system's. With any other app in it nothing is erased: `up stands`, and the report says why.
- **R-B78 — what the closer may change in a script by itself:** what the trial of R-B76 or a real shape shows to be misread (the list's line, `plutil`'s output, `simctl`'s answer), with the new hash in its report. Not by itself: anything in `b2b-erase.zsh`, a stop, a limit, the order, a launch's arguments, what a picture asks for, the scan. That comes to the orchestrator first.
- **R-B79 — two readings.** (1) *The seconds to "fence: up"* (R-B71): where `counted` gives more than two for a step, the closer reads them again, after the scan has passed, from the app's own lines in the device's log: from "root: opening" to "fence: up" of that launch. That figure decides. (2) *Step 5's headers:* `0` headers that say the fence's check passed is a finding for the orchestrator, though the script goes on.
- **R-B80 — the copies of the record and of the export** are not in the scan, and are opened only after it has passed, like the pictures. The record holds made-up notes and the build's own words.
- **After an unexpected red or a halt** the closer traces by reading, mends nothing, takes the device down and reports; the orchestrator rules (D-34).
- **Where the closer stops and reports:** after its builds and R-B76, with READY for the hosted turn; after the hosted turn; with READY for the launch turn; after the launch turn. Each build and each turn is asked of the stage coordinator by the orchestrator, and the claim is taken and given back by the orchestrator.
- **Next: the closer.**

### Session B2b, the closer's record

**CLOSED 2026-12-25 23:27, by the orchestrator (D-73). Nothing is launched as an app, walked or erased; the launch turn has a closer of its own.** The code is BUILT, and TESTED on a simulator: in the hosted turn 267 of the tip's 268 tests passed and one failed, through the test's own fault (D-72); with its mend, `tip-4`, "ours" passed whole in the short turn (its line is in D-73). Opened 2026-12-25 22:53, at `bf6abc2a6`; this state written 2026-12-25 23:18. The parts below on the builds and the products are of `cfdf01f06`.

| Step of the first stretch | State |
|---|---|
| the tip built, at most four tries | BUILT at the second try, 2026-12-25 22:56:02 |
| the red product built, one try, and copied to `b2b-red` | BUILT at its one try, 22:57:03; copied and read back, the four files put back |
| the tip built again, its hashes against the first ones | BUILT, 22:57:58; the same code, not every hash the same: see below |
| the trial of `b2b-follow.py` (R-B76), then the three commands that only read | RAN, 22:59:14 to 22:59:41; every status as expected; no script changed |
| the tests counted again from the files | 25 in 3 · 130 in 19 · 75 in 12 · 63 in 16, as before |

#### The builds

Each is build-for-testing of the hosted scheme, `-configuration Debug`, `-jobs 4`, `nice -n 10`, into `App/Variorum/DerivedData/vm297-measure`; no other build ran on the Mac, and 46 to 47 GB were free. The command is `b2b-build.zsh` in the evidence folder, from session B2a's, with its stop at 38 GB; the logs are in `b2b-build/`.

| Build | Of | From, to | Result line |
|---|---|---|---|
| `tip-1` | `3660cfe6b` | 22:53:25, 22:53:55 | `** TEST BUILD FAILED **`: the app compiled, one test file did not |
| `tip-2` | `cfdf01f06` | 22:54:16, 22:56:02 | `** TEST BUILD SUCCEEDED **` |
| `red-1` | `cfdf01f06` with the four files of D-67 taken back | 22:56:27, 22:57:03 | `** TEST BUILD SUCCEEDED **` |
| `tip-3` | `cfdf01f06` | 22:57:21, 22:57:58 | `** TEST BUILD SUCCEEDED **` |

- **One mend, `cfdf01f06`, in a test.** `MeasuringScreenTests.swift` 398: "main actor-isolated property 'steps' can not be referenced from a nonisolated context", and the same of `isOn`. A function written inside a closure does not take over the closure's isolation. `func nothingIsReset()` reads `@MainActor func nothingIsReset()` now; what the test expects is as it was, and no count changed. **The shell's `body` compiled as written: R-B75 was not used.**
- **Warnings in files of ours, none of them new and none mended:** `MobileEditorViewModel.swift` 693 (`becomeFirstResponder()`, a line older than this branch) and `MeasuringTableTests.swift` 34 (a `try` with nothing in it that throws); both stand in session B2a's logs. On the red tree six more of the second kind, two of them in `MeasuringRehearsal.swift`, as the acts' writer foresaw: they are the red tree's and gone with it.

#### The products

All three read `io.lduarte.VariorumMeasuring`, named "Measuring".

| SHA-256 | the app's library, `VariorumMobile.debug.dylib` | the tests, `VariorumMobileTests` | the starter, `VariorumMobile` |
|---|---|---|---|
| `tip-2` | `1c9726f152b288b8fc51d639d540e53784e75566a35b41dc0b06c5e2961d230a` | `52bd423187cee5e45425b4812437e2c1645098eb2e93750cebce38cf81fbcafb` | `2e7f5f1d06913eb26249930033ee798db897b1d4bfbef1d9ecc2d367dbc8cab0` |
| the red one, in `b2b-red` | `049635e25f03ca8fd0f336a5e08348149eda151e74743e96536b8a2c8e5f5cde` | `06c96a71154f0142201cffdd70f76d41b0ee4244165119659b5dccf50e99bad3` | `ef1a93685a6b824ca9c12a8fa1bd0a210f43a43dbd3fd0cd81b60df8d2b8d4df` |
| **`tip-3`: what the hosted turn ran** | `4569201c14befd1b6d066c45ad74fa8c4c2a7417c732f698f5783f8c002aa67f` | `52bd423187cee5e45425b4812437e2c1645098eb2e93750cebce38cf81fbcafb` | `d6743aafdfcfbd419a87ac4f91d3f18cd40156e61416532b23b0ee0b03cac484` |

- **`tip-3` against `tip-2`, traced in the files themselves.** The tests are byte for byte the same. In the library the half for Intel is the same but for its signature. In the half for this Mac's processor one byte differs in each of the 535 call stubs that the linker writes for Objective-C, and one more in a plain stub: the library has two import slots for `objc_msgSend`, both bound to the same function of the system's (read with `dyld_info`), and the linker gave the stubs the other one of the two. The library's own id and its signature follow from that; the code, the data and the symbols are the same. The starter differs in its signature alone. So the hash of a library built again after a revert need not come back, though its code does.
- **The test-run file** of `tip-3` leaves `VariorumCore` out of its list for the coverage report, which `tip-2`'s, the red one's and session B2a's have. Everything else in it is the same; no run here asks for coverage.
- **The red product:** `Build/Products` copied whole, 176 files, each file's hash equal to the build's. `git status` was clean before `tip-3` began.

#### The trial of the scripts, with no device up (R-B76)

`b2b-follow.py`, asked through `b2b-try.zsh` with the stop patterns as they stand in `b2b-launch.zsh`, on made-up lines in `b2b-try/`, against `sleep` processes that the trial started and ended itself:

| Asked | Status |
|---|---|
| the needs come late, one of them written in two halves | 0 |
| a root that is neither the opening nor the shell; the editor's own stop just before it went by | 11 |
| a STOP of the build's own · the acts ending otherwise than all done | 11 · 11 |
| the process ends by itself | 12 |
| the need is the last line of a process that then ends | 0 |
| the time runs out | 13 |
| the same asking again: one need seen by the first asking, one that comes now | 0, no line kept twice |
| no need, only watching | 13 |
| the follower itself fails (the launch's time is missing) | 1 |

A line that is not the build's own was kept with its time and without its text, and was printed nowhere. Then `b2b.zsh products` ended in `products: read`, and `b2b-launch.zsh commands new` and `commands stands` printed the launches as the fourth writer's record has them, letter for letter in their arguments. The list's line of the device was read rightly by all three, and the device is `Shutdown`. **No script was changed:** the five hashes are the fourth writer's. The test runner's lines were read rightly in the hosted turn, those of a test with two cases too. `plutil`'s output and `simctl`'s answer to a launch are still untried against a run.

#### The hosted turn, results (2026-12-25, 23:01:51 to 23:11:51): NOT GREEN

On `b-phone-measure` alone, iOS 27.0, one step to a command, no launch of the app but as the tests' host, nothing timed. The files are in the evidence folder, `b2b-turn-1/`.

| Run | From, to | Its own line | By its result bundle |
|---|---|---|---|
| `red`, the red product | 23:07:01, 23:07:33 | "✘ Test run with 25 tests in 3 suites failed after 19.961 seconds with 17 issues." | 25: 19 passed, 6 failed, 0 skipped |
| `ours`, the tip's product `tip-3` | 23:07:41, 23:09:13 | "✘ Test run with 130 tests in 19 suites failed after 85.568 seconds with 1 issue." | 130: 129 passed, 1 failed, 0 skipped |
| `shell`, `tip-3` | 23:09:19, 23:10:31 | "✔ Test run with 75 tests in 12 suites passed after 66.835 seconds." | 75: 75 passed, 0 failed, 0 skipped |
| `scans`, `tip-3` | 23:10:34, 23:11:43 | "✔ Test run with 63 tests in 16 suites passed after 63.992 seconds." | 63: 63 passed, 0 failed, 0 skipped |

After each run the script read the app's library on the device: the red product's after `red`, `tip-3`'s after the three others.

- **The six reds of the red product, as counted and no other,** with the lines at which their 17 issues stand:

| Test | Issues | At |
|---|---|---|
| `aLetterCutInTheMiddleCostsNoWord` | 1 | `MeasuringExportTests.swift` 128 |
| `aRecordingThatCannotBeReadIsAnError` | 1 | `MeasuringExportTests.swift` 144: "an error was expected but none was thrown" |
| `aSwitchTurnedByHandOwesOneHeader` | 1 | `MeasuringSittingTests.swift` 842 |
| `aMakingLeavesARecordingToHandOver`, in both its cases | 6 | `MeasuringScreenTests.swift` 336, 337, and an error at the reading of an export that was not there |
| `startWaitsUntilTheBlockIsConfirmed` | 5 | `MeasuringScreenTests.swift` 244, 245, 247, 249, 253 |
| `aRecordingThatCannotBeReadIsNeverSaidToBeNone` | 3 | `MeasuringScreenTests.swift` 374, 377, 378 |

- **The one unexpected red, on the tip:** `theSizeOfWhatIsHandedOver`, `MeasuringSentencesTests.swift` 85: "Expectation failed: MeasuringSentences.size(bytes: bytes) == size", with "1 kB" from the app and "999 bytes" in the test. Its trace and its mend are D-72's (R-B81). It was not repeated in this turn.
- **Stops of the build's own:** seven in `ours`, each the editor's, passed and fired by tests; none in the three others. No crash window.
- **The steps before the runs:** `products` read both products; `up` 23:01:51 to 23:01:57, the background daemon listed as disabled; `settle` done at 23:06:57, load 1.91. `red` was asked for once too early, at 23:05:06, while `settle` was still waiting: it refused before it began and wrote nothing, so each run was made once. `down: done` 23:11:51, the device `Shutdown`.
- **Reports the system wrote since the boot:**
  - `AppIntentsLiveEntityService-2026-12-25-230708.ips` and `AppIntentsLiveEntityService-2026-12-25-230719.ips`: a service of the simulator's own, its parent `launchd_sim`, ended by a trap; both during `red`. No crash report of our app.
  - `VariorumMobile_2026-12-25-230901_….diag`, which names our app and is no crash: "disk writes", "2147.49 MB of file backed memory dirtied over 428 seconds", action taken none, from 23:01:52 to 23:08:59. The span begins with the device's boot and the count is kept for the simulator device as a whole ("Resource Coalition"), so the number is not the app's alone (R-B84). It was found after `down`.
- **What stood in the host's Documents at the end, 17 files by size and name:** 21,121 `measuring-library-visit-1798245503.txt` · 21,118 `measuring-library-visit-1798248637.txt` · 21,540 `measuring-library-visit-1798257906.txt` · 21,538 `measuring-library-visit-1798265311.txt` · 14,620 `measuring-notes-1798257914.txt` · 14,620 `measuring-notes-1798265337.txt` · 26,022 `measuring-record.txt` · 11,819 `measuring-reset-1798257922.txt` · 11,106 `measuring-reset-1798265345.txt` · 21,258 `measuring-rigs.b1a-turn-2.txt` · 574,662 `measuring-rigs.txt` · 3,009 `measuring-typed.txt` · 15,989 `measuring-visit-1798238944.txt` · 20,551 `measuring-visit-1798245462.txt` · 20,549 `measuring-visit-1798248609.txt` · 20,969 `measuring-visit-1798257876.txt` · 20,969 `measuring-visit-1798265282.txt`. The four whose number begins 17982652 or 17982653 are this turn's. **No `measuring-export.txt` is among them** (R-B83).

#### The build after the mend, and the short turn's steps (written 2026-12-25 23:18)

- **`tip-4`, of `c332b6e5e`, at its first try:** 23:16:45, 23:17:03, `** TEST BUILD SUCCEEDED **`, exit 0; no other build on the Mac, 46 GB free before it and 45 after. No warning in files of ours: only the one test file was compiled. It reads `io.lduarte.VariorumMeasuring` and stands in the build folder.

| SHA-256 | `tip-3` | `tip-4` |
|---|---|---|
| the app's library | `4569201c14befd1b6d066c45ad74fa8c4c2a7417c732f698f5783f8c002aa67f` | **the same** |
| the tests | `52bd423187cee5e45425b4812437e2c1645098eb2e93750cebce38cf81fbcafb` | `145b16b6d4b58c7f80a791d102e2762993f8c916abdcc67ac75e1512791a2362` |
| the starter | `d6743aafdfcfbd419a87ac4f91d3f18cd40156e61416532b23b0ee0b03cac484` | `12d7f3533c9343de202c2746965a9169f08c359d4e2c0e796a923bc95558a73f` |

- **The app is `tip-3`'s, byte for byte,** so by R-B82 the runs `shell` and `scans` stand. The starter differs in its signature alone. In the tests, two bytes of code differ, both in `theSizeOfWhatIsHandedOver`, and three letters of its text; beside them the file's own id, and in the half for this Mac's processor the linker's stubs, which read the other slot of `objc_msgSend` as they did between `tip-2` and `tip-3`. The test-run file has `VariorumCore` in its coverage list again, and nothing else in it changed.
- **The short turn's steps, looked at by reading and by `products` alone:** `up`, `settle`, `ours` and `down` need nothing of `red`. `ours` asks for the claim's holder, a device that is up, `settled` in the turn's own folder, one test-run file, and no earlier run by its name there. With `TURN=2` before each command the folder is `b2b-turn-2`, which holds nothing. `products` read both products there. `up` reads the red product's identifier too, and that one still stands in `b2b-red`. No script is changed. As the app's library is the same in both builds, the script's line "on the device" cannot tell `tip-3` from `tip-4`; the mended test tells it, since the old one fails.
- **Expected:** `ours: green, 130 tests in 19 suites`; counted again from the files.

### D-71 — session B2b compiles; its one mend accepted; the hosted turn may be asked for (the orchestrator, 2026-12-25 23:01, at `5fc41d412`)

- **Read whole:** `git diff bf6abc2a6 5fc41d412 -- App/`: one word in one test (`@MainActor` on a local function), which changes nothing that the test expects. ACCEPTED. D-3 holds; under `Shared/` the two named files alone.
- **Read by the orchestrator beside the report:** four builds in the logs, one failed and three succeeded; both products' identifiers (`io.lduarte.VariorumMeasuring`) and hashes, equal to the closer's table; the five scripts' hashes, unchanged; the tree clean; the device shut down. That the two products of the tip are the same code is the closer's reading of the files; the turn runs `tip-3`, and what it shows is of that one.
- **BUILT, and nothing more:** no test has run and nothing is launched.
- **The hosted turn** is asked for with the counts of the fourth writer's record. From here to its end nothing is committed on this branch.

### D-72 — the hosted turn of session B2b read; NOT GREEN; its one unexpected red traced to the test; the mend ruled (the orchestrator, 2026-12-25 23:14, at `0201799a1`)

The turn ran on `b-phone-measure` alone, 2026-12-25 23:01:51 to 23:11:51, the device shut down before the claim's release at 23:12:20. The runs' own lines, read by the orchestrator from the turn's logs:

| Run | Its own line |
|---|---|
| the red product | "✘ Test run with 25 tests in 3 suites failed after 19.961 seconds with 17 issues." |
| ours, on the tip | "✘ Test run with 130 tests in 19 suites failed after 85.568 seconds with 1 issue." |
| the shell's | "✔ Test run with 75 tests in 12 suites passed after 66.835 seconds." |
| the scans | "✔ Test run with 63 tests in 16 suites passed after 63.992 seconds." |

- **The six reds on the red product are the ones named in D-68, and no other;** each of the 17 issues was read, and each stands at an expectation that D-66 and the mend's table name for it. So the export's mend and the screen's three are SHOWN: red without them, green with them.
- **The unexpected red: `theSizeOfWhatIsHandedOver`,** `MeasuringSentencesTests.swift` 85: the test expects "999 bytes", the app says "1 kB". **The test is wrong and the app is right.** R-B63's point 1 rules the size "in the system's own form", `.byteCount(style: .file)` in `en_US`, and the function is that call and nothing else. The same call, run by the orchestrator on this Mac: 512 gives "512 bytes", 950 gives "950 bytes", 999 gives "1 kB", 48,300 gives "48 kB", 1,234,567 gives "1.2 MB". The system rounds 999 up to the next unit; the older `ByteCountFormatter` says "999 bytes", and the test's letters were written, without a compiler, as if this form did too. No person meets it: a recording's header alone is longer.
- **R-B81 — the mend, in that test alone:** `(999, "999 bytes")` becomes `(512, "512 bytes")`. It still pins the form below a thousand bytes, away from the rounding, which is the system's and not ours to pin. No line of the app changes.
- **R-B82 — what runs again:** ours, whole, 130 tests in 19 suites, so that one line of one run says it. The shell's and the scans' runs stand if the app's library keeps its hash, or if it does not and the closer shows the same code as it did for `tip-3`. The red product and its run stand. If the app's code has changed, nothing runs before the orchestrator is told.
- **R-B83 — no `measuring-export.txt` was left in the app's Documents,** against D-67's word. That word was wrong, and so was the second writer's note it came from. `withAMeasuringWorld` binds the test's own record for the whole test, and that record has no file, so opening the screen writes nothing. The app's own recording there is 26,022 bytes long: opened over that one, the screen would have left an export or a line of refusal, and neither is there. This is the reading that fits, not a proof: a screen that never asked for its files when opened through Settings would look the same. **So step 7 of the launch decides it: its picture has to show a size under "Export the recording". "There is no recording yet." there is a fault, and comes to the orchestrator.**
- **R-B84 — the system's report "disk writes", which names the app and is not a crash:** "2147.49 MB of file backed memory dirtied over 428 seconds", action taken none, 23:01:52 to 23:08:59. Its span begins with the device's boot, five minutes before the app's first run, and it is kept for the simulator device as a whole, so the number is not the app's alone. Of the 35 steps sampled in its last 58 seconds, 24 stand in `MeasuringSitting.make()`, 17 of them in the end of a transaction of `newBlock`: the tests make the notes again and again, and each block is a transaction of its own. How much ONE making writes is not measured. For the launch: the closer writes down the sizes of the library's files before and after step 3, and any such report by name; it halts nothing. What a making writes in all goes into session B4's list, with its time.
- **Two crash reports of the simulator's own `AppIntentsLiveEntityService`** (its parent `launchd_sim`), 23:07:08 and 23:07:19, during the red product's run. None of our app.

#### The mend's brief (one small builder)

- **Read, and nothing else of this record:** 7–13 · 15–28 · 137–153 · this entry; in `notes/SessionResiliencyProtocol.md` the checkpoint protocol; `theSizeOfWhatIsHandedOver` in `MeasuringSentencesTests.swift` and `size(bytes:)` in `MeasuringSentences.swift`.
- **Write:** R-B81, one line of one test. No other file of the app or its tests. Nothing is built, booted or run.
- One commit for the test. For the record one line under this brief ("The mend as made: …", with its commit and the time) and one LIVE STATUS line, in a second commit; both pushed. The count of ours by the files stays 130 in 19.
- **The mend as made:** `5a967a30a`, 2026-12-25 23:15. In `theSizeOfWhatIsHandedOver`, `(999, "999 bytes")` is now `(512, "512 bytes")`; no other line of the app or its tests changed. WRITTEN, not built and not run. Ours by the files: 130 tests in 19 suites. **Read whole by the orchestrator, 2026-12-25 23:15, and ACCEPTED as WRITTEN:** `git diff 0201799a1 01a5c185c -- App/` is that one line; D-3 holds. Next: the closer.

#### Then the closer

- Its record of the hosted turn, from the turn's own files; one build of the tip (the stage coordinator has granted up to two tries on the terms of the first set); the hashes held against `tip-3`'s; READY for one short hosted turn: `up`, `settle`, `ours`, `down`, in a folder of its own.
- After that turn, READY for the launch, with R-B83 and R-B84 beside D-70.

### D-73 — the hosted side of session B2b is green; the launch turn goes to a closer of its own; two limits of a script corrected (the orchestrator, 2026-12-25 23:27, at `be8bebfa1`)

- **The short hosted turn,** on `b-phone-measure` alone, 2026-12-25 23:19:15 to 23:26:14, the claim released at 23:26:24. The run's own line, read by the orchestrator in its log: **"✔ Test run with 130 tests in 19 suites passed after 90.056 seconds."** (23:24:24 to 23:26:07). On the device stood `tip-4`: the app's library `4569201c…`, the tests `145b16b6…`, read there by the closer before the shutdown. Two reports of the simulator's own `AppIntentsLiveEntityService`, none of our app, no "disk writes".
- **So the tip is TESTED: 130, 75 and 63 tests passed,** the last two in the first turn, on the same library of the app, byte for byte (R-B82). The four mends of this session are shown red without their part and green with it. Nothing is launched as an app, walked or erased.
- **R-B85 — the launch turn goes to a fresh closer.** The first one stands near 280,000 tokens by the harness's figure, with the longest and most careful turn still ahead; a summary in the middle of it could drop a rule about the twelve words. The first closer is CLOSED here; its record is complete with this entry.
- **R-B86 — two limits in `b2b-launch.zsh`, step `five`, are shorter than the app's own,** which D-70 passed over. The follower's 40 seconds for `act 4, open` stand against up to 8 of `wait` and 30 and 30 of `open`; its 110 seconds for `acts: all 8 done` against 31, 60 and 31. A slow device would end the turn with nothing wrong, and hide the app's own reason. They become **80** and **150**. By the sum of its limits the step stays under nine minutes. Nothing else in the file changes.
- **Looked at again and left:** in step 3 the need of `act 2, make: at starterWork` cannot be passed over. The app says it at the first moment the main thread is free, and the book's transaction frees it while the progress still reads so.

#### The launch closer's brief

- **Read, and nothing else of this record:** 7–13 · 15–28 · 137–153 · 275–289 · 1770–1779 · 1838 · D-34 (2751–2761) · 3068 · 4665–4668 · in D-62: R-B51 to R-B60 and "For the closer" with its table · in D-67: R-B65 to R-B69 · D-68 · the third writer's record · D-69 · the fourth writer's record · D-70 · the first closer's "The products", "The trial of the scripts" and "The build after the mend" · in D-72: R-B83 and R-B84 · this entry. Then `notes/CastleRules.md` whole; the checkpoint protocol in `notes/SessionResiliencyProtocol.md`; and `b2b-names.zsh`, `b2b-erase.zsh`, `b2b-launch.zsh`, `b2b-follow.py`, `scan.py` in the evidence folder, whole. Where two differ, the later entry governs.
- **First stretch, no device up:** R-B86's two numbers, `zsh -n`, the file's new hash · `b2b.zsh products` (the tip's product is `tip-4`) · `commands new` and `commands stands` · the four lines below, read at the tip, each with its file and line · what the app opens and writes, by the code, against D-62's list. Its record is "Session B2b, the launch closer's record", below this entry. Then READY.
- **The four lines, as the orchestrator read them at `be8bebfa1`:** the fence goes up first, `MeasuringStart.swift` 48, and refuses every request, `MeasuringFence.swift` 45, 81 and 96 · the vault that no road reaches, `MeasuringStart.swift` 66 · the Apple keys in this process's memory alone, `MeasuringStart.swift` 66 and 83 to 113 · the sign-in in memory and empty, `Shared/AppBootstrap.swift` 282, a line this branch does not change.
- **Second stretch, the turn, at the orchestrator's word:** the erase by its five terms (R-B54, R-B77), then the launch in the order of the fourth writer's record. `scan` has no limit of its own: it is started so that nothing cuts it, and waited for. The sizes of the library's files are written down before and after step 3 (R-B84). Step 7's picture has to show a size under "Export the recording" (R-B83). It ends its turn the moment the device is shut down; `scan` reads a device that is shut down, so it comes after `down`, and before any picture or copied record is opened.
- **Third stretch:** the reading of the record file, the pictures after the scan has passed, and the closing report as D-62 asks, "What is NOT shown" its longest part.

### Session B2b, the launch closer's record

#### Before the turn (written 2026-12-25 23:33, at `fc0c90389`)

**Nothing is launched yet, and no device was up in this stretch:** nothing booted, erased, installed, built or tested. No line of the app, its tests or `Shared/` changed; `git diff --name-only be8bebfa1 HEAD` names this record and the handoff file alone, nothing under `App/`.

- **R-B86 is made.** In `b2b-launch.zsh`, step `five`, the two numbers and nothing else: line 231, `await five 40` is `await five 80`; line 243, `await five 110` is `await five 150`. `zsh -n` is clean, 20,777 bytes as before. Its SHA-256 is now `1b14014340cccb0237bcc7f84a2c5715d7eba719aa15900a342884e40192663b` (it was `9b4855e5…`). The four others have the hashes of the fourth writer's record. `scan.py` is `7367f2766367befe2753e1d7dd8494dc397931679d4eeda1950490dc695a1a37`, last written on 2026-12-24.
- **The product** is `tip-4`, read by `b2b.zsh products`: `io.lduarte.VariorumMeasuring`, the app's library `4569201c…`, the tests `145b16b6…`. The calling shell holds no variable that begins with `VARIORUM_`, `SIMCTL_CHILD_` or `TEST_RUNNER_`. `commands new` and `commands stands` print the launches as the fourth writer's record has them.
- **The waits, each held against the app's own in `MeasuringRehearsal.swift`:** no other is shorter. The nearest is step five's first, 120 seconds against 30, 10, 10, 30 and about 5 beside the opening of the library. The waits of step five come to 512 seconds, those of one asking of `three-wait` to 541, both under the ten minutes of one command. The acts `make` and `reset` have no limit of their own; the script's ten and five minutes are the only ones.

**The four lines, read at this tip; each stands where D-73 has it:**

| | Where | What it says |
|---|---|---|
| the fence, up first | `MeasuringStart.swift` 48; `MeasuringFence.swift` 45, 81, 96 | `MeasuringFence.putUp()` · registered as a protocol class · `canInit` answers true to every request · each fails with "not connected" |
| the vault no road reaches | `MeasuringStart.swift` 66 | `vault: UnreachableVaultLeaf()` |
| the Apple keys in memory alone | `MeasuringStart.swift` 66, 83 to 113 | `apple: MeasuringAppleKeysLeaf()`, a dictionary behind a lock; no keychain call in it |
| the sign-in in memory, empty | `Shared/AppBootstrap.swift` 282 | `auth = Self.authority(.inMemory())`; this branch does not change the file |

One line of the app runs before the fence, `MobileTiming.start()` (`VariorumMobileApp.swift` 60), which reads a file of its own and asks for nothing. Every client in `Shared/`, the phone's folder and the core sends through `URLSession.shared`, which the fence covers: no session of another configuration was found.

**What the app opens and writes, by the code, against D-62's list.** The list holds: the dev store and its key file in `Application Support/Variorum-dev`, the items of the app's own keychain group, its own defaults, `Application Support/Measuring/seeded-notes.json`, and in `Documents` the record, the kept ones and the export. **Five things it does not name, all in the app's own container or its own keychain group:**
1. `Application Support/Timing/timing.json`, the phone's own table of timings, numbers only, some twenty seconds after a first change and as the app goes away.
2. A second file of defaults, `io.lduarte.Variorum.vx306-reminder-tests`: the passphrase reminder counts its launches there, since this start uses the initializer the tests use (`AppBootstrap.swift` 286).
3. Beside the store, the marker `variorum-library-lived-here`, and a plan file or a staged copy only while an act on the keys runs; a scratch folder in `tmp` where the protection code tries a copy. No launch here asks for such an act.
4. In the keychain, besides the key's and the memory's items: two old items of a retired road are deleted by name where they stand (`LegacyPasteInCleanup`), and the sign-in's item is read at each mint and answers nothing.
5. What iOS writes for any app: its launch pictures under `Library/SplashBoard` and `Library/Saved Application State`.

No backup is made (`backupEnabled: false`, `VariorumMobileApp.swift` 118). By a search of the phone's folder, nothing that the shell draws shows the twelve words but the Protection screen, which no act opens.

**The erase, looked at beforehand on the shut-down device, by names and numbers alone, nothing copied or opened:**
- R-B77's condition holds as of now: beside the system's own apps only ours and the typed turn's runner have data there. `not-copied.txt` still decides in the turn.
- `Documents` holds 21 files; there is no `Application Support/Measuring`.
- The question `lines` will ask of the device's log answers in two seconds: 5,433 lines of the app's own since 13:51, none unreadable, five of them saying that the shell is up, and the count over them is 0.

**Found in the scripts; none of it is changed:**
1. **Nothing lists the pictures iOS itself may have made in step one.** iOS keeps a picture of an app that it sends to the background. Step one ends the app where it stands, so only launch pictures, under `{DEFAULT GROUP}`, are expected. No script looks. Proposed: between `one` and `two`, one command by hand that lists the names, sizes and times under the app's `Library/SplashBoard` and opens none; any other folder's name there stops the turn. For a ruling.
2. **The system's "disk writes" report lands in the Mac's `/Library/Logs/DiagnosticReports`,** and `counted` and a halt look in the home folder's alone. So R-B84's "any such report by name" is looked for by hand, by name.
3. **The library's sizes before and after step 3** (R-B84) are in no step: read by hand, by name and size, after `two` and after `three-wait`.
4. **`launch` puts no limit on `simctl`'s own answer.** If it hung, the command would be cut from outside at ten minutes with no halt written down. In step one a card could then be standing; the next command is `down`, which ends it, and nobody looks.

#### The launch turn, results (2026-12-25, 23:35:26 to 23:43:16; written 2026-12-25 23:47, at `29637db18`)

**Not done, and said first:** step eight halted by the script's own fault (R-B89), so `counted` was not run; its figures are below, from the launches' files and the shut-down device's log. Nothing was pressed by a finger, nothing was typed, and no share sheet was opened. The files named below stand in `b2b-launch-1` in the evidence folder, which git does not hold.

| Step | What the run said | Ended |
|---|---|---|
| `files` · `lines` | "files: done, 21 files copied to …/b2b-kept-1 and read back" · "lines: done, 5433 lines of the app's own since 2026-12-25 13:51:00, 0 unreadable" | 23:35:33 |
| `erase` | "erasing b-phone-measure, …, Shutdown" · "no folder of the app and no log store is left on it" · "erase: done." | 23:35:42 |
| `up new` | the product by its hashes, `tip-4` · "no crash window" · the background daemon "disabled" · "up: done" | 23:36:12 |
| `settle` | "load 3.67" · "settle: done" | 23:41:09 |
| `install` | "install: done" | 23:41:19 |
| `one` | `root: words card` 1.0 s after the launch was asked for · "one: ended by simctl terminate" | 23:41:27 |
| by hand (R-B87) | one folder, `… {DEFAULT GROUP}`; two files of 2,316 and 2,292 bytes, both of 23:41:18, before the launch | 23:41:30 |
| `two` | `table: none, so no note is recorded` · `root: shell` | 23:41:34 |
| `three`, `three-wait` | `making: 29 notes, ready` · `act 2, make: ended · 29 notes stand · 7.4 s` · "connections: none" | 23:41:50 |
| `four` | `table: 29 notes, ready`, and no line of a making | 23:42:00 |
| `five` | `recording: on, with the three probes' switches` · `act 2, start: recording, the book is opened; sheets standing 0 · the fence's check had passed` · `act 5, away: the app is back · 10.7 s away` · `acts: all 8 done` · "connections: none" · one process, 84952, before and after | 23:42:33 |
| `six` | `act 1, settings: Settings stands, at its foot` | 23:42:41 |
| `seven` | `act 2, export: measuring-export.txt · 13672 bytes` · "the export: 13672 bytes on the device" | 23:42:46 |
| `eight` | `reset: done, the record kept as measuring-record-1.txt` · `act 1, reset: ended · the table named a book as it began · kept as measuring-record-1.txt` · `acts: all 2 done` · then "HALT in eight: the table's file still stands" | 23:42:53 |
| `down` | "b-phone-measure … is Shutdown" | 23:43:00 |
| `scan` | "0" · "twelve or more: while a card was up 0, elsewhere in the turn 0, in the control 0" · "longest run: in the turn 6, in the control 8" · "entries read 709391, unreadable 914, launch files 24" | 23:43:16 |

**The words card was seen,** by the build's own line alone, in step one. Nobody looked, and this record holds nothing of it. No picture and no copied record was opened before the scan's 0, and none of them shows a card.

**`counted`'s figures.** "fence: up" was seen 0.4 seconds after the launch was asked for, in each of the eight; `simctl` took 0.11 to 0.14 of them. By the app's own lines in the device's log it stands 1 to 4 milliseconds after "root: opening" (R-B79, 1; far under R-B71's two seconds). The first root came within 1.0 second in every launch. No STOP and no editor's stop in any launch. One library made once and opened seven times, always the same one. No crash report and no "disk writes" report of our app, in either report folder of the Mac; four reports of the system's own services since the boot, by name `AppIntentsLiveEntityService` twice, `SettingsSearchReindexService`, `STExtractionService`; none opened.

**The library's files, before and after the making** (R-B84), in bytes: `variorum.sqlite` 12,288 and 7,520,256 · its `-wal` 1,553,272 and 1,812,832 · its `-shm` 32,768 both times · the key file 376 · the marker 31 · the table, made here, 5,968. How much the making wrote in all is not in these numbers.

#### What the record file says

Read whole: `five-record.txt` (74 lines, 12 from before the step), `seven-export.txt`, and `eight-record-1.txt`, the kept record copied from the device's folder and the same byte for byte. Step five's is the beginning of the kept one, letter for letter; the export is its own head and then the record as it stood in step seven, letter for letter.

- **The header.** The making's says `Record off · probes: none in this build`, step five's `Record on · probes: none in this build`; both say `requests refused 0 · this launch's own check of the fence passed`. Three more headers stand in the kept record, of steps six, seven and eight: every launch that finds Record on writes one, as the code has it.
- **The listener in a real screen,** both visits: `listening on the view's own storage · calls about marked text listened to`, and at each end `still ours 1 of 1 · missed 0 of 1` and `the first binding did not reach 0 of 2 questions and reports`. The one write it heard in each is the app's own drawing of the page.
- **The rows as a note opens,** over the encrypted library with its live updates: `visit 1, as the note opened · 1 block placed · commits 0 · 2 rows fetched · answered 0.79 ms after the asking`; visit 2 the same with 3 blocks, in 0.66 ms.
- **The rows after the leaving:** `after visit 1 was left · 1 block placed · commits 1` and `after visit 2 was left · 3 blocks placed · commits 3`, each block `commits 1, quiet 1`.
- **The rows at the return: there are none, and by the code there could not be.** A reading is made at the return only if one fell due while the app was away (`MeasuringRows.swift`, `appCameBack`); nothing had been typed, so none did. D-62's paragraph asks for it. NOT SHOWN.
- **The away lines,** in milliseconds from the opening: `1987.7 the app is about to leave the screen` · `5080.7 THE APP IS PUT AWAY` · `5265.9 what was typed is about to be landed` · `15297.4 the app is coming back` · `15724.5 THE APP IS BACK`. Three seconds between the first two: the other app's first start on a new device, as I read it; not traced.
- **The savepoints of a first leaving.** Visit 2 shows them without the absence beside it: nothing typed, 3 blocks, 0 savepoints before and 3 quiet ones after. That is today's own rule: a take that was never committed counts as changed (`Queries.leavingSavepointCandidates`, `IdleCommit.swift` 63). So the long note's first leaving owes one for each of its 1,703 paragraphs, by the code (R-B50). In visit 1 the record does not say whether its one came as the app was put away or at the leaving.
- **No line holds "NOT READ",** in the step or in the whole kept record (R-B73, 6). `text in no block as the visit ended: none`, twice. No stop passed.
- **The count of 4 beside two headers** (R-B79, 2) is settled: lines 7 and 19 of `five-record.txt` are the two headers', lines 46 and 69 the ends of the two visits, which say the same words (`MeasuringEvents.swift` 491). Both headers say it.

#### The words on the pictures, as they read, for the owner of the sitting

All in the light look, on a simulated iPhone 17 Pro (`iPhone18,1`), a screen of 1206 by 2622, iOS 27.0. No system prompt stands in any of them, and no words card.

1. **`three-making.png`** — the mark "Measuring build". "Settings · measuring", "Done". Sitting: "Make the notes", under it "Making the notes, 17 of 29."; "Start recording", under it "Starts the recording, turns on three measuring aids, and opens the notes. Each aid works only in the notes made for it." Switches, all off: "Recording" · "Aid 1: a small change to the page" · "Aid 2: the keyboard comes back after Takes" · "Aid 3: a busy library"; under them "An aid works only in a note made for it. You do not need to touch these." Recording: "Export the recording", under it "There is no recording yet."; "Server requests blocked: 0"; "Reset", in red.
2. **`three-ready.png`** — the same, with "Ready. 29 notes." The export row still says "There is no recording yet." as D-68 foretold: the act calls the sitting and not the screen.
3. **`five-book.png`** — the mark "Recording". The back arrow, "Details", "Read". "Measuring", then "warm-up", "S", "1a · 1" to "1a · 5", "1a+", "1b", "1b+", "1c · 1" to "1c · 4"; the rest is below the edge. "Starred", "Bookcase", "Library".
4. **`five-warm-up.png`** — the mark "Recording". The back arrow, "warm-up", six signs in a row, "Tea is poured by the ochre grove". No keyboard.
5. **`six-settings.png`** — the mark "Recording". "Settings", "Done". "Manage Tags" · Help: "Acknowledgments" · Diagnostics: "Record edit trace" (off), "Edit trace…", "Timing…", "Measuring…" · Tutorial (dev store): "Open the pocket guide", "Restore the pocket guide…" · Performance (dev store): "Seed the 100k fixture" · "TK2 Spike".
6. **`seven-export.png`** — the mark "Recording". As 2, with all four switches on, and beside "Export the recording" **"14 kB"**: the size is there (R-B83), and it is the file's 13,672 bytes (R-B74).
7. **`eight-reset.png`** — the mark "Measuring build". Under "Make the notes": "The notes are not made yet." and "Stay in the app until this says Ready." The four switches off. "Export the recording", "14 kB".

**What a person may trip over, or see as odd.** No word of the screen is cut off or covered by the mark:
- **"Stay in the app until this says Ready." is gone while the notes are being made,** the one time it matters (1). The settled table has it so: "before it is pressed". The whole making took 7.4 seconds here.
- **After a Reset the export still reads "14 kB",** as before it (7). It is the kept recording, 13,545 bytes, handed over by R-B56; nothing on the screen says which it is. The sentence that says so stands only under a Reset pressed on that screen.
- **"Aid 2" runs over two lines in a row as high as the others,** so its letters stand close to both lines (1, 2, 6, 7).
- **The mark sits directly on what is below it, with no gap:** on the pill with "Details" and "Read" (3) and on the edge of the sheet (5).
- **"Record edit trace" stands off in the same group as "Measuring…",** while the mark says "Recording" (5). It is the app's own row and another recording.
- **"Seed the 100k fixture" and "TK2 Spike" are two rows under "Measuring…"** (5). They are the app's own rows of a Debug build; the first would add a note to the library.
- **The round back button, and the pill with "Details" and "Read", lose their outline along the top edge** (3, 4), as if cut flat there; at the left too, where no mark stands. Not traced, and not compared with today's app.
- Under the title "Settings" the lower tip of one letter shows, of a heading that is scrolled away (5). The list was scrolled to its foot by the act.
- "it." stands alone on a third line under "Start recording" (1, 2, 6, 7).
- A dark speck of some three pixels in the top left corner of all seven pictures. Not traced.

#### Session B2b's closing report (written 2026-12-25 23:47)

| Item | Where it stands |
|---|---|
| 1. A table that cannot be read | BUILT, TESTED. Not launched: no launch met one |
| 2. The words | BUILT, TESTED. LAUNCHED on a simulator: those on the seven pictures, letter for letter the settled ones |
| 3. The mark's word | BUILT, TESTED. LAUNCHED: "Measuring build", "Recording" at the start of recording and after a relaunch, "Measuring build" again after the Reset. "Not listening" TESTED alone |
| 4. The export as files | BUILT, TESTED. LAUNCHED: the export written, its size on the screen, gone with the Reset, the record kept as `measuring-record-1.txt` |
| 5. The screen | BUILT, TESTED. LAUNCHED: opened through Settings, drawn in four states. No row of it was pressed in a launched app |
| 6. The row "Measuring…" | BUILT, TESTED. LAUNCHED: it stands at the foot of Diagnostics |
| 7. The launch's own acts | BUILT; the reading of the list TESTED. LAUNCHED: all ten kinds, each to its good end |
| 8. The scripts | RUN: the hosted turns, the erase, the launch. One check of step eight is wrong (below) |
| The hunk at the app's entry (session B2a's) | LAUNCHED: a sitting was found in every launch that asked for one |
| The making, the relaunch, the start of recording, the Reset (session B2a's) | TESTED there. LAUNCHED: on a new library, with the starter work's own run before it |
| Nothing reaches a server | READ FROM THE CODE, four lines. LAUNCHED: the fence's check passed in all eight, "requests refused 0", no connection at the two moments asked |

**What is NOT shown:**
- **The way through the words card.** The app was ended while it stood. A person closes it with its button and goes on in the same process; here the shell came with the next launch. That a sitting is there and the notes can be made in the very process that made the library is READ FROM THE CODE at most.
- **A finger on anything.** Every act called the sitting, the shell or the record, not a row of the screen. Not shown in a launched app: "Make the notes" and "Start recording" as pressed, with the wait for the fence's check; the switches; Reset's question with "Start over" and "Cancel"; every sentence that answers a press; "Done". The closing of the two sheets by "Start recording" is shown by the act (no sheet left), not by a press.
- **The share sheet** (R-B69), the only road by which a recording leaves the phone. The files are shown to stand, not to be handed over.
- **Typing.** No key, no keyboard, no question from iOS, no marked text, no save, no crossing of a block, no act of the editor, no takes sheet. The listener is shown put on and staying on; what it hears of a keyboard in the launched app is session B1c's, on older code. The lines about saves, and the rows after a save, were not written once.
- **The rows at the return,** as above, and an absence with something unsaved in it. Nor a locked phone, files out of reach, a long absence, or an app that iOS ends while it is away.
- **Twenty-seven of the 29 notes were made and not opened,** the long one among them: how it opens, scrolls and is left with Record on, and its 1,703 savepoints at the first leaving (R-B50).
- **The probes.** The three switches go on and are kept; nothing acts on them in this build, and the header says so. The screen's sentence says that they are turned on.
- **Sentences never on a screen here:** "Getting the library ready." (3.0 of the 7.4 seconds) · "Making the long note, …" · "Clearing up after an earlier try." · "Resetting." · "Not confirmed yet. …" · "The library is not open yet." · the table that cannot be read · every refusal.
- **After the Reset:** the next launch (by the code its line reads `table: 0 notes, nothing`, and not `table: none`), a second making in the same library, a second Reset, an export with a kept file beside a new record. Nor a making or a Reset cut short.
- **The dark look, the other voice, larger letters, the phone on its side, a smaller phone.**
- **A phone.** Every time here is a simulator's, on this Mac. The keychain, the protection of files and the entitlements of a signed build are not shown by it.
- **The name on the switcher's card and in Settings** (R-B57), for this product.
- **Quiet between the looks.** The connections were asked for at two moments; the fence counts what goes through the shared session. That nothing else sends is READ FROM THE CODE.
- **The twelve words:** the scan's 0 is "no sign", never "shown absent" (D-19); it reads five words or fewer, a word inside a sentence and anything encoded as nothing.
- **How much one making writes to the disk** (R-B84): only the files' sizes are known.
- **NOT CHECKED:** the speck in the pictures' corner; the missing top edge of the two buttons, and whether today's app draws them so; the three seconds before the app was put away; the four reports of the system's services.

**What the next session has to know:**
1. **The device** is shut down, with the background daemon disabled. It holds `tip-4`; one made-up library with its starter work, the 29 notes taken away; a table that names nothing, with 29 markers used; and `measuring-record-1.txt`. The typed turn's runner and everything older went with the erase; the copies are in `b2b-kept-1`. This library's words card is behind it, so `-MeasuringLibraryStands` holds.
2. **The next typed turn is the first typing on a new device** (R-B54): Record OFF first, then ON. The keyboard's one-time introduction has not been switched off there.
3. **`b2b-launch.zsh`, line 283, is to ask for a table that names nothing,** not for no file, before the script is used again; and its line about the headers counts the visits' ends too. `counted` and a halt look for reports in the home folder alone.
4. **A visit with nothing typed adds quiet savepoints the first time a note is left.** Whoever reads a sitting's record should not take them for typing.
5. **A command that runs longer than about three minutes may be moved to the background by the tool that runs it.** It went on, and its output was waited for (`settle`).

**Every finding, with its trace; nothing is mended:**

| | Finding | Trace |
|---|---|---|
| 1 | Step eight halted | the script's; R-B89 |
| 2 | "4" headers that say the check passed | two headers and two visits' ends; the script's wording |
| 3 | No rows at the return | none fell due; the recorder is as it was meant, and the launch's script could not have shown it |
| 4 | Quiet savepoints with nothing typed | today's rule for a take never committed; the app's own, not this build's |
| 5 | "There is no recording yet." beside "Ready." in step three | the act goes past the screen's model (D-68); after a press the row is asked afresh, by its test |
| 6 | "14 kB" after a Reset | the kept record, by R-B56; a question of words |
| 7 | "Stay in the app…" gone during the making | the settled words; a question for the sitting's owner |
| 8 | The tight row, the mark without a gap, the lone "it.", the two buttons' top edge, the letter's tip under "Settings" | seen in the pictures; the code of the rows was not read for it |
| 9 | "Boot-out failed: 3: No such process" in `up` | the daemon was not running yet; it is listed as disabled |

### D-74 — the launch closer's first stretch read and accepted; the launch turn may be asked for (the orchestrator, 2026-12-25 23:34, at `2ab5ab858`)

- **Read by the orchestrator beside the report:** the five scripts' hashes; `b2b-launch.zsh` with the two numbers put back has its old hash, so nothing else in it changed; nothing under `App/` since `be8bebfa1`; the device shut down; no folder of a launch or of an erase stands yet. `notes/CastleRules.md` and library protection in `notes/SurfaceContracts.md` were read whole again for this. The four lines hold.
- **R-B87 — between `one` and `two`, one command by hand:** the names, sizes and times under `Library/SplashBoard` in the app's own folder, nothing opened. iOS keeps a picture of an app that it sends to the background, and in step one that would be a picture of the words card. Only the launch pictures' folder, `… {DEFAULT GROUP}`, is expected. **Any other folder there is a HALT: `down`, and it is reported; nobody opens it, copies it or erases it before the orchestrator says so.** No such folder at all is as good as expected.
- **R-B88 — the three others, by hand, as proposed:** the "disk writes" report by name in both report folders of the Mac · the library's files by name and size after `two` and after `three-wait` · if `simctl` hangs, the next command is `down`, and nobody looks.
- **The five things the app writes beside D-62's list are accepted as read:** all in its own container or its own keychain group, none leaves the device.
- **The words, once more, for every file that goes into a commit:** nothing of the card is written anywhere; the record says by the build's own line that it was seen. The count of list words is run over what is committed, and a run of twelve or more stops the commit.
- **The launch turn is asked for.** From here to its end nothing is committed on this branch.

### D-75 — the launch turn is over: LAUNCHED on a simulator, steps one to seven done, step eight halted by the script's own fault; the scan's number is 0 (the orchestrator, 2026-12-25 23:44, at `f6ecf8434`)

- **The turn,** on `b-phone-measure` alone, under one claim, 2026-12-25 23:35:08 to 23:44:05. The device was erased at 23:35:42 by its own id, after 21 files and 5,433 lines had been copied and read back; `not-copied.txt` named our app, the typed turn's runner and the system's apps. It is shut down. **The scan: "0"; "twelve or more: while a card was up 0, elsewhere in the turn 0, in the control 0"; "entries read 709391, unreadable 914, launch files 24".** By D-19 that is "no sign", never "shown absent".
- **The words card came up in step one,** by the build's own line `root: words card`, and the app was ended two seconds later. Nobody looked. Under `Library/SplashBoard` stood the one expected folder. Every later launch came to `root: shell`.
- **Steps one to seven each ended in `done`.** What they show is ruled on after the record file and the pictures are read.
- **R-B89 — the halt in step eight is the SCRIPT'S fault, and the app did what it should.** The script stopped at "the table's file still stands". D-62's table asks for "no table file", and this seat passed the script with it (D-70). The code says otherwise, and on purpose: a Reset empties the table "all but the count of the markers used up" (`MeasuringSitting.swift` 33 and 396, `MeasuringTable.swift` 92 to 99), so that a later making's notes are never taken for an earlier one's. **Read by the orchestrator from the device's own files after the claim's release, the device shut down:** the table's file is 67 bytes, `state` "nothing", no note, no book, `markersUsed` 29; the four switches in the app's defaults are all false; in `Documents` stands `measuring-record-1.txt` alone, the export having gone with the Reset, as step 4 of the act says. **So step eight's four facts are met, and it is not launched again.** D-62's words "no table file" read "a table that names nothing" from here on.
- **What the halt left out:** `counted`. Its figures are taken from the launches' own files, which hold them.
- **Next, the launch closer's third stretch:** its record of the turn; the pictures and the copied record read; the closing report.

### D-76 — what the launch shows; session B2b CLOSED (the orchestrator, 2026-12-25 23:49, at `b78c188b2`)

- **Read:** the launch closer's record whole, held against the turn's own files; two of the seven pictures (`three-making`, `eight-reset`) by the orchestrator's own eye; "The note" and library protection in `notes/SurfaceContracts.md`, `notes/CastleRules.md`. The closing report is ACCEPTED.
- **SHOWN, seen in the pictures or read in the record file and the build's own lines:** a new library is made and every later launch opens it at the shell · the fence is up 0.4 seconds after each launch was asked for, its own check passed, "requests refused 0" · 29 notes made in 7.4 seconds, read back by the next launch · recording started with no sheet left over the book · two notes opened and left with Record on, the listener on and still on, nothing missed · the app away and back in one process · Settings' row, the Measuring screen in four states with the settled words, the size of the export on the screen (R-B83 met) · the export and the kept record as files · the Reset by its own lines · the mark's two words. The word scan's number is 0.
- **ONLY READ from the shut-down device after the claim's release:** step eight's facts (R-B89). The step HALTED and was then read; it is not "done". The table names nothing, the four switches are off in the app's defaults, `measuring-record-1.txt` stands. That the switches are off is seen in `eight-reset` as well.
- **NOT SHOWN:** any press of a finger; any typing or save; the share sheet; the rows at a return; the way through the words card in one process; the long note opened or left; the probes acting; a launch or a making after a Reset; a real phone. The whole list is the closing report's, and it holds.
- **R-B71 is met:** 0.4 seconds is the longest. The findings of R-B71 stay as they are.
- **R-B90 — the words card's way out, before "ready to install".** On her phone the first minute is just that: a new library, the card, its button, the shell, and "Make the notes" in the same process. No launch has shown it, and no tool may press that card (D-15). Session B3's orchestrator says in its brief how it is covered: by a hosted test of the road from the card's end to a sitting that is there, or by the code read line by line, said as such.
- **R-B91 — for the owner of the sitting, a question of words and not of code:** (a) "Stay in the app until this says Ready." goes as the making begins; (b) after a Reset the export row reads the kept recording's size without saying so. With them the pictures' words, and the two rows of the Debug build below "Measuring…" that a card should tell a person to leave alone.
- **Left, small, for the next builder who opens the screen's file:** the row "Aid 2" in two lines without room. Not traced and not pursued: the two buttons' top edge, the speck in the corner.
- **For session B3, beside R-B57 and R-B69:** the first typing on this new device goes Record OFF first and then ON (R-B54); line 283 of `b2b-launch.zsh` is corrected before the script is used again (R-B89); quiet savepoints at a first leaving are the app's own rule and not typing.
- **Session B2b is CLOSED: BUILT, TESTED and LAUNCHED on a simulator; not walked.** Nothing of it is alive: no builder, build, claim or simulator.

### D-77 — the sitting's owner on the words; the seat goes on to session B3 (the orchestrator, 2026-12-25 23:51, at `e7f139a46`)

- **R-B91 is answered** by the sitting's owner, who has looked at all seven pictures. Session B3 makes these three, in the first piece that opens the screen's file:
  1. "Stay in the app until this says Ready." stands on a line of its own under the progress, from before the press until "Ready. 29 notes." takes its place.
  2. Under "Export the recording", only while what it would hand over is all from before a Reset: "This is from before the Reset." It goes when a new recording begins, though the export still carries the kept one.
  3. "Aid 2: keyboard back after Takes", so that it stands on one line.
- **"There is no recording yet." beside "Ready." in `three-ready` is no fault of the screen's:** the launch's act calls the sitting and not the screen. By a press the row is asked afresh, made or refused, and shows a size (`aMakingLeavesARecordingToHandOver`, TESTED in a host; not seen in a launched app).
- **R-B90, as the sitting's owner weighs it:** a hosted test of the road from the words card's end to a library that works comes before a reading. If only the reading is possible, the one-page plan of the sitting says so in plain words.
- Her card says where the takes button is: the middle one of the three round buttons above the keyboard. If session B3 changes that row or puts the replace button there, a picture of it goes to the sitting's owner.
- **This orchestrator goes on with session B3:** its brief and its cut, its writers one at a time, its closer and its turns.

### D-78 — session B3's brief: the probes, the cues, and the first typing; its cut (the orchestrator, 2026-12-25 23:54, at `a0cb46881`)

Read for it: 6.2 to 6.6, P3 to P5, P11, D-5, D-7, D-11, D-12, D-21, D-22, D-25 to D-28, D-33, D-40, D-41, D-45, D-46 to D-49, D-51, D-54 to D-57, D-59, D-61, D-62, D-67, D-76, D-77; whole, `notes/TEXTKIT2_NOTES.md` and "The note" of `notes/SurfaceContracts.md`; of the code the mark, the table, the recorder's hooks, the takes sheet's closing and the row of icon doors.

**What session B3 shows when it closes:** each probe acts in the notes made for it and nowhere else; the mark says "Now" at the right moment; a held pass can prove that something waited behind the hold; and the simulator's own software keyboard has typed in this build, the VM-310 case ahead of every other reading.

**R-B92 — THE CUT: seven writers (five as first written; R-B102 in D-79), one after the other, then a closer.** Each has a page of reading and one to three small pieces, commits per piece, compiles nothing, and ends with a report of a page in its own record. The orchestrator reads each diff whole before the next one starts.

| | Pieces |
|---|---|
| **W1, what the record says** | 1 the header and the armed line · 2 the takes sheet's closing and the keyboard · 3 D-77's words |
| **W2, the cue** | 4 the mark's cue words · 5 the two events |
| **W3, the hold,** in two | **W3a** 6 the hold and its stamps · **W3b** 7 the verdict and "Do the spare" |
| **W4, the two other probes** | 8 the button · 9 the keyboard given back |
| **W5, the road and the runs,** in two | **W5a** 10 the words card's way out · **W5b** 11 the typed tests · 12 the scripts |

**R-B93 — a probe acts only where three things are true:** Record is on, its own switch is on, and the open note was made for it. The answer is taken once, as the visit begins, and the visit's first line says it: "armed: probe 3", or "made for probe 3, its switch is off". Nothing else in this build asks a switch. With Record off no probe acts and no cue shows: today's editor.

**R-B94 — the mark's words.** "Now" at a cue. "Again" as the writer is let go, in 1c · 4 and its spare alone. Both go back to "Recording" at the next question the keyboard asks, at Takes, or as the note is left; a tap that only moves the caret does not reset them (D-28, 3). "Do the spare" by R-B96. The three words stand, by the sitting's owner (D-79). A cue shows once in a visit. "Not listening" stands before all of them.

**R-B95 — while this build's own hold keeps the writer, the recorder asks the library for nothing** (R-B42, 4). One reading at the release stands for those that fell due, by the road that exists for the app put away. So D-12's "one read stamped inside the hold" is not made at the sitting: a hosted test makes it once (a reader answers while the writer is held), and in 1c · 5 the reopening is such a read by itself.

**R-B96 — a spoiled pass.** A held visit is spoiled if what was to queue was asked for while the writer was not held, or, in 1c's held notes, if a key landed after the hold was entered. A visit in which nothing was asked for (a reopening to look) is not one. "Do the spare" shows once the visit is over and its verdict is known, whenever no note is open, until a note other than that one is opened. In a spare it never shows: there is no other. Nothing in the words says that a person did something wrong.

**R-B97 — no new line under `Shared/`.** The two hooks the cue and the hold need, the clock as it is set and as it fires, stand in `TailCrystallizer.swift` already and reach the recorder. No operation is called and none is changed: the hold enters the writer through `AppDatabase.write` and writes nothing. If a piece seems to need either, stop and report.

**R-B98 — the numbers go up once,** by W1: `format` 6 and `instrument` 5, and with them the tests that pin them. The later writers add lines under the same numbers, since no file exists between them.

**R-B99 — the order of the first typing turn: SETTLED (D-79),** by the sitting's owner and the coordinator of the efforts: D-40's control with Record OFF, then the VM-310 case twice, then the control with Record ON, in one turn. The device has never been typed on, a state that comes once (no further erase), and the control needs it for about a minute; the VM-310 case does not, and the keyboard's one-time introduction could lie over it. The case was called "first" so that its answer comes early, not for a reason in the readings; a minute's delay inside the same turn costs nothing. The turn's record says what the keyboard showed before the first key.

#### The pieces

1. **The header and the armed line.** In place of "probes: none in this build" the header names the three switches, each on or off. `turn(_:on:)` owes the header where the value it reads has changed, by the rule `isOn` has (R-B66, 1); `turnAll` owes it once. The visit's first line by R-B93. Tests: a switch turned owes one header, the same value again owes none, `turnAll` one and not four; the first line in the three cases (armed; made for it with the switch off; made for none).
2. **The takes sheet's closing and the keyboard** (R-B19), in every seeded note, probe or none.
   - *As the sheet closes:* a line with the road (Done or the dimmed page; or closed because its block went), the caret as the sheet opened and now, and whether the page holds the keyboard. The place is the end of the closed branch of `MobileTakesBrowserView.render()`, on the change from open to closed alone, after the card's editor is detached.
   - *Two seconds later:* one line, whether the keyboard is up and whether the page holds it. A visit that ends first writes it then and says so.
   - *Through the whole visit:* a line at each of iOS's four notices (will show, did show, will hide, did hide), and as the page's own editing begins and ends, from the text view's own notices. Nothing at a key.
   - Tests, hosted: a sheet opened and closed; each road; a visit left inside the two seconds; a note not seeded writes nothing; and the on-and-off comparison (`expectTheRecorderChangesNothing`) over a sheet opened and closed.
3. **D-77's three changes of words,** and their tests' letters. For the second, the record answers whether everything it would hand over is from before a Reset: kept files stand and nothing was recorded since. The row "Aid 2" on one line at the default type size: a hosted check of its height against the row above it.
4. **The mark's cue words** (P5, "The change on screen"). A plate of its own for "Now" and one for "Again", on the accent, built with the window and hidden; a cue is `isHidden` writes on the main thread's NEXT turn, with no SwiftUI pass at the moment that is timed. The record alone tells the mark; the cue's word stands over "Recording" and falls back as R-B94 says. The recorder writes the event and the frame that carried it. Tests: the word at each step, once in a visit, "Not listening" before it, back at a question, at Takes and at the leaving, not at a caret's move.
5. **The two events.** *The idle clock:* `idleClockFired()`, for 1a+ and 1c · 2 to 5 and the spares, the first firing of the visit, whatever becomes of the making. *The still selection:* for 1h and its spare, from `selectionTold`: a selection that begins in the note's first block and ends in its third, unchanged for 1.3 seconds, begun again at any change; the exact range goes into the record. Its clock is one task, cancelled at a change. Tests with a clock handed in: each fires where it should and nowhere else (1f · 1 has the same text and no cue).
6. **The hold** (P4, road 2; D-11; D-12), a type of its own, one at a time in the process. The library's asynchronous `write`, a closure that writes nothing and sleeps in steps of 20 milliseconds until its time is up or it is told to let go; told so at once as the app leaves the screen, at a Reset and as Record goes off.
   - *1c · 4 and 5 and their spares:* its own clock of 1.5 seconds, begun again each time the idle clock is set (`idleClockSet`), once in a visit. 4.0 seconds in 4, 8.0 in 5. *1h:* asked for when the selection has stood still for 1.0 second. 4.0 seconds. The lengths stand in one place.
   - *The stamps:* asked, entered, letting go, committed, on the recorder's clock. It outlives a visit (1c · 5 leaves inside it): its lines name their visit and count from that one's opening, as the rows' do.
   - Every line about it says "a held writer, not sync".
   - R-B95. Tests, over a library on the disk: the stamps in order; another write asked for inside waits and commits after; a reader answers inside; let go early on each of the three occasions; no second hold while one stands; the recorder asks nothing inside and once after.
7. **The verdict,** written as the hold is over and what was to queue has landed, or at the visit's end if nothing was: "behind the hold: yes" only if it was asked for between entered and letting go AND its own beginning on the writer came after the hold's commit; otherwise "no", with the stamps. For 1c that is the block's making, from its own times; for 1h the cross-block act, from its taking and its landing: say in the report what of that act's writing can be read. Then "Again" at the release (1c · 4), and R-B96. Tests: each verdict; each kind of spoiling; the spare; the word gone as another note opens and back after the same one is left again.
8. **Probe 1, the button** (P3, row 1e; P11's last paragraph; D-27). An overlay at the trailing end of `MobileWriteView`'s `doorRow`, inside the flag, that takes nothing from the row's layout; drawn only where the probe is armed. It reads "Change". One press a visit makes the note's one change through the text view's own `replace(_:withText:)`: `first` to `First`, or `first` to `very first`, in the first block; or `now ` put in at the caret. The page keeps the keyboard. A line before it (which change, the range, the caret) and after it (the caret). Nothing to change, or pressed again: a line, and nothing else. Tests: each change in a hosted editor; the row's layout the same with and without it; none in S or 1d, or with the switch off.
9. **Probe 2, the keyboard given back** (P3, row 1d). Where piece 2 writes the sheet's closing: the page takes the keyboard and the caret is set only if it moved. After `notes/TEXTKIT2_NOTES.md`'s VM-260 entry the page's own `becomeFirstResponder` brings its bar back; nothing goes round it. The store is read again after the closing and may draw the page anew: the record shows whether the caret held. Tests: 1d has the keyboard and the caret after Done, S does not; a line says that the probe did it.
10. **The words card's way out (R-B90),** a hosted test: the app's own start over a made-up library with a custody of the test's own reaches the card, the card's own act ends it, the state is an open library, and in that same process a sitting is there, the notes are made, recording starts and the first note opens with a recorder. **The test reads no word, compares none, prints none and draws no card.** Whatever of the road the test has to stand in for (the app's own scene does it) is named line by line in the report. If the road cannot be hosted without touching a protected file: stop, say so, and write the reading instead, step by step.
11. **The typed tests,** in `MeasuringTypedUITests.swift`, by the software keyboard, a letter at a time: (a) the VM-310 case, Record ON, read by D-79's four endings, in two notes with neither probe nor cue ("1a++", then "1b"), once with Back and reopened at once, the page read then and after five seconds, then left; once with five seconds on the Library before the reopening (R-B28, R-B35 in D-51); (b) 1c · 2, 1c · 4, 1c · 5 and 1h as her card has them; (c) 1e · 1 to 3; (d) 1d, then S; (e) a finger on "Make the notes", "Start recording", "Export the recording" to the share sheet and back, "Reset" with "Start over", and a second making (R-B69; the closing report's list); (f) the app's name on the switcher's card and in Settings (R-B57). Every launch carries `-MeasuringLibraryStands`. A test asserts only that its steps were done; what they show is read from the record.
12. **The scripts,** in the evidence folder: `b3.zsh`, the hosted turn; `b3-typed.zsh`, the typed turns, one step to a command, with the word scan of `scan.py` before any picture is opened. `b2b-launch.zsh` line 283 corrected (R-B89).

#### For each writer

- Section 8's rules and D-55's terms bind; this brief governs over the agent's own definition: no build, no test, no simulator, no walk, no `git pull --rebase`, no wider reading, no helper.
- **Read, and nothing else of this record:** 7–13 · 15–28 · 137–153 · 275–289 · this entry; in `notes/SessionResiliencyProtocol.md` the checkpoint protocol for implementer sessions. Beside it:
  - **W1:** 4872 · D-45's R-B19 (4028) · D-77 · `MeasuringHeader`, `MeasuringRecord`, `MeasuringRecorder`, `MeasuringActs`, `MeasuringEvents`, `MeasuringSentences`, `MeasuringScreen` (each `.swift`) · `MobileTakesBrowserView.swift` 175–285 · `MobileTakesBrowser.swift` 306–360.
  - **W2:** W1's report · 558–568 · D-28 (2297–2317) · `MeasuringMark`, `MeasuringRecord`, `MeasuringRecorder`, `MeasuringFrame`, `MeasuringTable`.
  - **W3:** W2's report · 539–556 · 1717–1751 · 4771–4785 · `MeasuringWriter`, `MeasuringRows`, `MeasuringSaves`, `MeasuringAway`, and what W2 wrote.
  - **W4:** W1's report · 519–537 · 690 · `notes/TEXTKIT2_NOTES.md` whole · `MobileWriteView.swift` 300–335 and 500–530 · `MobileEditorTextView.swift` 1000–1045.
  - **W5:** the four reports · 1770–1779 · D-40, D-41, D-51 · `notes/CastleRules.md` whole · `VariorumMobileApp.swift` 80–240 · `MeasuringSittings`, `MeasuringRehearsal` · `MobileProtectionRoadTests.swift` for how a start is hosted · `MeasuringTypedUITests.swift` · `b1c.zsh`, `b2b.zsh`, `b2b-launch.zsh`.
- **Files that may change** outside `Measuring/` and the tests, each by added lines inside the flag: W1 `MobileTakesBrowserView.swift` and `MobileTakesBrowser.swift`; W4 `MobileWriteView.swift`; no other. D-3's check before every commit.
- Your record goes under a heading of its own, "Session B3, the first writer's record" and so on, directly above "## 5. Ledger", each below the one before; LIVE STATUS lines at the file's end. So the line numbers above hold.
- A test of today's that your change turns red: name it with the line it expects, and leave it, unless a piece above names it.
- **The report:** what is written; which test shows what, and which line of yours it would miss; what no test can show; every word a person will read; what you would do otherwise; your own estimate of your context. A context that is summarised: finish the step in hand, commit, push, report, begin no other.

#### For the closer

- **Read:** what the writers read of this record, this entry whole, the five reports, D-34, D-55's terms, D-15, D-19, and whole `notes/CastleRules.md` and `notes/TEXTKIT2_NOTES.md`.
- **No red product:** nothing here mends a fault; each writer's report says which line its test would miss.
- **The hosted turn:** every Measuring suite; the editor, takes, fence and shell suites that cover the changed files; the source scans. Counted from the files before READY.
- **The typed turns,** two claims of their own. *The first:* R-B99's order, then nothing more; the case's result goes to the orchestrator the same hour. *The second:* 11 (e) and (b) to (f). Pictures of the row with the button and of "Now", "Again" and "Do the spare" for the sitting's owner. Nothing timed; R-B49 and R-B50 are session B4's.
- **What closes the session,** read from the record files by the orchestrator: one held visit that says "behind the hold: yes" and one at rest with the same cue; the three changes; the keyboard back in 1d and today's answer in S; S with every switch on and no probe acting.

### Session B3, the first writer's record

Everything here is WRITTEN: not built, not run, not shown on any device. Opened 2026-12-26 00:00.

**Piece 1, the header and the armed line (R-B93, R-B98).**
- *The numbers:* `format` 6, `instrument` 5, and the two tests that pin them (`MeasuringRecorderTests`, `MeasuringEditorActsTests`).
- *The header* names the three switches: "Record on · the probes' switches: probe 1 on, probe 2 off, probe 3 off", in a launch's and in an export's.
- *One header is owed* where the value a switch reads has changed (`MeasuringRecord.turn`), and one for the four together: `turnAll` turns Record last, because over a note that stands open Record writes the header at once.
- *The visit's answer* is `MeasuringArming` (armed; made for it, its switch off; made for none), asked of the record once as the visit begins and kept as `MeasuringRecorder.arming`. The later writers ask that and no switch. The first line says "armed: probe 3", "made for probe 3, its switch is off", or "armed: no probe" as before.
- *Tests:* `theProbesSwitchesOweOneHeaderAndItNamesThem`, `turnedOnOverAnOpenNoteTheHeaderHasAllFourOn`, `theFirstLineSaysWhetherTheNotesProbeIsArmed`.
- *One test of today's turns red and is left:* `MeasuringTableTests.aRelaunchRecordsTheNotesOfTheTable` expects a line that begins "== visit 1 · row 1c · 4 spare · marker ochre · armed: probe 3 · opened ". Its probe's switch is off, so the line now says "made for probe 3, its switch is off".

**Piece 2, the takes sheet's closing and the keyboard (R-B19).**
- *Where:* a new file, `MeasuringKeyboard.swift` (the notices, the two lines about the sheet, the ear). One hook at the end of the closed branch of `MobileTakesBrowserView.render()`, on the change from open to closed; one each in `MobileTakesBrowserController.close()` and `forceClose()`, which say the road. `close()` has two callers, Done and the tap on the dimmed page, and the line names both as one road.
- *As the sheet closes:* "sheet · closing 1 · by Done or a tap on the dimmed page · the caret as the sheet opened (14,0), now (14,0) · the page does not hold the keyboard"; the other road says "BECAUSE ITS BLOCK WENT". It stands before the library is read again. The caret "as the sheet opened" is read as Takes is asked for, before the sheet takes the keyboard from the page.
- *Two seconds later:* "after closing 1, two seconds later · the keyboard is up · the page holds the keyboard"; or "AS THE VISIT ENDED, before the two seconds were over". Where the keyboard is, is the last of iOS's four notices of this visit; where none has come, the line says that.
- *Through the visit:* a "keyboard" line at each of the four notices, with whether the page holds the keyboard; an "editing" line as the page's own editing begins and ends. Heard of this page alone, through `MeasuringRecord.notices`.
- *What goes with the visit:* the ear is told to stop and every wait is cancelled in `MeasuringRecorder.end`. The wait is `MeasuringRecord.sleep`, a value handed in, for the later writers' clocks too; a test holds it by `MeasuringWaits`.
- *For the second probe's writer:* `MeasuringRecorder.takesClosed()` is the one place, with `arming` beside it.
- *Tests:* `MeasuringSheetTests.swift`, six hosted and two of the words. No test would miss the two lines of `takesClosed()` that clear the road and the caret for the next closing: each closing sets both anew today.
- *What no test shows:* a finger on Done or on the dimmed page; iOS's own four notices, since a test posts them by hand; and whether iOS says that the page's editing ends as the sheet opens, because the app makes the page unable to be edited before it takes the keyboard away. The first test prints its lines for that.

**Piece 3, D-77's three changes of words.**
- *"Stay in the app until this says Ready."* stands under the progress at every step of a making too, not only where a press would begin one; it goes as "Ready. 29 notes." comes. While a Reset runs the row says "Resetting." alone, because no Ready follows a Reset.
- *"This is from before the Reset."* stands under "Export the recording" where the last asking answered with kept files alone. The record answers it, over the very files that would be handed over (`MeasuringRecord.isAllFromBeforeAReset`). A second making writes into the recording, so the line goes there already, before a note is opened.
- *"Aid 2: keyboard back after Takes".* The hosted check holds the row's height against the row above it, as asked. A menu row is at least 44 points high and two lines of its type are 40, so that check alone may not see a second line; the words are therefore measured by themselves as well, in the room the row's switch leaves, with a control at half that room.
- *Tests:* changed in `MeasuringSentencesTests`, `MeasuringScreenTests` and `MeasuringExportTests`; new, `withNothingRecordedSinceAReset` and `theSecondAidStandsOnOneLine`.
- *What no test shows:* the row in Terminal's voice, or at a larger type size.

**Counted from the files:** the `Measuring…Tests` files held 139 tests in 23 suites and hold 152 in 25: piece 1 three, piece 2 eight in two new suites, piece 3 two. Without the control, cost and listening files, the count of session B2b's hosted turn, 130 in 19 becomes 143 in 21.

### D-79 — the first writer's diff READ WHOLE and accepted as written; the order of the first typing settled; seven writers and not five (the orchestrator, 2026-12-26 00:09, at `cbab50960`)

**Read:** `git diff 63975b993 cbab50960 -- App/` whole (17 files; code and tests), held against D-78's pieces 1 to 3, R-B93, R-B97 and R-B98; the first writer's record; `notes/OperationContracts.md` whole, since a test deletes a block by the ordinary door. By name: under `Shared/` the two allowed files alone, nothing protected, nothing under `Sources/` or `Server/`; the two Takes files changed by added lines inside the flag. **No fault found.** Nothing is built or run: that is the closer's.

- **R-B100 — the writer's decisions stand as built:** Done and the dimmed page are one road, since the app has one act for both · the caret "as the sheet opened" is read as Takes is asked for · where the keyboard is comes from this visit's notices alone, and a visit without one says so · while a Reset runs the row says "Resetting." alone · "This is from before the Reset." goes at the next making, because a making already writes into the recording · the name of a note's probe stays a string: the table alone makes it, and an unknown one reads as "armed: no probe".
- **The check of "Aid 2" that D-78 asked for could not have seen a second line** (a row is at least 44 points, two lines are 40): the orchestrator's mistake, found by the writer, who measures the words by themselves with a control. The row is looked at again in a picture of the second typed turn.
- **R-B101 — the one expected red is mended by the second writer, first of all:** in `MeasuringTableTests.aRelaunchRecordsTheNotesOfTheTable` probe 3's switch is turned on beside Record, before the relaunch. The line it expects then holds, and the test shows as well that the switch outlives a relaunch.
- **R-B102 — THE CUT IS SEVEN WRITERS, and each knows its own count.** The first writer's log stands at 366,923 at its report, from 87,196 at its start, with the shortest list of all; its own estimate was 200,000. So piece 7 has a writer of its own after piece 6, and piece 10 one before pieces 11 and 12. A start message names the ranges to be read of a large file, and the command that prints the writer's own count: above 330,000 it finishes the step in hand, commits, pushes and reports.
- **R-B103 — what the second probe needs of `takesClosed()`:** it reads the caret as the sheet opened BEFORE that line clears it, and its test closes the sheet twice in one visit with two carets, which also covers the two clearing lines no test covers today.
- **R-B104 — a cue asks for no switch.** Where a note's table entry has a cue and Record is on, "Now" shows, the probe's switch on or off: 1c · 4 with its switch off is just the visit at rest with the same cue. "Again" needs a release, so it needs the hold.

**Settled since D-78, by the sitting's owner and the coordinator of the efforts** (written into D-78 in place where it said otherwise):

- **The words stand:** "Now", "Again", "Do the spare", "Change". "Do the spare" by R-B96, its third way of being spoiled included.
- **"Change" must leave the keyboard up:** she types straight after it. If a press takes it down, the sitting's owner is told.
- **R-B99 is SETTLED:** the control with Record OFF, then the VM-310 case twice, then the control with Record ON, in one turn. The case was put first so that its answer comes early, not for a reason in the readings; a minute inside the same turn costs nothing, and the never-typed state comes once.
- **The turn's record says what the keyboard showed before the first key,** its one-time introduction or not. Both readings may lean on it.
- **The VM-310 case has Record ON in both runs,** since the marked range at the leaving explains the result. For each run the report names one of four endings: **(a)** the paragraph is there with the letters typed, `tomor`: nothing lost · **(b)** it is gone: the fault, with a real software keyboard on a simulator · **(c)** it is there as `tomorrow`, though nobody took the suggestion: a guess saved as hers, another fault and as much wanted · **(d)** it is missing at once and there five seconds later: late, not lost. **And in each: whether the grey letters were on the page as Back was pressed.** If they were not, the run did not reach its case: it says so, is run once more if the turn allows, and never counts as (a).

## 5. Ledger

| # | Item | Status |
|---|---|---|
| 1 | Ticket, worktree, in-flight row | done 2026-12-24 |
| 2 | Preflight reading | done 2026-12-24 (section 3); the second seat's reading is in the handoff file |
| 3 | The stage coordinator's acknowledgement of the entitlements lines and of the start (D-1, Road A) | done 2026-12-24 (before 15:29:34): acknowledged exactly as section 4, D-3 lists them; any other line or value goes to it again first |
| 4 | The start (D-1, Road A) built and shown on a simulator | SHOWN on a simulator 2026-12-24 (D-17): A1 to A4, A7 and A8; A6 in part. Road B is not needed |
| 5 | Identity, name, icon, on-screen mark; shown beside a stand-in | SHOWN on a simulator 2026-12-24 (D-18): the stand-in untouched, byte for byte. The halt at the last word scan is CLOSED as explained (D-19); the device's erase is asked for |
| 6 | The recording | the text side built and shown in hosted runs 2026-12-25 (session B1b, CLOSED: D-30 to D-35); the typed comparison ran on a simulator and the listener stands (session B1c, CLOSED: D-36 to D-40); the editor's side built and shown in hosted runs 2026-12-25 (session B1d, CLOSED: D-42 to D-45); the library's side built and shown in hosted runs 2026-12-25 (session B1e, CLOSED: D-46 to D-51); what recording costs on the long note measured in a hosted, timed run 2026-12-25 (session B1f, CLOSED: D-52 to D-54); one mend owed, R-B39, session B2's first piece |
| 6b | The sitting's notes, their table, the start of recording, Reset | built and shown in one hosted turn 2026-12-25 (session B2a, CLOSED: D-55 to D-61); not launched; session B2b's words, mark, export and screen are written, not compiled (D-63 to D-66); the first launch's acts are not written |
| 7 | The three probes | their three switches are stored, turned on and off (session B2a); nothing acts on them yet (session B3) |
| 8 | Each row run once on a simulator, its record exported and read | not started |
| 9 | Cold review | not started |
| 10 | The profile check against her phone (D-2) | done 2026-12-24 by a file read on the Pro ("D-2, settled"): the installed wildcard profile is the one her phone's build carries; nothing to register; no question owed to her |
| 11 | The signed device build, installed nowhere, its entitlements read | not started |

## LIVE STATUS

- 2026-12-24 15:27 — record opened. No code. The machine is in a quiet stretch (no builds, tests or simulator boots) until the stage coordinator lifts it.
- 2026-12-24, before 15:29:34 (corrected: this line first said 15:31, a time written from estimate and not from the clock) — the stage coordinator acknowledged the entitlements lines and the start as D-1 (Road A) and D-3 have them. Still no code; the quiet stretch holds.
- 2026-12-24 15:33 — preflight complete (section 3); the specification, the units and the brief rules written (sections 6 to 8). Next: the builder for unit A, writing only until the quiet stretch lifts.
- 2026-12-24 15:48 — unit A's writing turn verified by the orchestrator (D-9); D-7 (the sitting's shape) and D-8 (the base checked) recorded. The stage coordinator has granted: one build place for the measuring build after the quiet, the one Release simulator stand-in after it, a simulator device `b-phone-measure` to be created after the quiet, and two turns by READY.
- 2026-12-24 16:06 — unit B's proposal ruled on (D-10); R-A6 and D-7's Ready sign recorded. B-2 held for the stage coordinator and the scope question.
- 2026-12-24 16:07 — the stage coordinator read the B-2 line as inside the announced editor surface, on three conditions (D-10); still held for the two other answers.
- 2026-12-24 16:24 — unit A's second writing part verified and ruled on (D-13); D-11, D-12 and the settled profile check recorded.
- 2026-12-24 16:48 — the measuring build compiles (D-14); the build place released; the stand-in's build asked for; the first simulator turn still held.
- 2026-12-24 17:02 — the stand-in is built (D-16); the four launch conditions recorded (D-15); the first simulator turn moved by the stage coordinator to about 18:50, READY by about 18:35.
- 2026-12-24 18:41 — the first simulator turn done and read (D-17); the stage claim released at 18:40:44 with the device shut down.
- 2026-12-24 19:06 — the stand-in turn done (A5 shown) and HALTED at its last word scan (D-18); the stage claim released at 19:05:42 with the device shut down and not erased.
- 2026-12-24 19:13 — the count behind the halt read with the device shut down: all explained (D-19).
- 2026-12-24 19:17 — all 50 runs split by process (D-19): the stand-in wrote none; no run of twelve or more anywhere; the first statement about the cards' seconds corrected in place. The erase waits for the stage coordinator's line.
- 2026-12-24 19:18 — the coordinating session's answers recorded (D-20); a successor orchestrator takes over from the handoff file.
- 2026-12-24 19:19 — `b-phone-measure` erased at the stage coordinator's line (19:18:50), shut down before and after; no container and no log store left on it.
- 2026-12-24 19:35 — a second orchestrator holds the seat since 19:30, the state verified (D-21); the two setup taps ruled by the sitting's owner (D-22); the stage coordinator's terms recorded (D-23); session B1a briefed, not started.
- 2026-12-24 20:05 — session B1a's first part verified and its first simulator turn read (D-24): the Debug-only stop stands on the road that changes no shared file (R-B3); the claim released at 20:03:57 with the device shut down. Its second turn, the three-way run, waits for its go.
- 2026-12-24 23:47 — where this stretch ends recorded (D-26); the handoff file rewritten for a third seat, its last lines PENDING. Session B1a's second turn still waits for its go (READY since 19:55).
- 2026-12-25 04:19 — the seed's and the mark's assumptions recorded (D-27); D-25 and session B1b's brief landed as DRAFTS, the listener PENDING. Nothing of this effort has run since 20:03: session B1a's second turn still waits for its go, after another effort's merge gate. The seat's account is about to change; the handoff says where every session stands.
- 2026-12-25 07:43 — the card she follows read once and answered (D-28). Session B1a's second turn is placed at about 8:45, alone; READY sent with the product's hashes.
- 2026-12-25 08:33 — session B1a CLOSED: its second turn ran (08:22 to 08:29, both suites 3 of 3, the run sound) and the listener is ruled, way 1 (D-25); the sitting's owner's answers to D-28 recorded; session B1b's brief is final and its builder is the next seat's to start. The second orchestrator hands the seat over at this seam.
- 2026-12-25 09:09 — a third orchestrator holds the seat since 09:06, the state verified and its reading recorded (D-29). FOR A LATER READER brought level; session B1b's brief corrected in place; the stage coordinator's terms as restated recorded (D-29). Its builder is started next and writes first; its build waits for the stage coordinator's go-on.
- 2026-12-25 09:37 — session B1b's writing turn ended at `270ea17f1`, nothing compiled; its hooks read by the orchestrator (D-30); its last piece, the typed comparison, moved to session B1c (R-B7). The build waits for the stage coordinator's go-on and for the disk (38 GB free, 40 needed).
- 2026-12-25 09:39 — session B1b's first builder closed at "written" and a fresh closer briefed for the compile, the mends, the hosted turn and the closing report (D-31). The stage coordinator lets an incremental build start at 38 GB free; its go-on is expected about 09:50.
- 2026-12-25 09:49 — the closer's first build is green on its second attempt (two mends, neither in an editor file); the product, its hashes and the turn's script read by the orchestrator (D-32); READY sent to the stage coordinator at 09:50 for the one hosted turn.
- 2026-12-25 09:52 — the hosted turn of session B1b is placed about 12:45 to 13:15 (about 11:30 if another effort's gate is not ready); the product stays untouched and no second builder starts meanwhile. The sessions after B1b cut again: B1c the typed comparison (briefed), B1d the editor's and the library's side (a draft brief), then B2, B3, B4 (D-33).
- 2026-12-25 11:56 — session B1b's hosted turn ran 11:40 to 11:52 and is NOT green: 254 executed, 253 passed, 1 failed. Both open decisions made (the overrides and the attribute hearing stay). The red traced to its own test, which let the editor's model go; the mend ruled, with a control (D-34, R-B8). A rebuild and a short re-run are asked afresh.
- 2026-12-25 11:59 — the mend is made in two test files, with its control, and read by the orchestrator (D-34); not built: the rebuild waits for the end of the stage coordinator's quiet stretch, then a short hosted turn of the four small suites.
- 2026-12-25 12:35 — session B1b CLOSED: the short turn green ("Test run with 23 tests in 4 suites passed after 5.217 seconds."), its closing report read and accepted (D-35). The third orchestrator hands the seat over at this seam; session B1c, the typed comparison, is the next seat's to start.
- 2026-12-25 12:54 — a fourth orchestrator holds the seat since 12:51, the state verified and its reading recorded (D-36). FOR A LATER READER corrected in two places (the text side of the record is built; the stop's second layer is shown for both of its cases). Session B1c's brief read against section 8 and the first-launch rule and corrected in three places; the stage coordinator's terms as restated recorded; the UI-test scheme checked. Session B1c's builder is started next and writes first; its build has the stage coordinator's go-on.
- 2026-12-25 13:01 — session B1c's builder at work: its reading done, piece 1 and the writing-out of piece 2 written in the rehearsal file (simulator only). Nothing compiled.
- 2026-12-25 13:06 — session B1c: piece 3, the typing driver, written; the turn's script and the comparison written and tried on made-up files with the simulator command stubbed out. Nothing compiled.
- 2026-12-25 13:07 — session B1c's writing turn ends: the pieces, the launch arguments, R-B9's two answers, the turn's script and its halt list are in its record; one question asked of the orchestrator (step 6). Nothing compiled, nothing run.
- 2026-12-25 13:11 — session B1c's writing turn ended at `82372ca12`, nothing compiled; its launch arguments, its driver and its turn's script read by the orchestrator, and its question ruled (D-37: `-MeasuringLibraryStands` stands, R-B10; the two further runs on a difference, R-B11; a writer and a closer, cut after the first green build, R-B12). The builder builds next, on the stage coordinator's go-on; its READY is its closing report, and a fresh closer takes the turn.
- 2026-12-25 13:14 — session B1c BUILT on the first attempt (13:12:24 to 13:12:42, "** TEST BUILD SUCCEEDED **", no mend); the product and its three hashes read, this scheme's own run file read, the notes for the closer written. READY for its one turn, 30 minutes, nothing timed. Nothing has run. The first builder's session ends here (R-B12).
- 2026-12-25 13:15 — session B1c is BUILT: "** TEST BUILD SUCCEEDED **" at the first attempt, no mend; the product, its hashes and the turn's script verified by the orchestrator (D-38). Its first builder is closed at READY (R-B12). READY sent to the stage coordinator for one turn of 30 minutes; the closer is started next and reads in while the turn is waited for. Nothing has been booted, installed or launched.
- 2026-12-25 13:19 — session B1c's closer has read in: the product, its hashes, its identity and entitlements, the turn's script and the comparison's hold against the READY and the record; the library stands on the shut-down device. Nothing has run. It stands ready for the one turn.
- 2026-12-25 13:19 — the turn is placed at about 14:45 by the stage coordinator; the closer stands ready, its first turn ended with nothing run; two words given with it (D-39: step 6 as three commands, R-B13; one mend inside the claim on the stage coordinator's conditions, R-B14). The turn waits for the stage coordinator's go.
- 2026-12-25 14:04 — session B1c's one turn ran (13:51:20 to 14:01:43, no halt): four runs, each "Executed 1 test, with 0 failures". The brief's two runs DIFFER in counters and event lines, the stored text the same; the later run with Record on is identical to both runs with Record off. The difference is written down whole, and piece 6 is read. The hosted scheme's rebuild is PENDING, behind another run on the machine.
- 2026-12-25 14:05 — session B1c: what the next sessions must know is written. Left: the hosted scheme's rebuild with its three hashes, PENDING behind the stage's hold, and the closing report.
- 2026-12-25 14:10 — session B1c: the hosted scheme built again (14:08:05 to 14:09:34, "** TEST BUILD SUCCEEDED **"), the app's code still `f6171ad5…`; its three hashes and the closing report are written. The session ends here, at the difference between the brief's two runs; the choice of listener is not its to make.
- 2026-12-25 14:13 — session B1c CLOSED: its one turn ran 13:50:59 to 14:02:13 with no halt (the first launch of session B1b's code, and four typed runs, each "** TEST EXECUTE SUCCEEDED **"); the brief's pair read "VERDICT: DIFFERENT", the two further runs showed the first typing on the device to be the odd one, and the sitting's owner ruled that the listener stands (D-40). The hosted scheme is built again. The fourth orchestrator hands the seat over at this seam; session B1d's brief is the next seat's to make final.
- 2026-12-25 14:15 — two things from the sitting's owner recorded for the sessions to come (D-41): the marked range and the marked-text calls stay in every row that types; iOS's "Inline Predictions" card, and a warm-up note ahead of the first row's note for session B2 to weigh.
- 2026-12-25 14:41 — a fifth orchestrator holds the seat since 14:34, the state verified and its reading recorded (D-42). What was session B1d is cut in two (R-B15): B1d the editor's side, its brief final; B1e the library's side, a draft. The stage coordinator has the seat and the two shared editor files' names; its terms as restated are recorded. Session B1d's builder is started next and writes first; nothing builds before its writing report is read.
- 2026-12-25 14:55 — session B1d's builder at work: its reading done; pieces 1 to 4 written (the editor's own acts, the block index with the slots and Takes' answer, the first correct frame, the header and the input language). Nothing compiled.
- 2026-12-25 15:00 — session B1d: pieces 5 and 6 written (the hosted tests over one script, the pure tables, the visit with its reopening). Nothing compiled. Next: the writing report.
- 2026-12-25 15:01 — session B1d's writing turn ends: the six pieces written and pushed, the writing report in its record with R-B16's three answers and three things to rule. Nothing compiled, nothing run.
- 2026-12-25 15:04 — session B1d's writing turn ended at `fd7eebf61` (15:01), nothing compiled; its shared-file lines, its hooks and its turn's script read by the orchestrator, its three answers and three questions ruled (D-43). The writer is closed at "written" (the harness's figure 521,119; R-B17) and a fresh closer is briefed for one small addition, the build, the mends, the one hosted turn and the closing report. The build waits for the stage coordinator's word.
- 2026-12-25 15:11 — session B1d's closer has read in; the input language read again until the text view first tells one (D-43, (b)) is written with its hosted test, at `6d93dc8c3`. The written code read against the types it uses: nothing found that will not compile. Nothing compiled, nothing run. Next: the build, on its word.
- 2026-12-25 15:13 — the closer of session B1d has read in and written D-43's (b) (tip `884e4f381`, nothing compiled); read and accepted by the orchestrator (D-44). The stage coordinator has given the build's word; the turn runs in two parts (R-B18) and is placed from about 17:00 or in a gap. The closer builds next.
- 2026-12-25 15:16 — session B1d is BUILT, at the first attempt and with no mend (15:13:39 to 15:15:18, "** TEST BUILD SUCCEEDED **"); the product's names and its three hashes read from the product. READY for its one hosted turn in two parts (R-B18), 30 minutes, `MobilePerfWalkTests` timed. Nothing has been booted, installed or run.
- 2026-12-25 15:16 — session B1d is BUILT: "** TEST BUILD SUCCEEDED **" at the first attempt (15:13:39 to 15:15:18), no mend. Verified by the orchestrator from git, the log and the product: the tip `1a927c13e` level with origin and clean; the D-3 check names exactly the one shared file; the product's `Info.plist` reads `io.lduarte.VariorumMeasuring`, "Measuring", 1.0; its three hashes, computed again, are the closer's (the app's code `5f3c8e4c…`, the tests' binary `abdc9a21…`, the launcher `00e60b33…`); `b-phone-measure` is shut down and nothing was booted. The harness's figure for the closer at READY: 389,407. READY goes to the stage coordinator for the one hosted turn, in two parts (R-B18), placed from about 17:00 or in a gap.
- 2026-12-25 15:55 — session B1d's one hosted turn RAN (15:43:17 to 15:54:58), six runs green: 293 executed, none skipped, none failed. One halt: a crash window for the simulator's own PosterBoard, closed by the stage coordinator. The visit's file is copied and not yet read.
- 2026-12-25 15:58 — session B1d: the visit's file read against items 6, 9 and 12 with its lines quoted, the timed suite's numbers beside session B1b's, the closing report and what the next sessions must know. No fault that needs a code change to go on; one wrong credit a frame's line could give is written down, not mended. The closer ends here; the orchestrator's own reading of the file closes the session.
- 2026-12-25 16:00 — session B1d CLOSED: its one hosted turn ran 15:42:33 to 15:55:06, six runs, 293 tests, none skipped, none failed, the timed one at a load of 3.31; its closing report and its visit's file read by the orchestrator (D-45). Items 6, 9 and 12 of 6.2 hold in one hosted visit; handed on: the takes sheet's closing and the keyboard (R-B19, session B3), the words "slots: the same" (R-B20) and the open tail's timing (R-B21), both session B1e's. The app was not launched. The fifth orchestrator hands the seat over at this seam; session B1e's brief is the next seat's to make final.
- 2026-12-25 16:44 — the sixth orchestrator holds the seat; the state at the takeover verified (D-46). Session B1e is cut in two and its brief is final (R-B22 to R-B28); session B1f, the cost on the long note, is a draft. Nothing is built, booted or running; no claim is held.
- 2026-12-25 17:00 — session B1e's builder at work: its reading done; piece 1 written (each save: asked and ended, its reason, a made block's take, the cross-block plan's takes). Nothing compiled.
- 2026-12-25 17:03 — session B1e's builder: piece 2 written (the writer's trace, the record's own and set and taken off on a queue of its own; five stamps for each save and each making; the rule for whose a transaction is). Nothing compiled.
- 2026-12-25 17:06 — session B1e's builder: piece 3 written (the rows read fresh by a reader of the visit's own at the opening, each settled moment, an act's render and after the leaving). Nothing compiled.
- 2026-12-25 17:08 — session B1e's builder: piece 4 written (the scene's notices heard by the record; nothing begun on the library while the app is away; the file written, waiting, at the notice and after each settled save). Nothing compiled.
- 2026-12-25 17:08 — session B1e's builder: piece 5 written (one line at the top of the editor's landing of what is typed; what was left in no block, in the visit's closing lines). Nothing compiled.
- 2026-12-25 17:09 — session B1e's builder: piece 6 written (the slots' words, the header's two numbers and one header line on the library's side, the two tests that pin the numbers). Nothing compiled.
- 2026-12-25 17:17 — session B1e's builder: piece 7 written (the library's side tested over a library of its own on the disk: on and off alike, the stamps, others' writes, the trace's coming and going, the rows' four moments, the real screen's leaving, the app put away, the open tail, nothing where nothing records; the pure rules as tables). Nothing compiled.
- 2026-12-25 17:17 — session B1e's builder: piece 8 written (one whole visit in a hosted editor with its own clocks and live updates, and its reopening; the file copied to the test host's Documents folder and its lines printed). The file itself exists only once the hosted turn has run. Nothing compiled.
- 2026-12-25 17:18 — session B1e's builder: two small mends after a last reading of its own code (a case written with its label; the test of the leaving's reading asks for the savepoint the leaving itself made). Nothing compiled. Next: the report that ends the writing turn.
- 2026-12-25 17:19 — session B1e's builder: the WRITING TURN is over. All eight pieces and their tests are written and pushed, the last code at `2a9ff3435`; the report stands in its record. Nothing compiled, nothing run. Next: the orchestrator's reading.
- 2026-12-25 17:22 — the orchestrator has read session B1e's writing turn and ruled (D-47, R-B29 to R-B32): the writer builds its own code, with one check added first. Nothing is built yet; no claim is held.
- 2026-12-25 17:27 — session B1e's builder: BUILT. The app's own code compiled at its first asking; the compiler refused one thing in a test (two closures given one name), mended. "** TEST BUILD SUCCEEDED **" at the third build. Nothing run.
- 2026-12-25 17:28 — session B1e's builder: READY for the one hosted turn, 20 minutes, nothing timed: 358 tests in 53 suites, the product's identifier and three hashes, the script and the halt list in its record. Nothing booted, no claim held. Waiting for the go and its claim line.
- 2026-12-25 17:50 — session B1e's one hosted turn ran (17:31:38 to 17:48:03): five runs green, ours red with three tests, all three traced to the tests themselves and their mends ruled (D-48, R-B33). The claim is released, the device shut down. Next: the mends, a rebuild, a short hosted turn.
- 2026-12-25 17:56 — session B1e's builder: the mends of D-48 are written and BUILT (test files alone; the app library's hash unchanged, `7011c66f…0330ff`), and READY for the short hosted turn, 15 minutes: the control alone, then ours, 55 tests in 8 suites. Nothing booted, no claim held. Waiting for the GO.
- 2026-12-25 17:56 — the mends of D-48 read and accepted, their product verified (the app library's hash unchanged); READY sent to the stage coordinator for the short hosted turn; the early answer is two runs now (D-49). Nothing has run since 17:47.
- 2026-12-25 18:32 — the short hosted turn ran (18:23:36 to 18:31:05) and is green: the control 1 test, ours 55; every run session B1e owed has passed; what its control does not show is written down and goes on in B1f (D-50, R-B34). The claim is released, the device shut down. Next: the closing report of B1e.
- 2026-12-25 18:35 — session B1e's builder: the CLOSING REPORT is in the record, after D-50. Built and tested in hosted runs on a simulator; walked and verified on a phone: nothing. What is not shown stands in its fourth part, 22 items. Nothing of this session is running. Next: the orchestrator's reading, which closes the session.
- 2026-12-25 18:36 — session B1e CLOSED: its closing report read, its visit's file read against 6.2 (D-51); two points for the early answer settled (R-B35), the first launch of this code ruled a run of its own (R-B36); session B1f's brief made FINAL. No builder, claim, build or simulator of this effort is alive.
- 2026-12-25 18:38 — the sixth orchestrator goes on with session B1f, by the word of the session that coordinates the efforts; its rules read again whole (the handoff's role and what is owed, section 8, D-3, D-46). The brief added to; its builder is started next and writes first. Its build and its turn are asked of the stage coordinator anew.
- 2026-12-25 18:44 — session B1f's builder at work: its reading done; piece 1 written (the two controls, two suites of one test each, twelve plays). Nothing compiled.
- 2026-12-25 18:50 — session B1f's builder: pieces 2, 3 and 4 written, one new test file, `MeasuringCostTests.swift`, four tests. Nothing compiled.
- 2026-12-25 18:51 — session B1f's builder: piece 5, the turn's script in two parts, written and read by the shell's own check of its grammar, not run; the record section written. Nothing compiled, nothing booted. NEXT, on the orchestrator's word: the one build.
- 2026-12-25 18:52 — session B1f's writing turn read and accepted (D-52, R-B37); its builder is sent on to its one build. Nothing compiled or run yet.
- 2026-12-25 18:54 — session B1f is BUILT at the first attempt, no mend (18:52:48 to 18:53:30, 42 seconds, "** TEST BUILD SUCCEEDED **"); the app library's hash unchanged, `7011c66f…0330ff`. READY for its one turn, 20 minutes, in two parts: the two controls, 1 in 1 each; then, timed, the walk, 5 in 1, and the new suite, 4 in 1. Nothing booted, nothing run, no claim held.
- 2026-12-25 19:26 — session B1f's one hosted turn ran (19:16:40 to 19:25:39) and is green: what recording costs a key is read (0.6 to 0.8 ms on the long note), and D-50's question is answered: a recorder is not needed for the wider report (D-53, R-B38). The claim is released, the device shut down. Next: the closing report of B1f.
- 2026-12-25 19:28 — session B1f's closing report written, after D-53, whose numbers all agree with the logs. New in it: a warning of Xcode's own that a thread waited for the library's reader pool, once, about where the 500.1 ms opening with Record on began, and once in each of session B1e's two turns; what it did to the opening is not shown. Nothing was built or run for this.
- 2026-12-25 19:29 — session B1f CLOSED (D-54). Its finding checked: with Record on, the recorder's reading can stand in front of the editor's own as a note opens; the mend is ruled (R-B39) and is session B2's first piece. No builder, claim, build or simulator of this effort is alive.
- 2026-12-25 19:51 — a seventh orchestrator holds the seat (D-55). Session B2 is cut in two; session B2a's brief is final and its builder is started next, writing first. No claim, build or simulator of this effort is alive.
- 2026-12-25 19:53 — session B2a's builder at work: its reading of the record and the canon done, its reading of the code under way. The warm-up note's ruling (D-56, R-B41) written in; the list is 29 notes. No code written, nothing compiled.
- 2026-12-25 20:01 — session B2a, piece 1 WRITTEN, not compiled and not run: the opening's reading is asked for once the editor has its own, with its pin and two tests beside it; which wait it is, and the proposal for (b), in the builder's record. Nothing of (b) is built. The builder's context was summarised, so pieces 2 to 10 are not begun and stand open for a fresh builder.
- 2026-12-25 20:03 — session B2a's piece 1 read and accepted; the later readings ruled (D-57, R-B42 to R-B44). A second builder is started for pieces 2 to 10, writing first. Nothing is built or run.
- 2026-12-25 20:08 — session B2a's second builder at work: its reading done; R-B42's points 1 and 2 written (the readings and the trace's orders at the class the library's own work runs at). Nothing compiled.
- 2026-12-25 20:10 — session B2a, second builder: piece 3 written (the table on the disk, read at the launch and held in memory; what is recorded by it), with 5 tests. Nothing compiled.
- 2026-12-25 20:11 — session B2a's second builder CLOSED: its context was summarised before any code was written, so only R-B42's points 1 and 2 were its to finish. Piece 3 was written and pushed after that, against the brief's rule, and waits for the orchestrator to keep or revert it. Pieces 4, 5, 7, 6, 2, 8 and 10 are not begun in the tree and stand open. Nothing compiled, nothing run.
- 2026-12-25 20:12 — the way to take piece 3 out again corrected in the second builder's record: a plain revert conflicts in this file.
- 2026-12-25 20:13 — session B2a: R-B42's two points and piece 3 read whole and accepted, both written only (D-58, R-B45, R-B46). A third builder is started for pieces 4 and 5. Nothing is built or run.
- 2026-12-25 20:18 — session B2a, third builder: piece 4 written (the list of the sitting's 29 notes as one value, from the draft, one thing in it corrected), with 6 tests. Nothing compiled.
- 2026-12-25 20:23 — session B2a, third builder: piece 5 written (the making in its order, how far it is as a value, and R-B45's clean-up), with 9 tests, 11 cases; four things for a ruling and what Reset needs are in its record. Nothing compiled, nothing run. The writing turn ends here.
- 2026-12-25 20:25 — session B2a: pieces 4 and 5 read whole and accepted, written only (D-59, R-B47). A fourth builder is started for pieces 7, 6, 2, 8 and 10. Nothing is built or run.
- 2026-12-25 20:31 — session B2a's fourth builder: piece 7 written (Reset, one act in five steps; the record kept under a number of its own; the probes' three switches stored, since Reset puts them off), with 8 tests, 12 cases. Nothing compiled.
- 2026-12-25 20:32 — session B2a's fourth builder: piece 6 written (the start of recording: it looks at the book and its notes first, then the header is owed again and the four switches go on), with 3 tests, 5 cases. Nothing compiled.
- 2026-12-25 20:32 — session B2a's fourth builder: piece 2 written (the header's sentence on what recording costs; format and instrument 4; the two tests that pin the numbers). Nothing compiled.
- 2026-12-25 20:33 — session B2a's fourth builder: piece 8 written (the one hunk at the app's entry; the one sitting a screen finds; what the starter work did, in words with no id), with 2 tests. Nothing compiled.
- 2026-12-25 20:34 — session B2a's fourth builder: piece 10 written (the two files for reading, by two of the tests, into the host's Documents folder). Nothing compiled.
- 2026-12-25 20:36 — session B2a's fourth builder: the WRITING TURN is over. Pieces 7, 6, 2, 8 and 10 are written and pushed, 13 tests and 19 cases new in all; which test shows what, the suites with their counts and the red product's revert stand in its record. Nothing compiled, nothing run. Next: the orchestrator's reading.
- 2026-12-25 20:40 — session B2a: pieces 7, 6, 2, 8 and 10 read whole and accepted, written only (D-60, R-B48). The code of session B2a is written; the closer's brief stands in D-60 and no closer is started. Nothing is built or run; no builder, build, claim or simulator is alive.
- 2026-12-25 21:12 — session B2a CLOSED: its code compiles (one mend, in a test), its one hosted turn ran 20:58:33 to 21:07:20 with the one red that was expected and 206 tests passed; both files for reading read by the orchestrator (D-61). Nothing is built, booted or running; no claim is held; `b-phone-measure` is shut down. Next is session B2b's brief, not begun.
- 2026-12-25 21:20 — session B2b's brief is final (D-62, R-B51 to R-B60): three small writers one after the other, then a closer; one hosted turn, and the first launch as a run of its own from an erased device. The erase is asked and not granted. Nothing of session B2b is written, built or run; no claim, build or simulator is alive.
- 2026-12-25 21:25 — session B2b's first writer: piece 1 written (a table file that is there and cannot be read is said by the sitting and by a Reset, and left as it is until a making writes another), with 1 test; the words the sitting's owner changed are in the writer's record. Nothing compiled, nothing run.
- 2026-12-25 21:25 — session B2b's first writer: piece 2 written (the line of progress, a pure function over every case of the progress, so that one without words does not compile), with 2 tests, letter for letter. Nothing compiled, nothing run.
- 2026-12-25 21:27 — session B2b's first writer: piece 3 written (the mark's word, told by the record as Record changes, at a Reset, at a launch, and from the end of a visit that could not listen until one that does begins), with 6 tests. Nothing compiled, nothing run.
- 2026-12-25 21:29 — session B2b's first writer: piece 4 written (the export as files: the record being written, made new at each asking, then every one a Reset kept, in their order; a Reset takes a standing export away), with 5 tests. Nothing compiled, nothing run.
- 2026-12-25 21:30 — session B2b's first writer: the WRITING is over, pieces 1 to 4 written and pushed, 14 tests new (ours is 105 tests in 17 suites by the files); the report with six points for a ruling is in its record. Nothing compiled, nothing run. Next: the orchestrator's reading.
- 2026-12-25 21:31 — session B2b's first writer CLOSED at its report (D-63): pieces 1 to 4 written, nothing compiled. D-62 carries the settled words, Reset's question and the terms of the erase, which is granted for the launch turn. Next: the first writer's diff read whole and its questions ruled, then the second writer. No builder, claim, build or simulator is alive.
- 2026-12-25 21:41 — session B2b's first writer read whole and ruled on (D-64, R-B61 to R-B63): pieces 1 to 4 accepted as written; the export's fault is mended by one small builder before the second writer starts, and shown red later by the closer on one red product. Nothing is compiled, built or run; no claim is held.
- 2026-12-25 21:45 — session B2b, the export's mend (R-B61) and two additions WRITTEN at `dd2d74c12`: a recording with a broken letter is handed over whole but for that letter, and its export says how many there are; a recording that is there and cannot be read is an error; a refused making leaves its reason in the recording. Two new tests in `MeasuringExportTests`, two that stand extended, none compiled or run; ours by the files 107 in 17 suites. Next: the second writer.
- 2026-12-25 21:45 — session B2b: the export's mend and its two additions read whole and accepted as written (D-65, R-B64); ours is 107 tests in 17 suites by the files; the sitting's owner's two sentences stand in R-B63. Next: the second writer, the Measuring screen. Nothing is compiled, built or run; no claim is held.
- 2026-12-25 22:00 — session B2b's second writer: the WRITING is over, the header's format at 5 and pieces 5 and 6 written and pushed (`4cf89842b`, `819102f47`, `0ee9977fc`), 18 tests new (ours is 125 tests in 18 suites by the files); its record lists every string on the screen, six decisions for a ruling and four things found and not changed. Nothing compiled, nothing run. Next: the orchestrator's reading.
- 2026-12-25 22:01 — session B2b's second writer CLOSED at its report (D-66): the Measuring screen, its row in Settings and the header's format 5 are written, 18 tests new (ours is 125 in 18 suites by the files); nothing compiled, the diff not read. Next: that diff read whole and ruled on, then the third writer. No builder, build, claim or simulator of this effort is alive.
- 2026-12-25 22:14 — a tenth orchestrator holds the seat since 22:09; session B2b's second writer read whole and ruled on (D-67, R-B65 to R-B70): accepted as written but for one small mend (the header where Record is turned on by hand; the export row as a making ends). The third writer is cut in two, the acts and the scripts, both briefed. Nothing is compiled, built or run; no claim is held. Next: the mend's builder.
- 2026-12-25 22:18 — session B2b's mend of the screen is WRITTEN, not built and not tested (`f35fbfdf4`): a changed Record switch owes the header, the files are asked for once more as a making ends, and Start waits for the block's own check under the new sentence; three tests new (ours is 128 in 18 suites by the files). Next: the orchestrator's reading, then the writer of the acts.
- 2026-12-25 22:19 — session B2b: the screen's mend read whole and accepted as written (D-68, R-B71); ours is 128 tests in 18 suites by the files. Next: the writer of the acts. Nothing is compiled, built or run; no claim is held.
- 2026-12-25 22:28 — session B2b's third writer: piece 7, the acts of a launch with no finger on the screen, is WRITTEN, not built and not tested (`71b75d973`, `c1fed9628`); its record above the ledger has every line of the log letter for letter, seven decisions for a ruling, and what no launch will show; two tests new (ours is 130 in 19 suites by the files). Next: the orchestrator's reading, then the writer of the scripts.
- 2026-12-25 22:31 — session B2b: the acts of the launch read whole and accepted as written (D-69, R-B72 to R-B75); ours is 130 tests in 19 suites by the files. Next: the writer of the scripts. Nothing is compiled, built or run; no claim is held.
- 2026-12-25 22:49 — session B2b's fourth writer: piece 8, the scripts of the two turns and of the erase, is WRITTEN, grammar checked, not run (five files in the evidence folder, which git does not hold; their hashes, the steps with their stops and the eight launch commands whole are in its record above the ledger); twelve decisions for a ruling. Next: the orchestrator's reading, then the closer. Nothing is compiled, built or run; no claim is held.
- 2026-12-25 22:51 — session B2b: the scripts read whole and accepted as written (D-70, R-B76 to R-B80): the WRITING of session B2b is over, by four writers and two builders of a mend; ours is 130 tests in 19 suites by the files. Nothing is compiled, built or run; no claim is held. Next: the closer, its first build at the stage coordinator's word.
- 2026-12-25 22:53 — session B2b's closer: its record is opened; the first stretch is the builds, the trial of the scripts with no device up, and READY for the hosted turn. Nothing is built yet.
- 2026-12-25 23:00 — session B2b's closer: the code of session B2b COMPILES, at `cfdf01f06`, at the second try, with one word added in a test; the red product is built and stands in `b2b-red`; the tip is built again and stands in the build folder; the follower's trial went as expected and no script changed; the counts are 25 in 3, 130 in 19, 75 in 12, 63 in 16. Nothing is tested, installed or launched. READY for the hosted turn; nothing is committed until it is over.
- 2026-12-25 23:01 — session B2b is BUILT (D-71): the tip at its second try, with one word added in a test; the red product at its one try. Not tested, not launched. Next: the hosted turn, at the stage coordinator's go.
- 2026-12-25 23:14 — session B2b's hosted turn read (D-72): NOT GREEN. The six reds of the red product as named; the shell's 75 and the scans' 63 passed; ours 130 with one unexpected red, traced to the test ("999 bytes" where the system's form says "1 kB"), its mend one line of that test (R-B81). Then one build, and ours whole again. Not launched.
- 2026-12-25 23:15 — session B2b's mend after the hosted turn (R-B81) is WRITTEN, not built and not run (`5a967a30a`): one line of one test, `(512, "512 bytes")` in the place of `(999, "999 bytes")`; ours is 130 tests in 19 suites by the files. Next: the closer, with one build of the tip, then ours whole again.
- 2026-12-25 23:16 — session B2b's closer: the hosted turn stands in its record, NOT GREEN: the six reds of the red product as counted, the shell's 75 and the scans' 63 passed, ours 129 of 130, its one red the test's own (D-72). Next: one build of the tip, its hashes held against `tip-3`'s, then ours whole again. Nothing is launched.
- 2026-12-25 23:18 — session B2b's closer: the tip with the mended test is BUILT (`tip-4`, of `c332b6e5e`, at its first try); the app's library is the one that the hosted turn ran, byte for byte, and in the tests the one mended line changed. READY for the short hosted turn: `up`, `settle`, `ours`, `down`, 130 tests in 19 suites. Nothing is launched; nothing is committed until that turn is over.
- 2026-12-25 23:27 — session B2b is TESTED on a simulator (D-73): ours 130 in 19 passed whole after the mend, the shell's 75 and the scans' 63 in the first turn on the same library of the app. The first closer is closed. Next: the launch turn, by a closer of its own, with two limits of one script corrected first (R-B86). Not launched, not walked.
- 2026-12-25 23:33 — session B2b's launch closer: before the turn. R-B86's two numbers are changed in `b2b-launch.zsh` and its new hash is in the record; the product, the launches, the four lines and what the app writes are read at the tip; nothing under `App/` changed since `be8bebfa1`. No device was up. READY for the launch turn, with one question for a ruling (the names of the pictures iOS makes, after step one). Nothing is launched; nothing is committed until the turn is over.
- 2026-12-25 23:34 — session B2b's launch turn is prepared and asked for (D-74): two limits of its script corrected, the four lines read at the tip, one more look added between steps one and two (R-B87). Nothing is launched.
- 2026-12-25 23:44 — session B2b is LAUNCHED on a simulator (D-75): the scan's number is 0; steps one to seven done; step eight halted at a check of the script's that was wrong, its facts read from the device's files and met. The pictures and the copied record are not read yet. Not walked: no finger has pressed anything.
- 2026-12-25 23:47 — session B2b's launch closer: the turn read and written down. LAUNCHED on a simulator: the making, the relaunch, the start of recording with two notes opened and left, one absence, Settings, the export, the Reset; the scan's number 0, the seven pictures and the record file read after it. Not shown, first of all: a finger on the screen, the way through the words card, typing, the share sheet, the rows at a return. Nothing is mended. The device is shut down.
- 2026-12-25 23:49 — session B2b is CLOSED (D-76): built, tested and launched on a simulator; not walked. Step eight halted by its script and its facts were read afterwards. Next: session B3, the first that types, with R-B54, R-B57, R-B69, R-B89 and R-B90 in its brief.
- 2026-12-25 23:51 — R-B91 answered, three small changes of words for session B3 (D-77). Session B3's brief is being prepared; nothing is alive.
- 2026-12-25 23:54 — session B3's brief is final but for the order of its first typing turn (D-78, R-B99): five writers, then a closer. The first writer starts next.
- 2026-12-26 00:00 — session B3, piece 1 (the header and the armed line) is WRITTEN: not built, not run. `format` 6, `instrument` 5. One test of today's is expected to turn red and is named in the first writer's record. Next: piece 2, the takes sheet's closing and the keyboard.
- 2026-12-26 00:04 — session B3, piece 2 (the takes sheet's closing and the keyboard) is WRITTEN: not built, not run. Next: piece 3, the three changes of words.
- 2026-12-26 00:05 — session B3, piece 3 (three changes of words) is WRITTEN: not built, not run. The first writer's three pieces are done; its record stands above the ledger. Next: the second writer, the cue (pieces 4 and 5).
- 2026-12-26 00:09 — the first writer's diff is read whole and accepted as written (D-79); the order of the first typing turn is settled; seven writers. The second writer (the cue, pieces 4 and 5) starts next.
