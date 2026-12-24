# VM-297 — a measuring build of the phone's editor (never merged)

**STATUS: OPEN — kickoff 2026-12-24. NEVER MERGED: no pull request, no closeout into main; this branch stays a branch.**

Ticket VM-297 (under VM-271) · Branch `vm-297-phone-editor-measuring-build`, from commit `6408d89d6` · Worktree `~/dev/variorum-vm-297` · the Pro · /architect-phase (Fable orchestrates; Opus implements and cold-reviews, one at a time).

## FOR A LATER READER

Kept current; everything below it is the working record.

- **What this is.** One Debug build of the phone app that measures today's phone editor for the design work on VM-271. It records what the keyboard asks the editor and what the text storage receives, on made-up notes only, and carries three probes, each behind its own switch and off by default. It changes none of the editor's rules and repairs nothing.
- **Where it stands (2026-12-24 15:27).** Kickoff: ticket minted, worktree made, in-flight row on main (`95045ef20`). Preflight reading in progress. No code yet. The design of the app's start is settled as far as reading can settle it (section 4, D-1) and waits on a first simulator run to be shown.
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

In progress (2026-12-24). Filled when complete: what was read whole, what by search, and why.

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

### D-3 — the identity and the entitlements: the exact lines (acknowledged by the stage coordinator, 2026-12-24 15:31)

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

## 5. Ledger

| # | Item | Status |
|---|---|---|
| 1 | Ticket, worktree, in-flight row | done 2026-12-24 |
| 2 | Preflight reading | in progress |
| 3 | The stage coordinator's acknowledgement of the entitlements lines and of the start (D-1, Road A) | done 2026-12-24 15:31: acknowledged exactly as section 4, D-3 lists them; any other line or value goes to it again first |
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
- 2026-12-24 15:31 — the stage coordinator acknowledged the entitlements lines and the start as D-1 (Road A) and D-3 have them. Still no code; the quiet stretch holds.
