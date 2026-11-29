# VX-1110 — ladder round 1 (Fable cold review, 2026-11-29)

Scope: `git diff origin/main...HEAD` at `a6db89dec` (merge-base `07cc70996`) — Units A (A1 · A2 · A3)
and B (B1 · B2 · B3), their pins, the probe, and the run records. Reviewed cold against CLAUDE.md,
AppSpec, OverallModel, SyncSpec (whole), `notes/sync-postmortem-fragments.md`, the 13j purge memo
(whole), and the run's own trace/measure records. The plan file carries no plan-time "Review foci"
section, so none were owed; the implementers' "look hardest" lists were each checked (noted below).

Verified on this tree by the reviewer (not taken from the records): `nice -n 10 swift test --filter
"VX1110"` → `33 tests in 6 suites passed`; `--filter "PurgeConvergenceTests|PurgeSweepTeardownTests|
PurgeOpsTests|SyncReconciliationProbeTests"` → `72 tests in 4 suites passed` (zero edits to those
suites, confirmed by `git diff --diff-filter=M origin/main...HEAD -- Tests/
App/Variorum/VariorumTests/` → empty). Red-on-old evidence was NOT re-run here (read-only review);
it is recorded twice per pin (pre-fix run + behavioural revert/mutation, exact output lines) in
`notes/plans/vx-1110/batch-a.md`, `batch-a3.md`, `batch-b.md`, and the mechanisms were re-derived
independently below.

## Findings

**[MINOR] · App/Variorum/Shared/SyncSession.swift:453-461 (noteRoundTiming) + the R-1110-4
verification wording · the timing layer's "round" no longer includes the sweep, and the mobile
verification tickets read exactly that readout.** Mechanism: VM-65's round timing starts when
`Status.isSyncing` turns true and ends when it turns false or `roundsCompleted` moves; B1 publishes
`isSyncing = false` BEFORE the sweep runs (Sources/VariorumCore/Sync/SyncScheduler.swift:395-424),
so every sweep — the cheap post-A1 one, but also a drain day's 16-family sweeps and the ledger
reconciliation bursts of 2026-12-06/07/21 — now runs outside the measured span. VM-182/VM-183/VM-262
were reworded to "verify on the phone's next install with the timing readout" and "close when the
phone's own numbers confirm" (R-1110-4): those numbers will confirm the trimmed EXCHANGE by
construction, partly independently of whether the sweep itself got cheap. Not a bug (it is arguably
the honest reading of "she never waits on it"), so no red-on-old pin exists for it — an
observation-class finding with the traced mechanism above. Fix shape: a line in the closeout /
VM-278 record stating what the readout now measures (the exchange only) and that the drain-day
evidence is the sweep's own report (or E-9-style mirror stamps), so the verification isn't
unwittingly measuring the span change.

**[NIT] · Sources/VariorumCore/Sync/SyncRoundContext.swift:14-18 · the one-transport assumption is
documented but unenforced.** The context's signer is built on the ENGINE's transport
(`SyncEngine.makeRoundContext`, SyncEngine.swift:574-590) and its nonces are then spent against the
JANITOR's transport (`signer.call` wraps the janitor's own `transport.*` calls). Every composition
today passes one object to both (`SyncSession.configure`, App/Variorum/Shared/SyncSession.swift:208-215;
every test world likewise), and the type's doc says so — but nothing structural refuses a future
composition that passes two, where nonces minted by one server would be presented to another and
every gated call would refuse as stale. No pin possible today (the state is unreachable in every
current composition). Fix shape, if wanted: none required; at most a sentence at the
`SyncSession.configure` janitor-wiring site naming the constraint where the composition is made.

**[NIT] · Tests/VariorumCoreTests/VX1110SweepSkipTests.swift:74-89 /
VX1110LedgerGroupTests.swift:93-98 / VX1110FamilyScanTests.swift:91-96 · three private copies of the
statement-log instrument (and SweepSkip carries its own private backdate/laySeqs beside the shared
`vx1110Backdate`/`vx1110LaySeqs` in VX1110DrainBoundTests.swift:89-123).** Test-local duplication
only; behaviour identical. Worth folding into one internal helper file on the next touch of these
suites, not before.

No BLOCKER. No MAJOR. Every bug-class hazard I chased resolved into either (a) behaviour identical
to today's by a mechanism I could derive end to end, (b) a behaviour change this run RULED and
recorded as a provisional for her (P-1110-1 through P-1110-5, P3-9's keeping-direction
reconciliation change), or (c) a pre-existing defect the run found, ticketed and deliberately left
(VX-1115's E2/E4, E1's needless push, the stranded-original live-comment `.stale`-forever family,
the pruning starvation) — none of which this diff makes worse, and two of which (E1, E3) are now
pinned as today's behaviour by P3-2/P3-9 so they cannot drift silently.

## The hard derivations, re-done cold (what they rest on)

