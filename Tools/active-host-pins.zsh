#!/bin/zsh
# Tools/active-host-pins.zsh [active-host] — the HEADLESS pins for Tools/active-host (VX-1263): every refusal is reached
# with its own exit code and the act line never runs; when every fact holds, the act runs ONCE, on the checked pid, with
# the author guard the last check before it; the wrapped command's status passes through; the request and the road's
# two suites reach the command.
#
# The script under test (default: this checkout's Tools/active-host) is COPIED into a fresh Tools folder per case,
# beside a stub WalkKit/guard.sh that logs its call and exits the case's code — the real author guard never runs.
# Everything else it runs that could touch the GUI or another process is a PATH shim, checked before any case runs:
#   ps          the process list and a process's environment are the case's (`ps -p <pid>` reads the real table)
#   ioreg       the case's console session (unlocked · locked · off the console · another user's · unreadable)
#   osascript   logs every call; answers the frontmost pid the case sets (the act moves it to the case's choice)
#   xcodebuild  the wrapped command: logs its arguments and the request, prints the case's lines before READY (by
#               default a kept activated run's own: XCTest's empty pass, Swift Testing's header, the hold's suite and
#               test starting) and the case's READY line, then stays alive until the script under test has written
#               its verdict — so every check meets a live command by construction, never by a delay — and exits the
#               case's status. Split, it writes the READY line in two parts and the second only after the script has
#               read the first (a logged tail call: the next scan). In the 91 case the stub guard ends it instead and
#               returns only once the script has marked the end — the command gone before the act, by construction
#   tail        logs each scan of the output, then runs the real tail
# Nothing here touches the GUI, the stage, a store, the real guard or a real process.
#
#   zsh Tools/active-host-pins.zsh                        # the current script: every case PASS
#   zsh Tools/active-host-pins.zsh <an older active-host>  # a script missing a refusal FAILS that case
#   PIN_SHOW=1 zsh Tools/active-host-pins.zsh              # also print what the script said in each passing case
#
# Exit 0 = every case holds; 1 = a case failed (each prints PASS/FAIL with what it saw); 2 = it could not run.
emulate -L zsh
UNDER=${1:-${0:A:h}/active-host}
UNDER=${UNDER:A}
[[ -f $UNDER ]] || { print -u2 "active-host-pins: no script at $UNDER"; exit 2 }
T=$(mktemp -d "${TMPDIR:-/tmp}/active-host-pins.XXXXXX") || { print -u2 "active-host-pins: no temp folder"; exit 2 }
trap '[[ $T == */active-host-pins.?????? ]] && rm -rf -- $T' EXIT
mkdir -p $T/bin

# ── The shims (every one reads its case from $PIN_DIR) ─────────────────────────────────────────────────────────────
print -r -- '#!/bin/zsh
case " $* " in
  *" -E "*)
    print -r -- "ps-env ${@[-1]}" >> $PIN_DIR/calls
    [[ -f $PIN_DIR/env.${@[-1]} ]] && cat $PIN_DIR/env.${@[-1]}
    exit 0 ;;
  *" -axww "*)
    print -r -- "ps-list" >> $PIN_DIR/calls
    f=$PIN_DIR/ps.before
    [[ -e $PIN_DIR/started ]] && f=$PIN_DIR/ps.during
    [[ -e $PIN_DIR/ended ]] && f=$PIN_DIR/ps.after
    [[ -f $f ]] && cat $f
    exit 0 ;;
  *) exec /bin/ps "$@" ;;
