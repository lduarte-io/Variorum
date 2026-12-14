#!/bin/zsh
# Tools/hosted-run-pins.zsh [--mutants] [hosted-run] — the HEADLESS pins for Tools/hosted-run: every refusal is reached
# with its own exit and nothing runs; a targeted run's command carries -collect-test-diagnostics never and a whole run's
# never does; the files land in the evidence folder; the verdict is Tools/assert-tests-ran's, never the command's; an
# xcodebuild silent after its verdict is sampled, stopped and said, while one that works or exits by itself is never
# signalled and a bystander outside the run is never touched; the claim given is released after a pass, a fail, a
# stopped hang and being told to stop, and never forced; without a claim the stage is untouched.
#
# The script under test (default: this checkout's Tools/hosted-run) is COPIED into a fresh Tools folder per case, beside
# copies of this checkout's Tools/stage and Tools/assert-tests-ran (both real) and a stand-in active-host with the real
# one's process shape (a watcher subshell beside `command | tee`). Each case runs under a throwaway HOME, so Tools/stage
# claims, reads and releases a lock of the case's own; the real stage (~/.variorum) is never claimed or released, and
# the last check reads the real stage's log for this run's claim names, which must never be there. PATH shims:
#   xcodebuild  the stub run: re-executes itself under the name xcodebuild (ps shows the real one by that name), logs
#               its arguments, prints the case's lines (its verdict line among them or not), then exits, waits, writes,
#               or computes for the case's seconds, logging every TERM it receives — bounded, so a script that never
#               stops it still ends. A bystander is the same stub, started by the case outside the run
#   sample      logs its call and writes a stand-in sample (the real one reads another process's memory)
# Nothing here posts an event, captures the display, starts a simulator, the app, a compiler or a test host, or touches
# a store. Every signal the harness sends goes to a process it started.
#
#   zsh Tools/hosted-run-pins.zsh                        # the current script: every case PASS
#   zsh Tools/hosted-run-pins.zsh <an older hosted-run>   # a script missing a rule FAILS that rule's cases
#   zsh Tools/hosted-run-pins.zsh --mutants               # each rule taken out of a copy in turn: its cases go RED
#   PIN_SHOW=1 zsh Tools/hosted-run-pins.zsh              # also print what the script said in each passing case
#   PIN_KEEP=1 ONLY="hang release-stop" zsh Tools/hosted-run-pins.zsh   # only those cases; their folders kept to read
#
# Exit 0 = every case holds (with --mutants: every mutant went red and the unchanged script passed); 1 = one did not;
# 2 = it could not run.
emulate -L zsh
zmodload zsh/datetime
MUTANTS=0
[[ ${1-} == --mutants ]] && { MUTANTS=1; shift }
UNDER=${1:-${0:A:h}/hosted-run}
UNDER=${UNDER:A}
SRC=${0:A:h}
[[ -f $UNDER ]] || { print -u2 "hosted-run-pins: no script at $UNDER"; exit 2 }
for f in stage assert-tests-ran; do
  [[ -x $SRC/$f ]] || { print -u2 "hosted-run-pins: no $f beside this file ($SRC)"; exit 2 }
