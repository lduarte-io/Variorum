# VX-1324 UNIT 2 RIDER, SESSION 2b — the phone's five source scans compare as bytes (VX-1266; the phone profile's lever P4)

**NOT DONE (first line, kept current):** nothing is built yet — the trace is under way. Nothing of this session is COMPILED or RUN: a QUIET is on and no build happens in this worktree (A-1324-25); the one product set is the pinned checkout's, at the commit this record's WAITING names.

The brief is `notes/plans/vx-1324-test-harness-part-three.md`, UNIT 2 RIDER, SESSION 2b; its BINDING PRINCIPLES (S-1…S-6, VX-1260's H-1…H-5), the rulings A-1324-1…26 (A-1324-25 above all: products are built in a pinned checkout), the review foci and the ENVIRONMENT TRAPS bind. Evidence classes on every claim: **MEASURED** (a named run or log) · **TRACED** (code read by me) · **READING** (not yet shown) · **PENDING** (a window owes it).

**THE QUIET RULE:** immediately before any `xcodebuild`, `swift build` or `swift test`, `[[ -e App/Variorum/DerivedData/vx1324-QUIET ]]` is checked in this worktree; if it exists nothing starts. This session starts no build at all (the brief).

**Runs I started that are still alive:** none. **Reverts in flight:** none (none is planned: both roads live side by side in the code, chosen by a knob). **Probes in the tree:** none yet. **Not mine, seen in the ignored scratchpad:** `App/Variorum/VariorumMobileTests/scratchpad/ZZU2AbsenceProbeTests.swift` (unit 2's probe, waiting for its window) — never touched.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 0 | Required reading (CLAUDE.md and its canon; the plan whole; `SessionResiliencyProtocol`; the phone profile `vx-1261/unit-4-phone.md` whole (its SCAN rows and P4); session 5c's ROW B, AS BUILT and the rest of `unit-5b-mac-fixed-waits.md` from PIECE 3 on; the Mac's `NoLiteralColourTests.swift` as 5c built it; the five scans' files — `MobileRawErrorPinTests.swift` whole, `MobileLookSourceTests.swift` whole, `MobileStructuralTests.swift` (the two sweep suites and the file's head), `MobileBookFixesTests.swift` (the gathering-word suite and the file's head); the strippers' own pin; unit 2's record (its window plan and driver); `Tools/hosted-run --help`) | DONE |
| F | The fence (A-1324-4), before the first edit and before the final commit | DONE before the first edit — below |
| 1 | The trace: what each scan reads, how it strips, where its seconds go | DONE (this commit) — PIECE 1 below. The profile's account holds for the literal reader and the colour walk, NOT for the two stripper scans: there the seconds are a `Regex` made anew for every line (READING, from the same kept log's sibling tests) |
| 2 | The build: each scan's faster road in front of its unchanged one; verdict and report the old ones | NOT-STARTED |
| 3 | The measuring knob (`VARIORUM_SCANS_ONE_BY_ONE=1`, the Mac's name) | NOT-STARTED |
| 4 | The probe (ignored scratchpad; kept as text): both roads over the real tree and a constructed root | NOT-STARTED |
| 5 | The window plan and its driver; the fence re-check; WAITING | NOT-STARTED |

## FENCE CHECK (A-1324-4)

- **Before the first edit (2026-12-14, after `git fetch origin`):** `git diff --name-only origin/main...origin/<branch>` for `vx-1170-takes-compare-follow-ups` (`188a8be9d`), `vx-1232-lanes-tags-polish-2` (`a5c62a8ac`), `vx-1323-tag-delete` (`70556d4d1`), and beyond the brief's three `vx-1232-comment-pass` (`06df7b617`) and `vm-271-phone-editor-design` (`b6e979eae`): **none changes a file under `App/Variorum/VariorumMobileTests/`** (`vx-1236-course-findings-intake` is merged into main). The four files this session may edit — `MobileRawErrorPinTests.swift`, `MobileLookSourceTests.swift`, `MobileStructuralTests.swift`, `MobileBookFixesTests.swift` — and the one it will not edit but whose shared stripper it changes (`MobileMembershipTests.swift`) are clean. `origin/main` (`41356184a`) is in this branch. **YIELDED: none.**

## PIECE 1 — THE TRACE (TRACED from the code; seconds MEASURED in a kept log; the split a READING)

**The seconds** are VX-1260's kept whole phone run (`~/dev/variorum/App/Variorum/DerivedData/vx1260-evidence/gate/phone/phone.log`, READ ONLY, tree `4029b6e47`; the five files and `MobileMembershipTests.swift` are byte-identical there and here — `git diff 4029b6e47 HEAD` on them is empty; the two roots differ by 8 files, +274/−86 lines). **The sizes** are this tree's, COUNTED by a read-only script (`probes/u2b-count.py.txt`).

| # | Test (suite · file) | Reads | How (TRACED) | Seconds |
|---|---|---|---|---|
| 1 | `noPhoneSourceRendersARawError` (`MobileNoRawErrorPinTests` · `MobileRawErrorPinTests.swift`) | `VariorumMobile/` — 101 files, 1,940,387 bytes, 40,282 lines | each file through `strippingComments` — a machine over `Array(source)` (Characters): in code, up to three `has(_:)` a position, each building a `String` from an `ArraySlice<Character>`, and every kept Character appended to the output one at a time; then, for EVERY line, `Self.forbidden.filter { line.contains($0.pattern) }` — `forbidden` is a COMPUTED static holding eight `Regex` literals, so each line makes eight new `Regex` values; on a hit, `Self.logCall` likewise | 15.505 |
| 2 | `noErrorsDumpIsLoggedInPublic` (`MobileErrorLogPrivacyPinTests` · same file) | `Shared/` + `VariorumMobile/` — 261 files, 4,309,952 bytes, 85,119 lines | the same stripper; for every line `line.contains(Self.errorDump)` (computed: a new `Regex` a line), then `Self.publicPrivacy` on a hit | 10.569 |
| 3 | `noPhoneViewPaintsALiteralColour` (`MobileLookSourceTests` · `MobileLookSourceTests.swift`) | `VariorumMobile/` minus `MobileSourceRuleScope` — 96 files, 38,251 lines | each file through `code(_:)` (split at `"\n"`, lines whose trimmed text starts `//` or `*` dropped); per code line about 180 substring checks — 14 hues × (`Color.hue`, six `.modifier(.hue)`, `return .hue`, `.hue.opacity(`, three `lead + hue`) + ten component forms + thirteen system forms + `Color(hex:` | 3.450 |
| 4 | `nothingUserFacingNamesTheMac` (`MobileNoRedirectSweepTests` · `MobileStructuralTests.swift`) | `Shared/` + `VariorumMobile/` minus `Spike/` — 4,525 literals | each file through `stringLiteralContents` — the same Character machine shape, keeping only literal contents; per literal `literal.contains(Self.forbidden)` (computed: a new `/\bMac\b/.wordBoundaryKind(.simple)` per literal) | 1.604 |
| 5 | `noPhoneStringLiteralSaysSmart` (`MobileGatheringWordTests` · `MobileBookFixesTests.swift`) | `Shared/` + `VariorumMobile/` | `stringLiteralContents`; per literal `containsWord` (Foundation's case-blind `range(of:)`) | 1.530 |

**Where the seconds go (READING — the same kept log's siblings over the same roots, MEASURED there):**
- **Scans 1 and 2 are not the Character machine's seconds; they are the `Regex` made anew for every line.** `noPhoneFaceReadsTheEditorsUnobservedHeaderDate` (`MobileNoteEntryDateTests`, `MobileMembershipTests.swift`) runs the SAME stripper over the SAME `VariorumMobile/` root and matches ONE `Regex`, built once, against every line: **0.708 s all in**. So the Character stripper over `VariorumMobile/` costs at most ≈ 0.7 s (≈ 0.36 s a MB in this Debug build), and ≈ 14.8 s of scan 1 is its 40,282 lines × 8 fresh `Regex` values (≈ 322,000; ≈ 45 µs each, made and first matched). Scan 2: the stripper over 4.3 MB ≤ ≈ 1.55 s, so ≈ 9 s is its 85,119 fresh `errorDump` values (≈ 105 µs each). Why a fresh `Regex` costs that (TRACED to the language, not to this code): a computed property's getter runs its body at every read, and a `Regex` literal there makes a new `Regex`, whose program is compiled at its first match. The window's probe times the parts apart (PIECE 4), so this split becomes MEASURED or is corrected.
- **Scans 4 and 5 are the literal machine's seconds.** Each walks 4.3 MB through it (≈ 1.3–1.4 s); scan 4's 4,525 fresh `Regex` values (≈ 0.2 s at scan 1's rate) and scan 5's 4,525 Foundation searches are the rest.
- **Scan 3 is its checks' seconds.** Reading, splitting and filtering the same 96 files is ≈ 0.07 s (`everyStarReadsTheStarToken` 0.071 s, `everyPhoneDividerWearsTheLine` 0.067 s — the same `code(_:)` over the same walk, one or two checks a line); ≈ 3.4 s is ≈ 180 checks × 38,251 lines (≈ 6.9 million substring searches).
- The profile's P4 put scans 1–2's seconds in the Character machine ("builds a `String` at every position"); that is the smaller part. The build below takes both parts.

**Two more callers ride the shared readers, their files untouched:** `MobileNoteEntryDateTests.noPhoneFaceReadsTheEditorsUnobservedHeaderDate` (`MobileNoRawErrorPinTests.strippingComments`) and `MobileCopyRegisterSweepTests.noUserFacingProtectionStringNamesAKeyFamilyInternal` (`MobileNoRedirectSweepTests.stringLiteralContents`). They take whichever road the reader takes, with the same lines and literals (PIECE 2's construction), and both suites ride every leg of the window.

**Not every file can be read over bytes (COUNTED):** two files on this tree hold a Character of two scalars — the warning sign with its emoji selector (U+26A0 U+FE0F), each in one comment line: `VariorumMobile/Features/Write/MobileNoteClipboard.swift` and `VariorumMobile/Features/Shell/MobileSettingsView.swift` (44,371 bytes of 4.3 MB). No file holds a carriage return. Those two are read a Character at a time on the new road too (PIECE 2).