esac' > $T/bin/ps
print -r -- '#!/bin/zsh
print -r -- "ioreg" >> $PIN_DIR/calls
[[ -f $PIN_DIR/console.plist ]] || exit 1
cat $PIN_DIR/console.plist' > $T/bin/ioreg
print -r -- '#!/bin/zsh
script="$*"
if [[ $script == *"set frontmost"* ]]; then
  pid=${script#*unix id is }; pid=${pid%%[^0-9]*}
  print -r -- "osascript-act $pid" >> $PIN_DIR/calls
  print -r -- ${PIN_FRONT_AFTER:-$pid} > $PIN_DIR/front
  exit 0
fi
print -r -- "osascript-read" >> $PIN_DIR/calls
front=$(<$PIN_DIR/front)
if [[ $script == *"name"* ]]; then print -r -- "$front Terminal"; else print -r -- $front; fi' > $T/bin/osascript
print -r -- '#!/bin/zsh
print -r -- "xcodebuild" >> $PIN_DIR/calls
print -r -- "ARGS $*" > $PIN_DIR/xcodebuild.args
print -r -- "${TEST_RUNNER_VARIORUM_ACTIVE_HOST-unset}" > $PIN_DIR/xcodebuild.request
touch $PIN_DIR/started
print -r -- "Test Suite '"'"'Selected tests'"'"' started (the fake xcodebuild)"
if [[ -n ${PIN_READY-} ]]; then
  [[ -f $PIN_DIR/before ]] && cat $PIN_DIR/before
  if [[ -n ${PIN_READY_SPLIT-} ]]; then
    print -rn -- "ACTIVE-HOST|READY pid=${PIN_READY[1,2]}"
    scans=$(grep -c "^tail" $PIN_DIR/calls)
    for i in {1..200}; do (( $(grep -c "^tail" $PIN_DIR/calls) > scans )) && break; sleep 0.05; done
    print -r -- "${PIN_READY[3,-1]} — waiting up to 60 s for this app to be brought forward"
  else
    print -r -- "ACTIVE-HOST|READY pid=$PIN_READY — waiting up to 60 s for this app to be brought forward"
  fi
  v=()
  for i in {1..400}; do
    v=($TMPDIR/active-host.*/verdict(N))
    (( $#v )) && break
    [[ -e $PIN_DIR/end-now ]] && break
    sleep 0.1
  done
  (( $#v )) || [[ -e $PIN_DIR/end-now ]] || print -r -- "FAKE-XCODEBUILD: the script under test wrote no verdict in 40 s"
fi
touch $PIN_DIR/ended
exit ${PIN_RC:-0}' > $T/bin/xcodebuild
print -r -- '#!/bin/zsh
print -r -- "tail" >> $PIN_DIR/calls
exec /usr/bin/tail "$@"' > $T/bin/tail
chmod +x $T/bin/*
SHIMPATH=$T/bin:/usr/bin:/bin:/usr/sbin:/sbin
for c in ps ioreg osascript xcodebuild tail; do
  [[ $(PATH=$SHIMPATH whence -p $c) == $T/bin/$c ]] \
    || { print -u2 "active-host-pins: the $c shim does not shadow the real one — refusing to run"; exit 2 }
done

console_plist() {  # <uid> <on-console: true|false> <locked: yes|no>
  print -r -- '<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>IOConsoleUsers</key>
  <array>
    <dict>
      <key>kCGSSessionUserIDKey</key><integer>'$1'</integer>
      <key>kCGSSessionOnConsoleKey</key><'$2'/>'
  [[ $3 == yes ]] && print -r -- '      <key>CGSSessionScreenIsLocked</key><true/>'
  print -r -- '    </dict>
  </array>
</dict>
</plist>'
}

# The lines a kept activated run printed before its READY line (the activated whole run's log), and the shapes a run
# in another order would print.
ST_HEAD="Test Suite 'All tests' started at 2026-12-06 08:09:23.615.
Test Suite 'All tests' passed at 2026-12-06 08:09:23.616.
	 Executed 0 tests, with 0 failures (0 unexpected) in 0.000 (0.000) seconds
◇ Test run started.
↳ Testing Library Version: 2084
↳ Target Platform: arm64e-apple-macos14.0"
HOLD_START="◇ Suite \"The active-host road's hold — the first suite of every hosted run\" started.
◇ Test aRunAskedToBeActiveWaitsHereForTheOutsideAct() started."
OTHER_SUITE="◇ Suite \"17y (o) — the add-to-book picker's inline mint\" started.
◇ Test aNewBookIsMadeAndTheNoteJoinsItAsAMember() started.
✔ Test aNewBookIsMadeAndTheNoteJoinsItAsAMember() passed after 0.042 seconds.
✔ Suite \"17y (o) — the add-to-book picker's inline mint\" passed after 0.050 seconds."
XCTEST_CASE="Test Suite 'SomeXCTestCase' started at 2026-12-06 08:09:23.615.
Test Case '-[VariorumTests.SomeXCTestCase testSomething]' started.
Test Case '-[VariorumTests.SomeXCTestCase testSomething]' passed (0.001 seconds)."
BEFORE_REAL="$ST_HEAD
$HOLD_START"

ENV_TEST='/fake/Variorum OSLogRateLimit=64 XCTestBundlePath=/fake/VariorumTests.xctest XCTestConfigurationFilePath=/fake/run.xctestconfiguration XCTestSessionIdentifier=ABC'
ENV_APP='/fake/Variorum OSLogRateLimit=64 HOME=/fake __CFBundleIdentifier=io.lduarte.Variorum.debug'
ME_UID=$(id -u)

fails=0 n=0
# run_case <name> <want-rc> <want-act: none|once> <command…>
#   the case's facts, as variables in front of the call (each has the passing default):
#   PIN_READY=4242 (the READY pid; empty: no READY line) · PIN_READY_SPLIT (set: the line in two writes) · PIN_BEFORE
#   (the lines printed before READY; default $BEFORE_REAL) · PIN_PS_BEFORE='' · PIN_PS_DURING='4242 @EXE@' (lines;
#   @EXE@ is the case's app executable) · PIN_ENV=$ENV_TEST (pid 4242's environment; 'none': unreadable) ·
#   PIN_CONSOLE=unlocked|locked|offconsole|otheruser|unreadable · PIN_GUARD_RC=0 · PIN_FRONT_AFTER (default: the acted
#   pid) · PIN_GUARD_ENDS (set: the stub guard ends the command and returns only once the script has seen it end) ·
#   PIN_RC=0 (the command's own status) · PIN_EXPECT (extra checks: ran-command, no-command, road-suites,
#   no-road-suites, request, guard-once, guard-last) · PIN_SAYS (text the script's output must hold)
#   In the command, @XCTESTRUN@ and @DD@ are the case's products.
run_case() {
  local name=$1 want=$2 act=$3; shift 3
  local C=$T/case$((++n))
  mkdir -p $C/Tools/WalkKit $C/tmp $C/dd/Build/Products/Debug/Variorum.app/Contents/MacOS
  cp $UNDER $C/Tools/active-host
  print -r -- '#!/bin/zsh
print -r -- "guard $*" >> $PIN_DIR/calls
if [[ -n ${PIN_GUARD_ENDS-} ]]; then
  touch $PIN_DIR/end-now
  for i in {1..200}; do d=($TMPDIR/active-host.*/done(N)); (( $#d )) && break; sleep 0.05; done
fi
print -r -- "GUARD: stub, exit ${PIN_GUARD_RC:-0}"
exit ${PIN_GUARD_RC:-0}' > $C/Tools/WalkKit/guard.sh
  chmod +x $C/Tools/WalkKit/guard.sh $C/Tools/active-host
  local exe=$C/dd/Build/Products/Debug/Variorum.app/Contents/MacOS/Variorum
  print -r -- '#!/bin/sh' > $exe; chmod +x $exe
  : > $C/Variorum_Variorum_macosx27.0-arm64.xctestrun
  mv $C/Variorum_Variorum_macosx27.0-arm64.xctestrun $C/dd/Build/Products/
  print -r -- ${PIN_PS_BEFORE-} | sed "s#@EXE@#$exe#g" | grep . > $C/ps.before
  print -r -- ${PIN_PS_DURING-4242 @EXE@} | sed "s#@EXE@#$exe#g" | grep . > $C/ps.during
  [[ ${PIN_ENV-$ENV_TEST} == none ]] || print -r -- ${PIN_ENV-$ENV_TEST} > $C/env.4242
  [[ ${PIN_ENV_4243-} == '' ]] || print -r -- $PIN_ENV_4243 > $C/env.4243
  case ${PIN_CONSOLE:-unlocked} in
    unlocked) console_plist $ME_UID true no > $C/console.plist ;;
    locked) console_plist $ME_UID true yes > $C/console.plist ;;
    offconsole) console_plist $ME_UID false no > $C/console.plist ;;
    otheruser) console_plist 99999 true no > $C/console.plist ;;
    unreadable) ;;
  esac
  print -r -- "${PIN_BEFORE-$BEFORE_REAL}" > $C/before
  print -r -- 2008 > $C/front
  : > $C/calls
  local -a args
  args=("${@//@XCTESTRUN@/$C/dd/Build/Products/Variorum_Variorum_macosx27.0-arm64.xctestrun}")
  args=("${args[@]//@DD@/$C/dd}")
  args=("${args[@]//@C@/$C}")
  local out rc
  out=$(cd $C && PATH=$SHIMPATH TMPDIR=$C/tmp PIN_DIR=$C PIN_READY=${PIN_READY-4242} PIN_GUARD_RC=${PIN_GUARD_RC:-0} \
        PIN_FRONT_AFTER=${PIN_FRONT_AFTER-} PIN_RC=${PIN_RC:-0} PIN_READY_SPLIT=${PIN_READY_SPLIT-} \
        PIN_GUARD_ENDS=${PIN_GUARD_ENDS-} /bin/zsh $C/Tools/active-host "${args[@]}" 2>&1); rc=$?
  local acts=$(grep -c '^osascript-act' $C/calls)
  local ok=1 why=()
  [[ $rc == $want ]] || { ok=0; why+=("exit $rc, want $want") }
  case $act in
    none) (( acts == 0 )) || { ok=0; why+=("the act ran $acts time(s)") } ;;
    once) [[ $(grep '^osascript-act' $C/calls) == 'osascript-act 4242' ]] || { ok=0; why+=("the act ran $acts time(s), not once on 4242") } ;;
  esac
  (( want >= 80 )) && [[ $out != *"REFUSED ($want)"* ]] && { ok=0; why+=("no 'REFUSED ($want)' line") }
  [[ -n ${PIN_SAYS-} && $out != *"$PIN_SAYS"* ]] && { ok=0; why+=("the script never said '$PIN_SAYS'") }
  local e
  for e in ${=PIN_EXPECT-}; do
    case $e in
      ran-command) grep -qx xcodebuild $C/calls || { ok=0; why+=("the command never ran") } ;;
      no-command) grep -qx xcodebuild $C/calls && { ok=0; why+=("the command ran") } ;;
      road-suites) [[ $(<$C/xcodebuild.args) == *" -only-testing:VariorumTests/ActiveHostHoldTests"* \
                      && $(<$C/xcodebuild.args) == *" -only-testing:VariorumTests/ActiveHostCloseTests"* ]] \
                     || { ok=0; why+=("the road's suites were not added: $(<$C/xcodebuild.args)") } ;;
      no-road-suites) [[ $(<$C/xcodebuild.args) != *ActiveHost* ]] || { ok=0; why+=("suites added to a whole-target run") } ;;
      request) [[ $(<$C/xcodebuild.request) == 1 ]] || { ok=0; why+=("the request did not reach the command") } ;;
      guard-once) (( $(grep -c '^guard --author$' $C/calls) == 1 )) || { ok=0; why+=("the guard ran $(grep -c '^guard' $C/calls) time(s), not once with --author") } ;;
      guard-last) [[ $(grep -v '^osascript-read$' $C/calls | grep -A1 '^guard' | tail -1) == 'osascript-act 4242' ]] \
                    || { ok=0; why+=("the guard was not the last check before the act: $(tr '\n' ',' < $C/calls)") } ;;
    esac
  done
  if (( ok )); then print -r -- "PASS  $name (exit $rc, acts $acts)"
    [[ -n ${PIN_SHOW-} ]] && print -r -- ${(F)${(f)out}/#/      }
  else print -r -- "FAIL  $name — ${(j:; :)why} — calls: $(tr '\n' ',' < $C/calls) — output: ${${out//$'\n'/ | }[1,600]}"; (( fails++ )); fi
}