done
T=$(mktemp -d "${TMPDIR:-/tmp}/hosted-run-pins.XXXXXX") || { print -u2 "hosted-run-pins: no temp folder"; exit 2 }
T=${T:A}   # the paths the script under test writes are resolved ones
OWN=()   # every process this harness started that may outlive its case
# TERM to a process this harness started, and only while its command line still runs from this harness's folder.
own_stop() { [[ $(ps -o args= -p $1 2>/dev/null) == *$T/* ]] && kill -TERM $1 2>/dev/null }
cleanup() {
  local p
  for p in $OWN; do own_stop $p; done
  if [[ -n ${PIN_KEEP-} ]]; then print -r -- "hosted-run-pins: the cases' folders are kept in $T"
  else [[ $T == */hosted-run-pins.?????? ]] && rm -rf -- $T; fi
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM HUP
CLAIM=hr-pins-$$ OTHER=hr-other-$$
mkdir -p $T/bin

# ── The shims ───────────────────────────────────────────────────────────────────────────────────────────────────────
print -r -- '#!/bin/zsh
if [[ -z ${PIN_AS_XCODEBUILD-} ]]; then export PIN_AS_XCODEBUILD=1; exec -a xcodebuild /bin/zsh $0 "$@"; fi
zmodload zsh/datetime
if [[ ${PIN_MODE-} == bystander ]]; then
  trap '"'"'print -r -- "TERM bystander $$" >> $PIN_DIR/signals; exit 143'"'"' TERM
  for i in {1..600}; do sleep 0.1; done
  exit 0
fi
print -r -- "$*" > $PIN_DIR/xcodebuild.args
print -r -- $$ > $PIN_DIR/xcodebuild.pid
if [[ -n ${PIN_IGNORE_TERM-} ]]; then
  trap '"'"'print -r -- "TERM xcodebuild $$ ignored" >> $PIN_DIR/signals'"'"' TERM
else
  trap '"'"'print -r -- "TERM xcodebuild $$" >> $PIN_DIR/signals; exit 143'"'"' TERM
fi
trap '"'"'print -r -- "INT xcodebuild $$" >> $PIN_DIR/signals; exit 130'"'"' INT
if [[ -n ${PIN_RECLAIM-} ]]; then
  { $PIN_DIR/Tools/stage release --who $PIN_RECLAIM_FROM; $PIN_DIR/Tools/stage claim --who $PIN_RECLAIM --reason "another session" --minutes 5; } >> $PIN_DIR/reclaim.out 2>&1
fi
if [[ -n ${PIN_REPORT-} ]]; then
  mkdir -p $HOME/Library/Logs/DiagnosticReports/Retired
  print -r -- "a stand-in report" > $HOME/Library/Logs/DiagnosticReports/Retired/stub-run.ips
fi
[[ -f $PIN_DIR/lines ]] && cat $PIN_DIR/lines
touch $PIN_DIR/started
end=$(( EPOCHREALTIME + ${PIN_FOR:-8} ))
case ${PIN_MODE:-exit} in
  wait) while (( EPOCHREALTIME < end )); do sleep 0.1; done; print -r -- "FAKE-XCODEBUILD: waited ${PIN_FOR:-8} s" ;;
  write) i=0; while (( EPOCHREALTIME < end )); do print -r -- "still working $(( ++i ))"; sleep 0.1; done ;;
  compute) while (( EPOCHREALTIME < end )); do :; done ;;
