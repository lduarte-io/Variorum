#!/bin/zsh
# comment-only-pins.zsh — the headless pins of Tools/comment-only. Every case builds a throwaway git repository in a
# temporary folder (its own identity, no hooks, no remote), commits a base and a tip, and runs the script there; nothing
# outside the temporary folder is read or written but the script under test.
#
#   zsh Tools/comment-only-pins.zsh                    # every expectation against Tools/comment-only — each PASS
#   zsh Tools/comment-only-pins.zsh --under <file>     # the expectations against another copy of the script
#   zsh Tools/comment-only-pins.zsh --mutants          # each rule taken out of a copy turns its expectations red
#
# A mutant is the script with exact texts replaced (each must occur exactly once, or the mutant reports STALE — never
# a pass); the cases holding its expectations run against the copy, and every expectation it names must FAIL. Exit 0 =
# every expectation holds (with --mutants: every mutant went red); 1 = otherwise; 2 = it could not run.
emulate -L zsh
ME=${0:A}
UNDER=${ME:h}/comment-only
MODE=cases
while (( $# )); do
  case $1 in
    --under) UNDER=${2:A}; shift ;;
    --mutants) MODE=mutants ;;
    *) print -u2 "comment-only-pins: unknown argument $1"; exit 2 ;;
  esac
  shift
done
[[ -f $UNDER ]] || { print -u2 "comment-only-pins: no script at $UNDER"; exit 2 }
T=$(mktemp -d)
trap 'rm -rf $T' EXIT

# --- the repository builders ------------------------------------------------------------------------------------------
repo() {  # <dir> — a fresh repository with the pin's own identity and no hooks
  rm -rf $1; mkdir -p $1
  git -C $1 init -q -b main
  git -C $1 config user.name pin; git -C $1 config user.email pin@example.invalid
  git -C $1 config core.hooksPath /dev/null; git -C $1 config commit.gpgsign false
}
put() {  # <dir> <path> <text> — the file holds exactly <text>
  mkdir -p ${1}/${2:h}; print -rn -- "$3" > $1/$2
}
snap() {  # <dir> <message> → the commit's SHA (the throwaway repository's whole state)
  git -C $1 add . && git -C $1 commit -q -m "$2" && git -C $1 rev-parse HEAD
}
run() {  # <dir> <args…> — the script under test, run there; sets OUT and RC
  OUT=$(cd $1 && python3 -I $SCRIPT "${@[2,-1]}" 2>&1); RC=$?
}
expect() {  # <id> <what it pins> <want exit> <zsh condition over $OUT>
  if (( RC == $3 )) && eval "$4"; then print -r -- "PASS $1 — $2"
  else print -r -- "FAIL $1 — $2 — exit $RC (want $3): ${OUT//$'\n'/ | }"; fi
}

# The base the Swift cases edit: code, comments of every kind, literals that look like comments, both regex forms, a
# division and a /= beside trailing comments.
BASE_SWIFT='import Foundation