XC=(xcodebuild test-without-building -xctestrun @XCTESTRUN@ -destination platform=macOS)
ONLY=(-only-testing:VariorumTests/TakesFindBoardTests)

# 1. Every fact holds: the act runs once on the checked pid, the guard last before it; the command's status passes through.
PIN_EXPECT="ran-command road-suites request guard-once guard-last" \
  run_case "every fact holds → the act, once, on pid 4242; the command's 0 passes through" 0 once $XC $ONLY
PIN_RC=65 PIN_EXPECT="ran-command guard-last" \
  run_case "every fact holds, the command fails → its 65 passes through" 65 once $XC $ONLY
PIN_EXPECT="no-road-suites request" \
  run_case "a whole-target command (no -only-testing) → nothing added to it" 0 once $XC
PIN_EXPECT="road-suites" \
  run_case "the app found by -derivedDataPath" 0 once xcodebuild test -scheme Variorum -destination platform=macOS -derivedDataPath @DD@ $ONLY
PIN_EXPECT="road-suites" \
  run_case "the app named by --app" 0 once --app @DD@/Build/Products/Debug/Variorum.app -- xcodebuild test-without-building -xctestrun @C@/elsewhere.xctestrun $ONLY

# 2. The refusals at the act: each its own code, the act never runs.
PIN_PS_DURING='' run_case "81: no process runs the app's executable" 81 none $XC $ONLY
PIN_PS_DURING=$'4242 @EXE@\n4243 @EXE@' PIN_ENV_4243=$ENV_TEST \
  run_case "82: two processes run the app's executable" 82 none $XC $ONLY