1. **A1's equivalence** (the heart of the diff). For a tombstone-arm root R — row exists, dead,
   own `sync_row_seq` s with s > horizon ≥ 0 — `familyVerdict`
   (Sources/VariorumCore/Sync/PurgeJanitor.swift:664-705) can only answer `.stale` or `.deferred`:
   s > 0 sets `anySynced` (so never `.eligibleLocalOnly`), and when the loop reaches R, `s > horizon`
   clears `allSyncedEligible` (so never `.eligibleSynced`); `.deferred` writes nothing (a counter);
   `.stale` writes exactly the live intents naming R (`completeStaleIntents`, :767-784, keyed on the
   ROOT alone — verified) — zero writes when no live intent names R. The `waits` test
   (:599-615) excludes precisely the roots where s > 0 ∧ s > horizon ∧ no live intent names R, and
   intent-arm roots never take it (the 13j B1 stale-intent class stays judged). So the skip leaves
   the store byte-identical on both roads (pin (a) additionally asserts the full store dump equal).
   The one residual is report-only: a `.stale`-with-no-intent family now counts as deferred — checked
   by the batch against every existing `familiesDeferred`/`staleIntentsCompleted` assertion.
2. **A2's parity**: the placement read split into the two disjoint partial-index halves (live/dead,
   `UNION ALL`, PurgeFamily.swift:197-206) and the ancestor read driven from the ancestor set
   (`anc CROSS JOIN block`, :217-240) — same rows, pinned by equivalence tests that keep the OLD SQL
   verbatim as oracles (VX1110FamilyScanTests.swift:191-278, non-vacuous: live+dead, dead-only,
   archived-ancestor and placed-ancestor shapes all present); order differences are immaterial
   downstream (deleteLocal and executePurge are id-set consumers). The plan pin runs
   `EXPLAIN QUERY PLAN` on the app's own SQLite over statements captured from REAL expansions.
3. **A3's bound keeps today's order** — the first ruling's reordering was correctly STOPPED by the
   implementer's premise check (families couple through survivor detachment and lineage edges;
   batch-a3.md E1–E4, whose E4 mechanism I traced through PurgeFamily.swift:321-340 and :217-282
   myself) and re-ruled. The bound check sits at the family boundary after the already-taken skip
   (PurgeJanitor.swift:259-272), spends on `familiesPurged` only (both purge arms; deferred, stale
   and the raced-nil local arm never spend it), skips step-5 pruning on a stopped sweep, and
   `rootsLeftForNextSweep` counts distinct unprocessed roots (over-counts safely — at worst one
   extra no-op sweep via cadence reason 4, which then reports 0 and the chain stops). P3-2's twin
   drains (bounded-to-quiescence vs unbounded, constant clock, E1's world included) pin V-1.
4. **A3's per-group reconciliation** (PurgeJanitor.swift:421-475): groups by `purgedSeq` ascending —
   one seq is one `executePurge` is one family on the server, so no family splits; each group's own
   write advances the scan point to its own seq; the final state equals the old single write's
   (`maxSeq`); a cancel between groups THROWS (checked before each group, so a cancel before group 1
   throws with nothing written) and the sweep converts that to report-so-far (VX-657's contract,
   :205-214). The 13j-B2 screen-before-push invariant holds per round: all groups run inside the one
   pre-pass call, and B1's cancel guard (SyncScheduler.swift:308-324) ends a round whose pre-pass
   was cancelled — outbox intact, cursor unmoved, no pull, no push (pin B1-8, whose tooth was
   deliberately strengthened to a counting account binding so it survives B2). Across rounds, a
   partially-screened page resumes from the scan point and the next round's pre-pass finishes it
   before that round pulls or pushes. The behaviour change — the receiver now keeps what the purger
   kept where today's whole-page join dropped originals (E3) — is in the keeping direction only
   (P3-9 pins dropped ⊆ today's), recorded as PROVISIONAL P-1110-3 for her. Correct routing: a
   deliberate spec-adjacent change, held as a provisional, never an invention.
5. **B1's span and cadence**: the round publishes over (not-syncing, counted, stamped) before any
   sweep; the sweep stays inside the serialized loop (`runOneRound` returns only after it), so
   `awaitIdle()` covers it (quit — `quiesceForExit`), `retire()` cancels it at a family boundary
   (pin B1-5 with a deterministic held-gate tooth), a mid-sweep trigger is the one follow-up
   (B1-7), and a fault reaches `lastError` without un-succeeding the round and leaves the cadence
   untouched so the next clean round retries (B1-6; I re-derived that an unchanged cadence
   re-answers due). The cadence (SweepCadence, SyncScheduler.swift:118-134) is the purge memo's own
   stated cadence ("launch + hourly + after each purge confirm" §6c; "trails behind, invisibly" §2)
   restored, plus A3's left-roots continuation; the intent MARK is read at the round's end, before
   the sweep, and remembered from the decision — so a change made during the sweep costs one extra
   sweep and cannot chain (equal marks). The recorded miss classes (a Delete forever whose intent
   out-published the round's own cursor waits for the hourly sweep; a mint+completion netting an
   unchanged mark) are both bounded by the hour, invisible by the memo's design, and sit inside
   P-1110-1 for her — I re-derived both and they are stated accurately in the record.
6. **B2's context**: `makeRoundContext` reproduces the pull half's refusal cascade exactly
   (account → keys → identity → the ONE schema check; SyncEngine.swift:574-590 vs :629-641), a
   failure takes the round's own catch (same error, same face — B2-4/B2-6 pin lockstep and locked
   keys), every public entry passes nil and runs today's preflight byte-for-byte (`roundSigner`'s
   nil branch; B2-5 pins the standalone call lists), and a half whose own key read disagrees with
   the context's key id refuses the round (`admit`, B2-7) — the sentence reuse
   (`keyProofChallengeStale`) is recorded PROVISIONAL. One incidental hardening worth naming: the
   ledger pre-pass used to run with NO account-binding check (only pull/push carried VX-314), so a
   mismatched sign-in could fetch and apply the signed-in account's purge ledger against this
   library (harmless in practice — foreign UUIDs miss `rowExists` — but it advanced the scan point
   on foreign seqs); the context's account check now precedes the pre-pass, closing that door.
   The §12 grammar moves from per-half to per-round — a mid-round mirror deploy is caught by the
   next round — which widens a seconds-wide pre-existing race by seconds and is the ruled contract.
