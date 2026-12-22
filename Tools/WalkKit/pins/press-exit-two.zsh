#!/bin/zsh
# Tools/WalkKit/pins/press-exit-two.zsh [--walk <first-run-walk.sh>] [--castle <castle-walk-lib.zsh>] — the HEADLESS pin
# for the walk kit's two press helpers and vis-ax's exits (Tools/VisualWalk/helpers/vis-ax.swift: 0 pressed · 1 no
# control carries the label · 2 the control found and pressed, the call answering an error — which a press that landed
# answers too, Tools/WalkKit/README.md). Each helper must STOP by name on 1, GO ON on 2 (logged as answered with an
# error), and stop naming vis-ax's exit on anything else.
#
# The helpers under test are the files' own text: first-run-walk.sh's `press` is cut out of the script (it lives past
# the script's guards and cannot be reached by running it), castle-walk-lib.zsh is sourced whole, as its walk session
# sources it. vis-ax is a stub in a temporary folder that logs its arguments and exits as the case says; the author
# check, the activation, osascript, cliclick and sleep are functions that only log. Nothing here touches the GUI, the
# stage, a store or production.
#
#   zsh Tools/WalkKit/pins/press-exit-two.zsh                                   # the current helpers: every case PASS
#   git show <pre-fix>:Tools/WalkKit/first-run-walk.sh > $T/old-walk.sh         # RED ON OLD: the exit-2 and the
#   git show <pre-fix>:Tools/WalkKit/castle-walk-lib.zsh > $T/old-lib.zsh       # other-exit cases FAIL
#   zsh Tools/WalkKit/pins/press-exit-two.zsh --walk $T/old-walk.sh --castle $T/old-lib.zsh
#
# Exit 0 = every case holds; 1 = a case failed (each prints PASS/FAIL with what it saw); 2 = it could not run.
emulate -L zsh
WK=${0:A:h:h}
WALK=$WK/first-run-walk.sh
CASTLE=$WK/castle-walk-lib.zsh
while (( $# )); do
  case $1 in
    --walk) WALK=${2:A}; shift ;;
    --castle) CASTLE=${2:A}; shift ;;
    *) print -u2 "press-exit-two: unknown argument $1"; exit 2 ;;
  esac
  shift
done
[[ -f $WALK && -f $CASTLE ]] || { print -u2 "press-exit-two: no helper at $WALK or $CASTLE"; exit 2 }
T=$(mktemp -d)
trap 'rm -rf $T' EXIT
mkdir -p $T/bin $T/home $T/ev $T/repo
print -r -- '#!/bin/zsh
print -r -- "vis-ax $*" >> $PIN_LOG
(( STUB_AX_RC == 1 )) || print -r -- "10 20 80 24 AXButton"
exit $STUB_AX_RC' > $T/bin/vis-ax
chmod +x $T/bin/vis-ax

PRESS=$(awk '/^press\(\) \{/ { f = 1 } f { print } f && /^\}$/ { exit }' $WALK)
[[ $PRESS == "press() {"*"}" ]] || { print -u2 "press-exit-two: no press() in $WALK"; exit 2 }

fails=0 n=0
check() {  # <case> <zsh condition over $log>
  (( ++n ))
  if eval "$2"; then print -r -- "PASS  $1"
  else print -r -- "FAIL  $1 — ${log//$'\n'/ | }"; (( ++fails )); fi
}