esac
touch $PIN_DIR/ended
exit ${PIN_RC:-0}' > $T/bin/xcodebuild
print -r -- '#!/bin/zsh
print -r -- "sample $*" >> $PIN_DIR/calls
f=
for (( i = 1; i < $#; i++ )); do [[ ${@[i]} == -file ]] && f=${@[i+1]}; done
sleep 0.5
[[ -n $f ]] && print -r -- "a stand-in sample of pid $1" > $f
exit 0' > $T/bin/sample
chmod +x $T/bin/*
SHIMPATH=$T/bin:/usr/bin:/bin:/usr/sbin:/sbin
for c in xcodebuild sample; do
  [[ $(PATH=$SHIMPATH whence -p $c) == $T/bin/$c ]] \
    || { print -u2 "hosted-run-pins: the $c shim does not shadow the real one — refusing to run"; exit 2 }
done
AH_STANDIN='#!/bin/zsh
trap '"'"'print -r -- "TERM active-host $$" >> $PIN_DIR/signals; exit 143'"'"' TERM
print -r -- "active-host: the stand-in"
[[ ${1-} == -- ]] && shift
watcher() { sleep 0.3 }
watcher &
"$@" 2>&1 | tee -a $PIN_DIR/active-host.copy
rc=${pipestatus[1]}
wait
print -r -- "active-host: the command exited $rc"
exit $rc'

# ── The runs' lines ─────────────────────────────────────────────────────────────────────────────────────────────────
HEAD="Test Suite 'All tests' started at 2026-12-13 20:00:00.000.
Test Suite 'All tests' passed at 2026-12-13 20:00:00.001.
	 Executed 0 tests, with 0 failures (0 unexpected) in 0.000 (0.000) seconds
◇ Test run started.
◇ Suite \"A pinned suite\" started.
◇ Test first() started.
✔ Test first() passed after 0.010 seconds.
◇ Test second() started."
PASS_LINE="✔ Test run with 3 tests in 1 suite passed after 0.032 seconds."
PASS="$HEAD
✔ Test second() passed after 0.010 seconds.
◇ Test third() started.
✔ Test third() passed after 0.010 seconds.
✔ Suite \"A pinned suite\" passed after 0.031 seconds.
$PASS_LINE"
FAIL_LINE="✘ Test run with 3 tests in 1 suite failed after 0.032 seconds with 1 issue."
FAIL="$HEAD
✘ Test second() recorded an issue at PinnedSuite.swift:9:5: Expectation failed: 1 == 2
✘ Test second() failed after 0.010 seconds with 1 issue.
◇ Test third() started.
✔ Test third() passed after 0.010 seconds.
✘ Suite \"A pinned suite\" failed after 0.031 seconds with 1 issue.
$FAIL_LINE"
ZERO="Test Suite 'All tests' started at 2026-12-13 20:00:00.000.
Test Suite 'All tests' passed at 2026-12-13 20:00:00.001.
	 Executed 0 tests, with 0 failures (0 unexpected) in 0.000 (0.000) seconds
◇ Test run started.
✔ Test run with 0 tests in 1 suite passed after 0.001 seconds.
** TEST SUCCEEDED **"
RESTART="$HEAD
Restarting after unexpected exit, crash, or test timeout in PinnedSuite.second(); summary will include totals from previous launches.
✔ Test second() passed after 0.010 seconds.
◇ Test third() started.
✔ Test third() passed after 0.010 seconds.
✔ Suite \"A pinned suite\" passed after 0.031 seconds.
$PASS_LINE"
RUNNING=$HEAD   # no verdict line: the run is still going

# The commands (@EV@ the case's evidence folder, @C@ the case's folder, @AH@ its stand-in active-host).
TGT=(xcodebuild test-without-building -xctestrun @C@/products/x.xctestrun -destination 'platform=iOS Simulator,id=FAKE'
     -only-testing:VariorumMobileTests/PinnedSuite)
WHOLE=(xcodebuild test-without-building -xctestrun @C@/products/x.xctestrun -destination 'platform=iOS Simulator,id=FAKE')
QUICK=(--grace 1 --poll 0.2)

stage_in() { HOME=$1/home $1/Tools/stage "${@[2,-1]}" 2>&1 }   # <case> <stage args…> — the case's own lock

fails=0 n=0 failed_ids=()
# run_case <id> <want-exit> <checks> <hosted-run arguments…>
#   The case's facts, as variables in front of the call: PIN_LINES (what the stub prints; default $PASS) · PIN_MODE
#   (exit · wait · write · compute) · PIN_FOR (its seconds) · PIN_RC (its exit) · PIN_IGNORE_TERM · PIN_CLAIM_AS (a claim
#   the case's stage holds before the run) · PIN_BYSTANDER (a bystander named xcodebuild runs outside the run) ·
#   PIN_TERM_AFTER_START (the script is sent TERM once the stub has started) · PIN_RECLAIM (the stub hands the case's
#   claim from PIN_RECLAIM_FROM to that name mid-run) · PIN_REPORT (a crash report lands mid-run; an older one waits) ·
#   PIN_EVIDENCE_HOLDS (the evidence folder holds a run's console.log before the case)
#   The checks (words): ran · not-ran · diag-once · no-diag · bundle · files · quoted:<PASS|FAIL> · not-signalled ·
#   stopped · killed · bystander-alive · ah-untouched · released · free · held-by-other · stage-untouched · told ·
#   zero · report-1 · restarts-1 · exit-65 · evidence-kept · suites-1 · no-result · gate-said
run_case() {
  local id=$1 want=$2 checks=$3 i; shift 3
  [[ -n ${ONLY-} && " $ONLY " != *" $id "* ]] && return 0
  local C=$T/c$(( ++n ))-$id
  mkdir -p $C/Tools $C/home $C/tmp $C/products
  cp $SCRIPT $C/Tools/hosted-run; cp $SRC/stage $C/Tools/stage; cp $SRC/assert-tests-ran $C/Tools/assert-tests-ran
  print -r -- $AH_STANDIN > $C/Tools/active-host
  chmod +x $C/Tools/*
  : > $C/products/x.xctestrun; : > $C/signals; : > $C/calls
  print -r -- "${PIN_LINES-$PASS}" > $C/lines
  [[ -n ${PIN_CLAIM_AS-} ]] && stage_in $C claim --who $PIN_CLAIM_AS --reason "the pins' own" --minutes 5 > /dev/null
  [[ -f $C/home/.variorum/stage.log ]] && cp $C/home/.variorum/stage.log $C/stage.log.before
  if [[ -n ${PIN_EVIDENCE_HOLDS-} ]]; then mkdir -p $C/ev; print -r -- "an earlier run" > $C/ev/console.log; fi
  if [[ -n ${PIN_REPORT-} ]]; then
    mkdir -p $C/home/Library/Logs/DiagnosticReports
    print -r -- "an older report" > $C/home/Library/Logs/DiagnosticReports/older.ips
    touch -t 202001010000 $C/home/Library/Logs/DiagnosticReports/older.ips
  fi
  local bpid=
  if [[ -n ${PIN_BYSTANDER-} ]]; then
    env PIN_DIR=$C PIN_MODE=bystander PATH=$SHIMPATH $T/bin/xcodebuild a-bystander > /dev/null 2>&1 &
    bpid=$!; OWN+=($bpid)
    for i in {1..40}; do [[ $(ps -o comm= -p $bpid 2>/dev/null) == xcodebuild ]] && break; sleep 0.05; done
  fi
  local -a args vars
  args=("${@//@EV@/$C/ev}"); args=("${args[@]//@C@/$C}"); args=("${args[@]//@AH@/$C/Tools/active-host}")
  vars=(HOME=$C/home PATH=$SHIMPATH TMPDIR=$C/tmp PIN_DIR=$C PIN_ROOT=$$ PIN_MODE=${PIN_MODE:-exit} PIN_FOR=${PIN_FOR:-8}
        PIN_RC=${PIN_RC:-0} PIN_IGNORE_TERM=${PIN_IGNORE_TERM-} PIN_RECLAIM=${PIN_RECLAIM-} PIN_RECLAIM_FROM=${PIN_RECLAIM_FROM-}
        PIN_REPORT=${PIN_REPORT-})
  local rc dpid
  if [[ -n ${PIN_TERM_AFTER_START-} ]]; then
    ( cd $C && exec env $vars /bin/zsh $C/Tools/hosted-run "${args[@]}" ) > $C/out 2>&1 &
    dpid=$!; OWN+=($dpid)
    for i in {1..200}; do [[ -e $C/started ]] && break; sleep 0.05; done
    sleep 0.3
    own_stop $dpid
    wait $dpid; rc=$?
  else
    ( cd $C && exec env $vars /bin/zsh $C/Tools/hosted-run "${args[@]}" ) > $C/out 2>&1; rc=$?
  fi
  local out=$(<$C/out) xpid= argsline=
  [[ -f $C/xcodebuild.pid ]] && xpid=$(<$C/xcodebuild.pid)
  [[ -f $C/xcodebuild.args ]] && argsline=" $(<$C/xcodebuild.args) "
  local result= meta=
  [[ -f $C/ev/result.txt ]] && result=$(<$C/ev/result.txt)
  [[ -f $C/ev/meta.txt ]] && meta=$(<$C/ev/meta.txt)
  local ok=1 why=() e st
  [[ $rc == $want ]] || { ok=0; why+=("exit $rc, want $want") }
  (( want >= 70 && want <= 73 )) && [[ $out != *"REFUSED ($want)"* ]] && { ok=0; why+=("no 'REFUSED ($want)' line") }
  for e in ${=checks}; do
    case $e in
      ran) [[ -n $argsline ]] || { ok=0; why+=("the command never ran") } ;;
      not-ran) [[ -z $argsline ]] || { ok=0; why+=("the command ran:$argsline") } ;;
      diag-once) [[ ${#${(@M)${(z)argsline}:#-collect-test-diagnostics}} -eq 1 && $argsline == *" -collect-test-diagnostics never "* ]] \
                   || { ok=0; why+=("the command does not carry -collect-test-diagnostics never exactly once:$argsline") } ;;
      no-diag) [[ $argsline != *-collect-test-diagnostics* ]] || { ok=0; why+=("a whole run's command carries the option:$argsline") } ;;
      gate-said) [[ $result == *$'\n'"mode: targeted --gate"* && $meta == *$'\n'"mode: targeted --gate"* ]] \
                   || { ok=0; why+=("the result and the meta do not both say the gate's mode") } ;;
      bundle) [[ $argsline == *" -resultBundlePath $C/ev/result.xcresult "* ]] \
                || { ok=0; why+=("the bundle is not the evidence folder's:$argsline") } ;;
      files) [[ -f $C/ev/console.log && -f $C/ev/meta.txt && -f $C/ev/result.txt && ! -e $C/ev/result.txt.partial ]] \
               && [[ $meta == *$'\n'"start: "* && $meta == *$'\n'"end: "* ]] \
               || { ok=0; why+=("the files are not all there: $(ls $C/ev 2>/dev/null | tr '\n' ' ')") } ;;
      quoted:PASS) [[ $result == *"the run's own line: $PASS_LINE"* ]] || { ok=0; why+=("the result does not quote the run's line") } ;;
      quoted:FAIL) [[ $result == *"the run's own line: $FAIL_LINE"* ]] || { ok=0; why+=("the result does not quote the run's line") } ;;
      not-signalled) [[ -z $(<$C/signals) ]] && ! grep -q '^sample' $C/calls \
                       || { ok=0; why+=("signalled or sampled: $(tr '\n' ';' < $C/signals) $(tr '\n' ';' < $C/calls)") } ;;
      stopped) grep -qx "TERM xcodebuild $xpid" $C/signals && grep -qx "sample $xpid 5 -file $C/ev/hang-$xpid.sample" $C/calls \
                 && [[ -f $C/ev/hang-$xpid.sample && $result == *"HANG AFTER THE VERDICT"* ]] \
                 || { ok=0; why+=("the hang was not sampled, stopped and said: signals $(tr '\n' ';' < $C/signals) calls $(tr '\n' ';' < $C/calls)") } ;;
      killed) [[ $meta == *"KILL at"* ]] && ! kill -0 $xpid 2>/dev/null && [[ ! -e $C/ended ]] \
                || { ok=0; why+=("the stub that ignored TERM was not killed") } ;;
      bystander-alive) kill -0 $bpid 2>/dev/null && ! grep -q bystander $C/signals \
                         || { ok=0; why+=("the bystander (pid $bpid) was signalled: $(tr '\n' ';' < $C/signals)") } ;;
      ah-untouched) ! grep -q 'active-host' $C/signals || { ok=0; why+=("active-host itself was signalled") } ;;
      released) st=$(stage_in $C status)
                [[ $st == "STAGE FREE" && $result == *"STAGE RELEASED (was '$CLAIM')"* ]] \
                  && grep -q "RELEASED  who=$CLAIM" $C/home/.variorum/stage.log \
                  || { ok=0; why+=("the claim was not released: $st") } ;;
      free) st=$(stage_in $C status); [[ $st == "STAGE FREE" ]] || { ok=0; why+=("the stage is not free: $st") } ;;
      held-by-other) st=$(stage_in $C status)
                     [[ $st == "STAGE HELD by '$OTHER'"* ]] || { ok=0; why+=("the other's claim did not stand: $st") } ;;
      stage-untouched) cmp -s $C/stage.log.before $C/home/.variorum/stage.log \
                         || { ok=0; why+=("the stage's log changed: $(diff $C/stage.log.before $C/home/.variorum/stage.log | tr '\n' ';')") } ;;
      told) [[ $result == *"TOLD TO STOP (TERM)"* ]] && grep -qx "TERM xcodebuild $xpid" $C/signals \
              || { ok=0; why+=("the run was not stopped when the script was told to stop: $(tr '\n' ';' < $C/signals)") } ;;
      zero) [[ $result == *"ZERO EXECUTED"* ]] || { ok=0; why+=("the result does not say ZERO EXECUTED") } ;;
      report-1) [[ $meta == *"new crash reports since the start (by time, Retired/ included): 1 (stub-run.ips)"* ]] \
                  || { ok=0; why+=("the crash report was not counted by time: ${(M)${(f)meta}:#*crash reports*}") } ;;
      restarts-1) [[ $meta == *'restarts ("Restarting after unexpected exit"): 1'* ]] || { ok=0; why+=("the restart was not counted") } ;;
      exit-65) [[ $result == *"the command's exit: 65 "* ]] || { ok=0; why+=("the command's own exit is not written down") } ;;
      evidence-kept) [[ $(<$C/ev/console.log) == "an earlier run" && ! -e $C/ev/meta.txt ]] || { ok=0; why+=("the earlier run's files were touched") } ;;
      suites-1) [[ $meta == *"suites: named 1 · the log's Swift Testing suite starts 1 · its XCTest suite starts 0"* ]] \
                  || { ok=0; why+=("the suites line is not right: ${(M)${(f)meta}:#suites:*}") } ;;
      no-result) [[ ! -e $C/ev/result.txt ]] || { ok=0; why+=("a refused run wrote a result") } ;;
      *) ok=0; why+=("unknown check $e") ;;
    esac
  done
  # Leave nothing of the case running: its stub and its bystander are this harness's own processes.
  [[ -n $xpid ]] && own_stop $xpid
  [[ -n $bpid ]] && own_stop $bpid
  if (( ok )); then
    print -r -- "PASS  $id — exit $rc"
    [[ -n ${PIN_SHOW-} ]] && print -r -- ${(F)${(f)out}/#/      }
  else
    print -r -- "FAIL  $id — ${(j:; :)why} — output: ${${out//$'\n'/ | }[1,700]}"
    (( fails++ )); failed_ids+=($id)
  fi
}

all_cases() {
  # 1. Refused before anything starts: nothing runs, nothing is written, no claim is released.
  run_case no-expect 70 "not-ran no-result" --targeted --evidence @EV@ -- $TGT
  run_case expect-zero 70 "not-ran" --targeted --evidence @EV@ --expect-at-least 0 -- $TGT
  run_case no-mode 70 "not-ran" --evidence @EV@ --expect-at-least 3 -- $TGT
  run_case both-modes 70 "not-ran" --targeted --whole --evidence @EV@ --expect-at-least 3 -- $TGT
  run_case no-command 70 "not-ran" --targeted --evidence @EV@ --expect-at-least 3 --
  run_case not-xcodebuild 70 "not-ran" --targeted --evidence @EV@ --expect-at-least 3 -- swift test
  run_case no-test-action 70 "not-ran" --targeted --evidence @EV@ --expect-at-least 3 -- xcodebuild build-for-testing -only-testing:X/Y
  run_case own-bundle 70 "not-ran" --targeted --evidence @EV@ --expect-at-least 3 -- $TGT -resultBundlePath @C@/mine.xcresult
  run_case whole-diag-never 72 "not-ran no-result" --whole --evidence @EV@ --expect-at-least 3 -- $WHOLE -collect-test-diagnostics never
  run_case whole-diag-other 72 "not-ran" --whole --evidence @EV@ --expect-at-least 3 -- $WHOLE -collect-test-diagnostics on-failure
  run_case whole-names 72 "not-ran" --whole --evidence @EV@ --expect-at-least 3 -- $TGT
  run_case targeted-no-names 72 "not-ran" --targeted --evidence @EV@ --expect-at-least 3 -- $WHOLE
  run_case targeted-diag-other 72 "not-ran" --targeted --evidence @EV@ --expect-at-least 3 -- $TGT -collect-test-diagnostics on-failure
  run_case gate-whole 70 "not-ran" --whole --gate --evidence @EV@ --expect-at-least 3 -- $WHOLE
  run_case gate-diag-never 72 "not-ran" --targeted --gate --evidence @EV@ --expect-at-least 3 -- $TGT -collect-test-diagnostics never
  PIN_EVIDENCE_HOLDS=1 run_case evidence-holds-run 71 "not-ran evidence-kept" --targeted --evidence @EV@ --expect-at-least 3 -- $TGT
  run_case claim-free 73 "not-ran free" --targeted --claim $CLAIM --evidence @EV@ --expect-at-least 3 -- $TGT
  PIN_CLAIM_AS=$OTHER run_case claim-other 73 "not-ran held-by-other stage-untouched" \
    --targeted --claim $CLAIM --evidence @EV@ --expect-at-least 3 -- $TGT

  # 2. The modes: the option on a targeted run, never on a whole one; the bundle in the evidence folder; the files.
  run_case targeted-pass 0 "ran diag-once bundle files quoted:PASS not-signalled suites-1" \
    --targeted --evidence @EV@ --expect-at-least 3 $QUICK -- $TGT
  run_case targeted-never-given 0 "ran diag-once" --targeted --evidence @EV@ --expect-at-least 3 $QUICK -- $TGT -collect-test-diagnostics never
  run_case whole-pass 0 "ran no-diag bundle files quoted:PASS not-signalled" --whole --evidence @EV@ --expect-at-least 3 $QUICK -- $WHOLE
  run_case targeted-gate 0 "ran no-diag bundle files quoted:PASS gate-said suites-1" \
    --targeted --gate --evidence @EV@ --expect-at-least 3 $QUICK -- $TGT

  # 3. The verdict is the reader's, never the command's.
  PIN_LINES=$ZERO run_case zero 2 "ran zero files" --targeted --evidence @EV@ --expect-at-least 1 $QUICK -- $TGT
  PIN_LINES=$RESTART run_case restart 3 "ran restarts-1" --targeted --evidence @EV@ --expect-at-least 3 $QUICK -- $TGT
  PIN_REPORT=1 run_case crash-report 0 "ran report-1" --targeted --evidence @EV@ --expect-at-least 3 $QUICK -- $TGT

  # 4. The claim: released after a pass, a fail and being told to stop; never forced; untouched without a name.
  PIN_CLAIM_AS=$CLAIM run_case release-pass 0 "ran released files" --whole --claim $CLAIM --evidence @EV@ --expect-at-least 3 $QUICK -- $WHOLE
  PIN_CLAIM_AS=$CLAIM PIN_LINES=$FAIL PIN_RC=65 run_case release-fail 1 "ran released quoted:FAIL exit-65" \
    --whole --claim $CLAIM --evidence @EV@ --expect-at-least 3 $QUICK -- $WHOLE
  PIN_CLAIM_AS=$CLAIM PIN_LINES=$RUNNING PIN_MODE=wait PIN_TERM_AFTER_START=1 run_case release-stop 143 "ran told released files" \
    --whole --claim $CLAIM --evidence @EV@ --expect-at-least 3 $QUICK -- $WHOLE
  PIN_CLAIM_AS=$CLAIM PIN_RECLAIM=$OTHER PIN_RECLAIM_FROM=$CLAIM run_case claim-lapsed 0 "ran held-by-other" \
    --whole --claim $CLAIM --evidence @EV@ --expect-at-least 3 $QUICK -- $WHOLE
  PIN_CLAIM_AS=$OTHER run_case no-claim-untouched 0 "ran held-by-other stage-untouched" \
    --targeted --evidence @EV@ --expect-at-least 3 $QUICK -- $TGT

  # 5. The hang after the verdict: sampled, stopped, said — only the run's own xcodebuild; never a working command, never
  # one that exits by itself.
  PIN_CLAIM_AS=$CLAIM PIN_MODE=wait PIN_BYSTANDER=1 run_case hang 0 "ran stopped bystander-alive released files quoted:PASS" \
    --whole --claim $CLAIM --evidence @EV@ --expect-at-least 3 $QUICK -- $WHOLE
  PIN_MODE=wait PIN_BYSTANDER=1 run_case hang-ah 0 "ran stopped bystander-alive ah-untouched" \
    --targeted --evidence @EV@ --expect-at-least 3 $QUICK -- @AH@ -- $TGT
  PIN_MODE=wait PIN_IGNORE_TERM=1 run_case hang-kill 0 "ran killed" --whole --evidence @EV@ --expect-at-least 3 $QUICK -- $WHOLE
  PIN_MODE=wait PIN_FOR=1.5 run_case linger 0 "ran not-signalled" --whole --evidence @EV@ --expect-at-least 3 --grace 2.5 --poll 0.2 -- $WHOLE
  PIN_MODE=write PIN_FOR=2.5 run_case write 0 "ran not-signalled" --whole --evidence @EV@ --expect-at-least 3 $QUICK -- $WHOLE
  PIN_MODE=compute PIN_FOR=2.5 run_case compute 0 "ran not-signalled" --whole --evidence @EV@ --expect-at-least 3 $QUICK -- $WHOLE
  PIN_LINES=$RUNNING PIN_MODE=wait PIN_FOR=1.5 run_case no-verdict 2 "ran not-signalled" --whole --evidence @EV@ --expect-at-least 3 $QUICK -- $WHOLE

  # 6. The convention a session composes a run from names this script and keeps the option to targeted runs (VX-1315).
  if [[ -z ${ONLY-} || " $ONLY " == *" convention "* ]]; then
    local help=$($SRC/assert-tests-ran --help 2>&1)
    (( ++n ))
    if [[ $help == *"The run goes through Tools/hosted-run."* \
          && $help == *"-collect-test-diagnostics never goes on TARGETED runs only, never on a whole-target run or a"* \
          && $help == *"A merge gate's named leg (the tests the in-front road skips) takes --targeted --gate."* ]]; then
      print -r -- "PASS  convention — Tools/assert-tests-ran --help names Tools/hosted-run and the option's rule"
    else
      print -r -- "FAIL  convention — Tools/assert-tests-ran --help does not name Tools/hosted-run and the option's rule"
      (( fails++ )); failed_ids+=(convention)
    fi
  fi
}

# ── The mutants: each rule taken out of a copy, and the cases that must then fail ───────────────────────────────────
# Three words per mutant: its name, the cases that must go red, and its sed expressions (basic regular expressions,
# separated by @@). Each expression must change the copy: a line that moved makes the mutant STALE, never a pass.
MUTANTS_TABLE=(
  hang-never-stopped 'hang hang-ah'
    's/^  (( now - idle_since >= grace )) || return 1$/  return 1/'
  no-grace 'linger'
    's/^  (( now - idle_since >= grace )) || return 1$/  (( now - idle_since >= 0 )) || return 1/'
  output-is-not-work 'write'
    's/(( size != last_size || cpu - last_cpu >= CPU_TICK ))/(( cpu - last_cpu >= CPU_TICK ))/@@s/^  if (( $(file_size $LOG) != size0 )); then$/  if (( 0 )); then/'
  cpu-is-not-work 'compute'
    's/(( size != last_size || cpu - last_cpu >= CPU_TICK ))/(( size != last_size ))/'
  tree-widened 'hang hang-ah'
    's/^TREE_ROOT=$CHILD$/TREE_ROOT=${PIN_ROOT:-$CHILD}/'
  no-kill 'hang-kill'
    's/kill -KILL $pid/: kill -KILL $pid/'
  no-release 'release-pass release-fail release-stop hang'
    's/^release_claim$/: release_claim/'
  release-forced 'claim-lapsed'
    's/release --who $claim 2>&1)/release --who $claim --force 2>\&1)/'
  no-claim-check 'claim-free claim-other'
    's/^    || refuse 73 "the stage is not held as.*/    || :/'
  stop-ignored 'release-stop'
    's/^  if \[\[ -n $stop_sig ]]; then told=1; told_to_stop; break; fi$/  :/'
  whole-carries-option 'whole-diag-never whole-diag-other'
    '/^  (( has_diag )) && refuse 72 "a whole-target run never carries/d'
  targeted-lacks-option 'targeted-pass'
    '/^\[\[ $mode == targeted && $diag != never ]] && extra+=/d'
  whole-gets-option 'whole-pass'
    's/^\[\[ $mode == targeted && $diag != never ]]/[[ $diag != never ]]/'
  gate-gets-option 'targeted-gate'
    '/^(( gate )) && extra=()/d'
  gate-with-whole 'gate-whole'
    '/^(( gate )) && \[\[ $mode != targeted ]] && refuse 70/d'
  gate-carries-option 'gate-diag-never'
    '/^  (( gate && has_diag )) && refuse 72/d'
  gate-unsaid 'targeted-gate'
    's/^(( gate )) && modesaid=/(( 0 )) \&\& modesaid=/'
  expect-optional 'no-expect'
    's/^\[\[ -n $expect ]] || refuse 70 .*/[[ -n $expect ]] || expect=1/'
  verdict-from-command 'zero release-fail'
    's/^code=$arc$/code=$rc/'
  evidence-reused 'evidence-holds-run'
    '/already holds a run ($EV\/$f): give a fresh folder/d'
  bundle-not-added 'targeted-pass whole-pass'
    '/^run=(/s/ -resultBundlePath $BUNDLE//'
)

run_mutants() {
  local id cases exprs copy e prev before reds=0 total=0 applied i
  local -a want missed
  for (( i = 1; i <= $#MUTANTS_TABLE; i += 3 )); do
    id=$MUTANTS_TABLE[i]; cases=$MUTANTS_TABLE[i+1]; exprs=$MUTANTS_TABLE[i+2]
    copy=$T/mutant-$id; cp $UNDER $copy
    applied=1
    for e in "${(@s:@@:)exprs}"; do
      [[ $e == (s/*|/*) ]] || { applied=0; break }   # a substitution or an addressed command, never a sed write
      prev=$(<$copy)
      sed -i '' -e "$e" $copy 2>/dev/null || { applied=0; break }
      [[ $(<$copy) != $prev ]] || { applied=0; break }
    done
    (( total++ ))
    if (( ! applied )); then
      print -r -- "MUTANT $id — STALE: the expression '$e' no longer changes the script"
      continue
    fi
    zsh -n $copy || { print -r -- "MUTANT $id — STALE: the copy does not parse"; continue }
    before=$fails; failed_ids=()
    SCRIPT=$copy ONLY=$cases all_cases > $T/mutant-$id.out
    want=(${=cases}) missed=()
    for e in $want; do (( ${failed_ids[(Ie)$e]} )) || missed+=($e); done
    if (( $#missed )); then
      print -r -- "MUTANT $id — NOT RED: still passing ${(j:, :)missed}"
    else
      print -r -- "MUTANT $id — RED: ${(j:, :)want} failed"
      (( reds++ ))
    fi
    [[ -n ${PIN_SHOW-} ]] && print -r -- ${(F)${(f)"$(<$T/mutant-$id.out)"}/#/      }
    fails=$before
  done
  print -r -- "hosted-run mutants: $reds of $total went red (under: $UNDER)"
  (( reds == total ))
}

SCRIPT=$UNDER
if (( MUTANTS )); then
  run_mutants; mrc=$?
else
  all_cases
  mrc=0
fi
# The real stage never saw this run's claims: every stage act above ran under a case's own HOME.
if [[ -f $HOME/.variorum/stage.log ]] && grep -qE "hr-(pins|other)-$$" $HOME/.variorum/stage.log; then
  print -r -- "FAIL  the REAL stage's log names this run's claims — a stage act escaped its case's HOME"; (( fails++ ))
fi
if (( MUTANTS )); then
  (( mrc == 0 && fails == 0 ))
else
  print -r -- "hosted-run pins: $fails failing of $n (under: $UNDER)"
  (( fails == 0 ))
fi