7. **B3**: one app-scope subscription made by the delegate at launch (weak services; locked ⇒ nil ⇒
   no round), the per-window `.onReceive` gone, pinned behaviourally (two real main-size windows,
   one activation, one ask) and structurally (source scan, comments stripped — and the replacement
   comment in VariorumApp.swift avoids the scanned literal, checked). The two consequences are
   recorded for her (P-1110-5 zero-window activation; launch's activation fires before services
   exist, so no new launch round).

## Clean bill (checked and found solid)

- **V-1 (purging is the one physical delete; nothing new purges, nothing kept is lost):** A1
  byte-identical by derivation + dump pin; A2 result-equivalent by oracle pins; A3 end-state-equal
  by twin-drain pin, with the two deliberate keeping-direction deltas (P3-9; the A1 report count)
  recorded. The purge-wins re-expansion inside the removal transaction, the R2-M3 in-transaction
  re-verdict, the B9 processed-skip, I10's rescue classes and the stale-intent B1 class are all
  untouched.
- **V-3 (no schema change):** no migration, no index, no mirror file in the diff; the two small
  scans A2 left (`canvas_layout`, `lens_choice`) are left exactly because V-3 forbids the index.
- **SyncSpec conformance:** no wire change (B2 removes repeated calls, adds none; RPC bodies,
  order pull→push, the pull loop's stop condition, the stage, the belt, CAS, the merge matrix all
  untouched); S1–S5 untouched; §12 lockstep check kept per round with the same refusal face.
- **13j ladder invariants re-checked by name:** B1 (stale intents complete, never re-claim — pins
  (c), P3-3), B2 (screen-before-push — pin P3-7 with the child under the LAST group, plus B1-8's
  cancelled-pre-pass guard), B3 (local-only road — pins (d), unchanged `LocalPurge`), B8 (strictly
  older than cutoff — collection SQL unchanged), B9 (processed-skip — bound sits after it), VX-657
  (family-boundary cancellation — B1-5, the teardown suite green unedited), VX-494 D3 (retire
  cancels; the save shielded — untouched).
- **Zero edits to existing tests** across both units (verified by diff-filter), with the six
  existing scheduler+janitor compositions green because a fresh chain's first clean round still
  sweeps — the parity argument holds and I re-ran the four purge/reconciliation suites green.
- **The pins themselves** are non-vacuous (positive-activity controls, teeth shown by recorded
  mutations, oracles kept verbatim), run the production write path (real operations, real
  triggers, the fake server harness — the postmortem's lesson 8), and the two app-suite B3 pins
  are honestly marked BUILT-not-RUN pending the stage window (ledger row 12 carries the gate; the
  whole core suite is likewise owed once on a quiet machine after A3's load-induced benchmark red,
  re-run green alone).
- **The cast and process:** Sync/ diff implemented by Opus implementers under the ruled briefs, the
  A3 implementer's stop on a wrong ruling was the premise-check clause working; records are
  repo-first and incremental; commits carry no attribution trailers; no shared ledger
  (QUESTIONS/master plan/TICKETS) is touched on this branch; the public-repo hygiene of the
  production readings holds (metadata only, no identifiers).
- **Side findings routed, not buried:** VX-1115 filed (High, Needs Lillian) with R-1110-2 HELD
  behind it in the keeping direction — the correct call, since deleting the five cursor rows would
  release the whole backlog through today's lineage rule; E1/E3 now pinned as today's behaviour;
  the pruning starvation, the furniture-fold marker, the needless writers and the `setAsideOriginals`
  twin scan are named for closeout tickets.
- **Provisionals complete:** P-1110-1 … P-1110-5 (+ P3-9's P-1110-3) each carry the consequence a
  ruling needs, match what the code actually does (re-derived above), and wait for QUESTIONS at the
  merge as the plan says.

**Verdict: no finding blocks the gates.** The three findings above are a wording obligation for the
closeout/VM-278 record and two nits; nothing requires a round-2-earning fix.