/// A doc comment.
struct Thing {
    /* a block comment /* with a nested one */ and its tail */
    let s = "// not a comment"
    let raw = #"/* nor this */"#
    let r = /\/*/
    let e = #/ //x /#
    var x = 1 // trailing
    func f() -> Int {
        x /= 2 // halve
        let h = x/2 // half
        return h
    }
}
'

# --- the cases --------------------------------------------------------------------------------------------------------
case_comment_only() {
  local d=$T/comment-only b t; repo $d
  put $d A/Thing.swift "$BASE_SWIFT"; put $d A/Other.swift $'let y = 2\n'; b=$(snap $d base)
  put $d A/Thing.swift '// A header comment, added.
// Two lines of it.
import Foundation

/// A doc comment, edited.
/// Two lines now.
struct Thing {
    /* a block comment /* with a nested one */ and its tail, edited */
    let s = "// not a comment"
    let raw = #"/* nor this */"#
    let r = /\/*/
    // a new line comment
    let e = #/ //x /#
    var x = 1 // trailing, edited
    func f() -> Int {
        x /= 2 // halve it
        let h = x/2 /* half */
        return h
    }
}
// A footer comment.
'
  t=$(snap $d tip)
  run $d --base $b --tip $t A
  expect yes "a comment-only change (header, doc, block, a nested comment's tail, line, footer; beside /= and a division) → YES" 0 \
    '[[ $OUT == *"SAME        A/Thing.swift"* && $OUT == *"comment-only: YES — 1 changed Swift file"* ]]'
}
case_string() {
  local d=$T/string b t; repo $d
  put $d A/Thing.swift "$BASE_SWIFT"; b=$(snap $d base)
  put $d A/Thing.swift "${BASE_SWIFT/not a comment/NOT a comment}"; t=$(snap $d tip)
  run $d --base $b --tip $t A
  expect string "a changed string literal that looks like a line comment → NO, the file named DIFFERS" 1 \
    '[[ $OUT == *"DIFFERS     A/Thing.swift"* && $OUT == *"comment-only: NO"*"A/Thing.swift"* ]]'
}
case_raw_string() {
  local d=$T/raw b t; repo $d
  put $d A/Thing.swift "$BASE_SWIFT"; b=$(snap $d base)
  put $d A/Thing.swift "${BASE_SWIFT/nor this/nor THIS}"; t=$(snap $d tip)
  run $d --base $b --tip $t A
  expect raw "a changed raw string literal that looks like a block comment → NO, DIFFERS" 1 '[[ $OUT == *"DIFFERS     A/Thing.swift"* ]]'
}
case_code() {
  local d=$T/code b t; repo $d
  put $d A/Thing.swift "$BASE_SWIFT"; b=$(snap $d base)
  put $d A/Thing.swift "${BASE_SWIFT/var x = 1/var x = 3}"; t=$(snap $d tip)
  run $d --base $b --tip $t A
  expect code "a changed line of code → NO, DIFFERS" 1 '[[ $OUT == *"DIFFERS     A/Thing.swift"* && $OUT == *"comment-only: NO"* ]]'
}
case_nested_edge() {
  local d=$T/nested b t; repo $d
  put $d A/N.swift $'/* a /* b */ c */ let x = 1 /* z */\n'; b=$(snap $d base)
  put $d A/N.swift $'/* a /* b */ c let x = 1 */ /* z */\n'; t=$(snap $d tip)
  run $d --base $b --tip $t A
  expect nested-edge "code moved inside a nested comment's outer edge → NO, DIFFERS" 1 '[[ $OUT == *"DIFFERS     A/N.swift"* ]]'
}
case_added() {
  local d=$T/added b t; repo $d
  put $d A/Thing.swift "$BASE_SWIFT"; b=$(snap $d base)
  put $d A/New.swift $'// only a comment\n'; t=$(snap $d tip)
  run $d --base $b --tip $t A
  expect added "an added file, even one holding only a comment → NO, ADDED" 1 \
    '[[ $OUT == *"ADDED       A/New.swift"* && $OUT == *"comment-only: NO — 1 of 1"* ]]'
}
case_deleted() {
  local d=$T/deleted b t; repo $d
  put $d A/Thing.swift "$BASE_SWIFT"; put $d A/Gone.swift $'// gone\n'; b=$(snap $d base)
  rm $d/A/Gone.swift; t=$(snap $d tip)
  run $d --base $b --tip $t A
  expect deleted "a deleted file → NO, DELETED" 1 '[[ $OUT == *"DELETED     A/Gone.swift"* ]]'
}
case_not_swift() {
  local d=$T/notswift b t; repo $d
  put $d A/Thing.swift "$BASE_SWIFT"; put $d A/data.json '{"a": 1}'; b=$(snap $d base)
  put $d A/data.json '{"a": 2}'; t=$(snap $d tip)
  run $d --base $b --tip $t A
  expect not-swift "a changed file that is not Swift → NO, NOT SWIFT" 1 '[[ $OUT == *"NOT SWIFT   A/data.json"* ]]'
}
# Read as a comment, the "/*" a bare regex holds after its escaped slash would open a block comment that runs to the
# "*/" two lines down — hiding the code change between.
REGEX_BASE=$'let r = /\\/*/\nlet x = 1\n// done */\n'
REGEX_TIP=$'let r = /\\/*/\nlet x = 2\n// done */\n'
case_bare_regex() {
  local d=$T/bare b t; repo $d
  put $d A/R.swift $REGEX_BASE; b=$(snap $d base)
  put $d A/R.swift $REGEX_TIP; t=$(snap $d tip)
  run $d --base $b --tip $t A
  expect bare-regex "a code change after a bare regex holding \\/* → NO, DIFFERS" 1 '[[ $OUT == *"DIFFERS     A/R.swift"* ]]'
  expect bare-regex-never-yes "… and never YES" 1 '[[ $OUT != *"comment-only: YES"* ]]'
}
case_extended_regex() {
  local d=$T/extended b t; repo $d
  put $d A/E.swift $'let e = #/ //x /#; let x = 1\n'; b=$(snap $d base)
  put $d A/E.swift $'let e = #/ //x /#; let x = 2\n'; t=$(snap $d tip)
  run $d --base $b --tip $t A
  expect extended-regex "a code change after an extended regex holding // → NO, DIFFERS" 1 '[[ $OUT == *"DIFFERS     A/E.swift"* ]]'
}
case_newline() {
  local d=$T/newline b t; repo $d
  put $d A/J.swift $'let a = f\n(1)\n'; b=$(snap $d base)
  put $d A/J.swift $'let a = f (1)\n'; t=$(snap $d tip)
  run $d --base $b --tip $t A
  expect newline "two lines joined, no token changed (a newline ends a statement to Swift) → NO, DIFFERS" 1 \
    '[[ $OUT == *"DIFFERS     A/J.swift"* ]]'
}
case_interpolation_comment() {
  local d=$T/interp b t; repo $d
  put $d A/I.swift $'let s = "\\(a /* x */ + b)"\n'; b=$(snap $d base)
  put $d A/I.swift $'let s = "\\(a /* y */ + b)"\n'; t=$(snap $d tip)
  run $d --base $b --tip $t A
  expect interpolation "a comment inside an interpolation → NO, UNREADABLE" 1 \
    '[[ $OUT == *"UNREADABLE  A/I.swift — a comment inside an interpolation"* ]]'
}
case_raw_identifier() {  # a raw identifier (`…`) may hold "//" or "/*": it is code, never a comment's opening
  local d=$T/rawident b t; repo $d
  put $d A/R.swift $'@Test func `a // b`() { x() }\n'
  put $d A/S.swift $'@Test func `a /* b`() { x() }\n@Test func `c */ d`() { w() }\n'; b=$(snap $d base)
  put $d A/R.swift $'@Test func `a // b`() { y(); z() }\n'
  put $d A/S.swift $'@Test func `a /* b`() { y(); z() }\n@Test func `c */ d`() { w() }\n'; t=$(snap $d tip)
  run $d --base $b --tip $t A/R.swift
  expect raw-ident-line "code changed after a raw identifier holding // → NO, DIFFERS" 1 \
    '[[ $OUT == *"DIFFERS     A/R.swift"* && $OUT == *"comment-only: NO"* ]]'
  run $d --base $b --tip $t A/S.swift
  expect raw-ident-block "code changed between raw identifiers holding /* and */ → NO, DIFFERS" 1 \
    '[[ $OUT == *"DIFFERS     A/S.swift"* && $OUT == *"comment-only: NO"* ]]'
}
case_default_base() {
  local d=$T/default b t; repo $d
  put $d A/Thing.swift "$BASE_SWIFT"; b=$(snap $d base)
  git -C $d update-ref refs/remotes/origin/main $b
  put $d A/Thing.swift "${BASE_SWIFT/A doc comment./A doc comment, edited.}"; t=$(snap $d tip)
  run $d A
  expect default-base "no --base: the merge-base of origin/main and HEAD, named → YES" 0 \
    '[[ $OUT == *"base ${b[1,12]} (the merge-base of origin/main and the tip)"* && $OUT == *"comment-only: YES"* ]]'
}
case_usage() {
  local d=$T/usage b t; repo $d
  put $d A/Thing.swift "$BASE_SWIFT"; put $d B/x.swift $'let x = 1\n'; b=$(snap $d base)
  put $d B/x.swift $'let x = 2\n'; t=$(snap $d tip)
  run $d --base $b --tip $t A
  expect unchanged "nothing changed under the paths → YES, said so" 0 '[[ $OUT == *"comment-only: YES — no file changed under the paths"* ]]'
  run $d --base $b --tip $t Nowhere
  expect missing-path "a path naming nothing at either end → USAGE (2)" 2 '[[ $OUT == *"names nothing at the base or at the tip"* ]]'
  run $d --base $b --tip $t
  expect no-path "no path → USAGE (2)" 2 '[[ $OUT == *"name at least one path"* ]]'
  run $d --base nosuchrev --tip $t A
  expect bad-rev "a revision that does not resolve → USAGE (2)" 2 '[[ $OUT == *"does not resolve"* ]]'
  run $d --tip $t A
  expect no-origin "no origin/main and no --base → USAGE (2)" 2 '[[ $OUT == *"no origin/main here"* ]]'
  run $d --base $b --tip $t --bogus A
  expect bad-option "an unknown option → USAGE (2)" 2 '[[ $OUT == *"unknown option --bogus"* ]]'
  OUT=$(cd $d && $SCRIPT --help 2>&1); RC=$?
  expect help "--help, the script run by its own first line, prints the rule" 0 '[[ $OUT == *"COMMENT-ONLY means"* ]]'
}