PIN_PS_DURING=$'4242 /elsewhere/Build/Products/Debug/Variorum.app/Contents/MacOS/Variorum' \
  run_case "81: a Variorum at another path is not the run's" 81 none $XC $ONLY
PIN_READY=9999 run_case "88: the READY pid is not the process at the path" 88 none $XC $ONLY
PIN_READY=abc run_case "88: the READY line names no pid" 88 none $XC $ONLY
PIN_READY=4242x run_case "88: the READY line's pid runs into other text" 88 none $XC $ONLY
PIN_READY_SPLIT=1 PIN_EXPECT=guard-last \
  run_case "a READY line read mid-write (pid=42…) waits for the rest → the act, once, on pid 4242" 0 once $XC $ONLY
PIN_ENV=$ENV_APP PIN_EXPECT=ran-command \
  run_case "84: the process at the path is no test run (the dev-store Debug app's environment)" 84 none $XC $ONLY
PIN_ENV=none run_case "84: the process's environment cannot be read" 84 none $XC $ONLY
PIN_CONSOLE=locked run_case "85: the screen is locked" 85 none $XC $ONLY
PIN_CONSOLE=offconsole run_case "85: the session is not on the console" 85 none $XC $ONLY
PIN_CONSOLE=otheruser run_case "85: the console is another user's" 85 none $XC $ONLY
PIN_CONSOLE=unreadable run_case "85: the session cannot be read" 85 none $XC $ONLY
PIN_GUARD_RC=3 PIN_EXPECT=guard-once run_case "86: the guard says her app is running (3) — never retried" 86 none $XC $ONLY
PIN_GUARD_RC=4 PIN_EXPECT=guard-once run_case "86: the guard says someone is at the machine (4) — never retried" 86 none $XC $ONLY
PIN_FRONT_AFTER=2008 run_case "87: after the act another pid is frontmost" 87 once $XC $ONLY
PIN_GUARD_ENDS=1 PIN_EXPECT="ran-command guard-once" PIN_SAYS="the command ended before the act" \
  run_case "91: the command ended while the checks ran (during the guard) → no act" 91 none $XC $ONLY
