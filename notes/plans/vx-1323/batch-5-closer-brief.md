# VX-1323 — BATCH 5, THE CLOSER (a fresh `opus-implementer`, narrow)

**Why you exist.** Batch 5 (the AI door) was written whole by its first implementer while builds were closed, so none of it has been compiled or run. That session passed the context guideline and handed off at a clean seam (the session-resiliency protocol's split: one session for the thinking, a fresh narrow one for the mechanical half). You finish the batch: make it compile, run it, prove its pins red on old, close its record. You design nothing.

**Read first, and only this:** `notes/plans/vx-1323-execution-plan.md` section 5 (ENVIRONMENT TRAPS, binding) · `notes/plans/vx-1323/batch-5-brief.md` (what the batch is and what is fixed) · the plan's "BATCH 5 RECORD" whole, with its last section "HANDOFF TO THE CLOSER" · `notes/plans/vx-1323/design.md` sections 2, 8 and 9 · the batch's diff: `git diff 41aadc636..HEAD -- Sources Tests App` · `notes/SessionResiliencyProtocol.md`, the implementer's protocol. Do not re-read the run's other records.

**One rule about `notes/MCPSpec.md`:** you change no wire shape and no sentence a client reads. If a compile fix or a failing test can only be settled by changing either, STOP that piece, read MCPSpec in full, and only then change it, recording the change and why; if in doubt, stop and report.

## The pieces, each its own commit, pushed

1. **Compile.** `swift build`, then the test targets, fixing what the compiler objects to in the batch's own files. A fix keeps the committed design: where a helper the code assumed does not exist, use the existing one the neighbouring tests use; where a signature differs, follow the real one. Every fix is listed in your record (file, what, why).
2. **Run the batch's suites** (the handoff names them and their commands): the name read's suite, the door's rule and lanes suites, the `collecting` pins, the hers-alone pin, the docs pins, the two-store catalog. A failure is traced before it is fixed: a wrong test and a wrong mechanism are told apart in writing.
3. **Red on old.** Each revert the handoff lists: announce it in your record first, apply it as a behavioural revert (the mechanism emptied, the API kept), run the named tests, record the failing lines, restore with `git restore --staged --worktree <file>`, verify `git diff` empty. A pin green on both sides is recorded as hollow, not fixed.
4. **The whole package** green (`SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24 swift test`), its result lines quoted exactly; the known issues named against the standing fifteen (VX-1334's 8, the Castle pair's 5, VX-1187's 2).
5. **`xcodebuild build-for-testing`** on the Mac scheme into `DerivedData/vx1323-b5`, its verdict line quoted; the folder deleted once the verdict is recorded (nothing hosted runs on it).
6. **Close the record:** LIVE STATUS flipped per piece, the fixes listed, the sentences in the design's section 11 checked against the strings as they now compile, and your final report.

## Not yours

Any new behaviour; any face of the app; canon files; the field guide. The folders `App/Variorum/DerivedData/vx1323-b3-*` are another batch's test products held for the orchestrator's hosted windows: never build into them, never delete them. The orchestrator runs hosted windows and a walk from those products while you work; a Variorum test host or a Debug app you see running is not yours.

## Your final message

The commits by SHA; every compile fix (file, what, why); each suite's result line; each revert's red lines; the whole-package result lines exactly as printed; the `build-for-testing` verdict; whether any wire shape or client-read sentence changed (it should not have) and, if one did, exactly what; anything left PARTIAL with its reason; and whether the worktree is clean and pushed.