# first-run-walk.sh's press: stop() ends the walk (exit 4), as the script's own does.
walk_press() {  # <vis-ax exit> → $log
  : > $T/log
  ( export PIN_LOG=$T/log STUB_AX_RC=$1
    BIN=$T/bin PID=4242 GAP=0 STEP=P0
    author() { print -r -- "author" >> $PIN_LOG }
    activate() { print -r -- "activate" >> $PIN_LOG }
    log() { print -r -- "LOG $*" >> $PIN_LOG }
    stop() { print -r -- "STOP $*" >> $PIN_LOG; exit 4 }
    osascript() { print -r -- "osascript $*" >> $PIN_LOG; return 99 }
    cliclick() { print -r -- "cliclick $*" >> $PIN_LOG; return 99 }
    sleep() { : }
    eval "$PRESS"
    press "Sign In" AXButton
    print -r -- "WENT ON" >> $PIN_LOG ) >/dev/null 2>&1
  print -r -- "status $?" >> $T/log
  log=$(<$T/log)
}
# castle-walk-lib.zsh's wk_press, the lib sourced under a throwaway HOME, repo and evidence folder; wk_stop returns 1.
castle_press() {  # <vis-ax exit> → $log (the walk log appended)
  : > $T/log; rm -f $T/ev/walk.log
  ( export PIN_LOG=$T/log STUB_AX_RC=$1 HOME=$T/home WK_REPO=$T/repo WK_EV=$T/ev
    source $CASTLE
    WK_BIN=$T/bin WK_PID=4242 WK_GAP=0 WK_LEG=L0
    wk_author() { print -r -- "author" >> $PIN_LOG }
    wk_activate() { print -r -- "activate" >> $PIN_LOG }
    osascript() { print -r -- "osascript $*" >> $PIN_LOG; return 99 }
    cliclick() { print -r -- "cliclick $*" >> $PIN_LOG; return 99 }
    sleep() { : }
    wk_press "Sign In" AXButton
    print -r -- "RETURNED $?" >> $PIN_LOG ) >/dev/null 2>&1
  [[ -f $T/ev/walk.log ]] && sed 's/^/WALKLOG /' $T/ev/walk.log >> $T/log
  log=$(<$T/log)
}

walk_press 0
check "first-run-walk press, vis-ax 0 → pressed, the walk goes on" \
  '[[ $log == *"vis-ax 4242 Sign In AXButton press"* && $log == *"LOG pressed '\''Sign In'\''"* && $log == *"WENT ON"* && $log != *STOP* ]]'
walk_press 2
check "first-run-walk press, vis-ax 2 (a landed press answering an error) → logged, the walk GOES ON" \
  '[[ $log == *"LOG pressed '\''Sign In'\'' — the press call answered an error (vis-ax exit 2)"* && $log == *"WENT ON"* && $log != *STOP* ]]'
walk_press 1
check "first-run-walk press, vis-ax 1 (no such control) → STOPS by name" \
  '[[ $log == *"STOP no control labelled '\''Sign In'\'' on screen"* && $log != *"WENT ON"* && $log == *"status 4"* ]]'
walk_press 133
check "first-run-walk press, vis-ax 133 (vis-ax itself failed) → STOPS naming the exit" \
  '[[ $log == *"STOP vis-ax failed pressing '\''Sign In'\'' (exit 133)"* && $log != *"WENT ON"* ]]'
walk_press 2
check "first-run-walk press: the author check and the activation come before vis-ax, and nothing posts an event" \
  '[[ ${${(f)log}[1]} == author && ${${(f)log}[2]} == activate && ${${(f)log}[3]} == "vis-ax "* && $log != *osascript* && $log != *cliclick* ]]'

castle_press 0
check "castle-walk-lib wk_press, vis-ax 0 → pressed, returns 0" \
  '[[ $log == *"RETURNED 0"* && $log == *"WALKLOG "*"pressed '\''Sign In'\''"* && $log != *STOP* ]]'
castle_press 2
check "castle-walk-lib wk_press, vis-ax 2 (a landed press answering an error) → logged, returns 0" \
  '[[ $log == *"RETURNED 0"* && $log == *"pressed '\''Sign In'\'' — the press call answered an error (vis-ax exit 2)"* && $log != *STOP* ]]'
castle_press 1
check "castle-walk-lib wk_press, vis-ax 1 (no such control) → STOP by name, returns 1" \
  '[[ $log == *"RETURNED 1"* && $log == *"STOP: no control labelled '\''Sign In'\'' on screen"* ]]'
castle_press 133
check "castle-walk-lib wk_press, vis-ax 133 (vis-ax itself failed) → STOP naming the exit, returns 1" \
  '[[ $log == *"RETURNED 1"* && $log == *"STOP: vis-ax failed pressing '\''Sign In'\'' (exit 133)"* ]]'

print -r -- "press-exit-two: $fails failing of $n (under: $WALK · $CASTLE)"
(( fails == 0 ))