PIN_READY= PIN_EXPECT=ran-command run_case "89: the command ends and no READY line came" 89 none $XC $ONLY
# The hold first, read off the run's own lines before READY.
PIN_BEFORE="$ST_HEAD
$OTHER_SUITE
$HOLD_START" PIN_EXPECT=ran-command PIN_SAYS="the hold was not the run's first" \
  run_case "90: another suite started before the hold's READY line" 90 none $XC $ONLY
PIN_BEFORE="$ST_HEAD
$HOLD_START
${OTHER_SUITE%%$'\n'*}" PIN_EXPECT=ran-command PIN_SAYS="2 suites started before the hold's READY line" \
  run_case "90: another suite started beside the hold, before its READY line" 90 none $XC $ONLY
PIN_BEFORE="$XCTEST_CASE
$ST_HEAD
$HOLD_START" PIN_EXPECT=ran-command PIN_SAYS="an XCTest case started before the hold's READY line" \
  run_case "90: an XCTest case started before the hold's READY line" 90 none $XC $ONLY
PIN_BEFORE="Test Suite 'All tests' started at 2026-12-06 08:09:23.615." PIN_EXPECT=ran-command \
  PIN_SAYS="whether the hold ran first cannot be read" \
  run_case "90: no suite start line before the READY line — the order cannot be read" 90 none $XC $ONLY