CASES=(case_comment_only case_string case_raw_string case_code case_nested_edge case_added case_deleted case_not_swift
       case_bare_regex case_extended_regex case_newline case_interpolation_comment case_raw_identifier case_default_base
       case_usage)

if [[ $MODE == cases ]]; then
  SCRIPT=$UNDER
  out=$(for c in $CASES; do $c; done)
  print -r -- "$out"
  fails=${#${(M)${(f)out}:#FAIL *}} n=${#${(M)${(f)out}:#(PASS|FAIL) *}}
  print -r -- "comment-only pins: $fails failing of $n (under: $UNDER)"
  (( fails == 0 && n > 0 ))
  exit
fi

# --- the mutants: <name> <the case functions to run> <the ids that must FAIL> <n> then n pairs <old text> <new text> ---
mutate() {  # <src> <dst> <old> <new> [<old> <new> …] — each old text replaced where it occurs exactly once, else STALE
  python3 -I -c 'import sys
src, dst, pairs = sys.argv[1], sys.argv[2], sys.argv[3:]
s = open(src, encoding="utf-8").read()
for old, new in zip(pairs[0::2], pairs[1::2]):
    if s.count(old) != 1: sys.exit(3)
    s = s.replace(old, new)
open(dst, "w", encoding="utf-8").write(s)' "$@" && chmod +x $2
}
BARE_OLD=$'        if src[i] == "/":\n            return bare_regex_end(i)'
BARE_NEW=$'        if False:\n            return bare_regex_end(i)'
BELT_OLD=$'            if i > 0 and src[i - 1] == "\\\\":\n'
BELT_NEW=$'            if False:\n'
typeset -a M
M+=(strings-unread 'case_string case_raw_string' 'string raw' 1 $'        if src[i] in \'#"\':' $'        if False:')
M+=(nesting-unread case_comment_only yes 1 $'                depth += 1\n                j += 2\n' $'                j += 2\n')
M+=(greedy-block-comment case_nested_edge nested-edge 1 $'        depth, j = 1, i + 2\n' $'        return src.rfind("*/") + 2\n')
M+=(bare-regex-unread case_bare_regex bare-regex 1 "$BARE_OLD" "$BARE_NEW")
M+=(bare-regex-and-belt-unread case_bare_regex 'bare-regex bare-regex-never-yes' 2 "$BARE_OLD" "$BARE_NEW" "$BELT_OLD" "$BELT_NEW")
M+=(extended-regex-unread case_extended_regex extended-regex 1 $'            end = extended_regex_end(i)\n' $'            end = None\n')
M+=(newline-as-space case_newline newline 1 $'lambda m: "\\n" if "\\n" in m.group() else " "' $'lambda m: " "')
M+=(leading-whitespace-kept case_comment_only yes 1 $'        squeezed[0] = ("code", squeezed[0][1].lstrip())' $'        pass')
M+=(added-skipped case_added added 1 $'        if status == "A":\n            line =' $'        if status == "A":\n            continue\n            line =')
M+=(deleted-skipped case_deleted deleted 1 $'        elif status == "D":\n            line =' $'        elif status == "D":\n            continue\n            line =')
M+=(not-swift-skipped case_not_swift not-swift 1 $'        elif not path.endswith(".swift"):\n            line =' $'        elif not path.endswith(".swift"):\n            continue\n            line =')
M+=(interpolation-comment-read case_interpolation_comment interpolation 1 $'                raise Unparsed(f"a comment inside an interpolation at offset {j}")' $'                pass')
M+=(raw-identifier-unread case_raw_identifier 'raw-ident-line raw-ident-block' 1 $'        if src[i] == "`":\n            return raw_identifier_end(i)' $'        if False:\n            return raw_identifier_end(i)')
M+=(default-base-ignored case_default_base default-base 1 $'        rc, out = git("merge-base", "origin/main", tip_sha)' $'        rc, out = git("rev-parse", tip_sha)')
M+=(missing-path-judged case_usage missing-path 1 $'            refuse(f"\'{p}\' names nothing at the base or at the tip")' $'            pass')

red=0 total=0 stale=0
k=1
while (( k <= ${#M} )); do
  name=${M[k]} cases=${M[k+1]} ids=${M[k+2]} npairs=${M[k+3]}
  pairs=("${(@)M[k+4,k+3+2*npairs]}")
  (( k += 4 + 2 * npairs, ++total ))
  copy=$T/mutant-$name
  if ! mutate $UNDER $copy "${pairs[@]}"; then
    print -r -- "STALE $name — a text it replaces is not in the script exactly once"; (( ++stale )); continue
  fi
  SCRIPT=$copy
  out=$(for c in ${=cases}; do $c; done)
  missing=()
  for id in ${=ids}; do [[ -n ${(M)${(f)out}:#FAIL $id —*} ]] || missing+=($id); done
  if (( ${#missing} == 0 )); then
    print -r -- "RED   $name — ${ids// /, } failed against the copy without its rule"; (( ++red ))
  else
    print -r -- "GREEN $name — held against the copy without its rule: ${missing[*]}"; print -r -- "$out" | sed 's/^/        /'
  fi
done
print -r -- "comment-only mutants: $red of $total went red${${stale:#0}:+ ($stale stale)}"
(( red == total ))