# 3. The refusals before the command starts: nothing runs at all.
PIN_PS_BEFORE='4242 @EXE@' PIN_EXPECT=no-command \
  run_case "82: a process already runs the app's executable" 82 none $XC $ONLY
PIN_EXPECT=no-command \
  run_case "83: an --app under /Applications" 83 none --app /Applications/Build/Products/Debug/Variorum.app xcodebuild test $ONLY
PIN_EXPECT=no-command \
  run_case "83: an --app under ~/Applications" 83 none --app $HOME/Applications/Build/Products/Debug/Variorum.app xcodebuild test $ONLY
mkdir -p $T/linked/Build/Products/Debug && ln -s /Applications $T/linked/Build/Products/Debug/Variorum.app
PIN_EXPECT=no-command \
  run_case "83: an app path that is a symlink into /Applications" 83 none --app $T/linked/Build/Products/Debug/Variorum.app xcodebuild test $ONLY
PIN_EXPECT=no-command run_case "80: no command" 80 none
PIN_EXPECT=no-command run_case "80: the command is not xcodebuild" 80 none swift test
PIN_EXPECT=no-command run_case "80: xcodebuild runs no tests" 80 none xcodebuild build -xctestrun @XCTESTRUN@
PIN_EXPECT=no-command run_case "80: nothing says where the app lives" 80 none xcodebuild test -scheme Variorum $ONLY
PIN_EXPECT=no-command run_case "80: the app path is not a Build/Products/Debug Variorum.app" 80 none --app @C@/Variorum.app xcodebuild test $ONLY
PIN_EXPECT=no-command run_case "80: no executable at the app path" 80 none --app @C@/none/Build/Products/Debug/Variorum.app xcodebuild test $ONLY
PIN_EXPECT=no-command run_case "80: the hold skipped" 80 none $XC $ONLY -skip-testing:VariorumTests/ActiveHostHoldTests
PIN_EXPECT=no-command run_case "80: the close skipped" 80 none $XC -skip-testing VariorumTests/ActiveHostCloseTests
# Parallel testing would run suites beside the hold: refused before anything starts, every flag; NO is the serial road.
PIN_EXPECT=no-command PIN_SAYS="the road runs serial" \
  run_case "80: -parallel-testing-enabled YES" 80 none $XC $ONLY -parallel-testing-enabled YES
PIN_EXPECT=no-command PIN_SAYS="the road runs serial" \
  run_case "80: -parallel-testing-worker-count 2" 80 none $XC -parallel-testing-worker-count 2 $ONLY
PIN_EXPECT=no-command PIN_SAYS="the road runs serial" \
  run_case "80: -maximum-parallel-testing-workers 4" 80 none $XC $ONLY -maximum-parallel-testing-workers 4
PIN_EXPECT="ran-command road-suites" \
  run_case "-parallel-testing-enabled NO (serial) → the act, once" 0 once $XC $ONLY -parallel-testing-enabled NO
# A selector naming the whole target would shrink the run to the road's two suites (or skip the hold): refused, every form.
PIN_EXPECT=no-command PIN_SAYS="drop it" \
  run_case "80: -only-testing:VariorumTests alone (the whole target)" 80 none $XC -only-testing:VariorumTests
PIN_EXPECT=no-command PIN_SAYS="drop it" \
  run_case "80: -only-testing VariorumTests, the two-word form" 80 none $XC -only-testing VariorumTests
PIN_EXPECT=no-command PIN_SAYS="drop it" \
  run_case "80: the whole target beside a suite" 80 none $XC $ONLY -only-testing:VariorumTests
PIN_EXPECT=no-command PIN_SAYS="drop it" \
  run_case "80: the whole target with a trailing slash" 80 none $XC -only-testing:VariorumTests/
PIN_EXPECT=no-command PIN_SAYS="skips the whole VariorumTests target" \
  run_case "80: -skip-testing:VariorumTests alone" 80 none $XC -skip-testing:VariorumTests
PIN_EXPECT=no-command PIN_SAYS="skips the whole VariorumTests target" \
  run_case "80: -skip-testing VariorumTests beside a suite" 80 none $XC $ONLY -skip-testing VariorumTests

print -r -- "active-host pins: $fails failing of $n (under: $UNDER)"
(( fails == 0 ))
