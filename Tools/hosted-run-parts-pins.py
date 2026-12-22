#!/usr/bin/env python3
"""hosted-run-parts-pins — the headless pins of Tools/hosted-run-parts, over a small made-up test target.

  python3 -I Tools/hosted-run-parts-pins.py                    every pin against Tools/hosted-run-parts — each PASS
  python3 -I Tools/hosted-run-parts-pins.py --under <file>     the pins against another copy of the tool
  python3 -I Tools/hosted-run-parts-pins.py --only <words>     only the pins and the mutants with these names
  python3 -I Tools/hosted-run-parts-pins.py --mutants          each rule taken out of a copy turns its pins red

Nothing here runs a test, a compiler, an app or a simulator, posts an event or touches a store. Each case is a throwaway
checkout: a copy of the tool, the REAL Tools/stage and Tools/assert-tests-ran, a made-up target and made-up products,
under a HOME of its own, so a claim is made, read and released on a stage of the case's own. Stand-ins, first in PATH or
beside the tool: xcodebuild (writes an enumeration, or a run's lines and bundle), xcrun (prints a made-up bundle's JSON
as xcresulttool does), sample, osascript, active-host, WalkKit/guard.sh and hosted-run. The run-real cases use the real
Tools/hosted-run, with only its two waits shortened, and one of them the real Tools/active-host, which there refuses its
one act before it comes to it. The tool's own waits are shortened in every copy.

A mutant is the tool's text with exact pieces replaced: each piece must occur exactly once, or the mutant is STALE,
which is never a pass. Every signal sent here goes to a process started here.

Exit 0 = every pin holds (with --mutants: every mutant went red where it says); 1 = otherwise; 2 = it could not run.
"""
import collections
import copy
import functools
import itertools
import json
import os
import re
import shlex
import shutil
import signal
import subprocess
import sys
import tempfile
import time
import types
from pathlib import Path

HERE = Path(__file__).resolve().parent
CLAIM, OTHER = f"hrp-pins-{os.getpid()}", f"hrp-other-{os.getpid()}"

# --- the made-up target -----------------------------------------------------------------------------------------------
# In the order a run takes it. The file names are not in the types' order, and two files hold two types.
FILES = [
    ("AAAActiveHostHoldTests.swift", ["ActiveHostHoldTests"]), ("AlphaTests.swift", ["ZebraTests", "OtterTests"]),
    ("BetaTests.swift", ["ParentTests"]), ("CamelTests.swift", ["CamelTests"]), ("DeltaTests.swift", ["SkippedTests"]),
    ("EchoTests.swift", ["EchoTests"]), ("FoxTests.swift", ["FoxTests"]), ("GolfTests.swift", ["GolfTests"]),
    ("HotelTests.swift", ["AardvarkTests"]), ("IndiaTests.swift", ["KiwiTests", "LimaTests"]),
    ("JulietTests.swift", ["MikeTests"]), ("zzzAAGraphTableAlarmTests.swift", ["GraphTableAlarmTests"]),
    ("zzzActiveHostCloseTests.swift", ["ActiveHostCloseTests"])]
TESTS = {
    "ActiveHostHoldTests": ["holds()", "sorts()"], "ActiveHostCloseTests": ["closes()", "sorts()"],
    "GraphTableAlarmTests": ["reads()"], "ZebraTests": ["one()"], "OtterTests": ["one()"],
    "ParentTests": ["one()", "two()", "InnerTests/three()", "InnerTests/four()"],
    "CamelTests": ["each(_:)"] + [f"t{n}()" for n in range(8)], "SkippedTests": ["one()", "two()"],
    "EchoTests": ["one()", "two()", "three()"], "FoxTests": ["one()"], "GolfTests": ["one()", "two()", "three()", "four()"],
    "AardvarkTests": ["one()", "two()", "three()"], "KiwiTests": ["one()", "two()"],
    "LimaTests": ["one()", "two()", "three()", "four()"], "MikeTests": ["one()", "two()"]}
RUN_ORDER = [t for _, types_in in FILES for t in types_in]
EVERYWHERE = ["ActiveHostHoldTests", "ActiveHostCloseTests", "GraphTableAlarmTests"]
# Worked out by hand: 36 tests of the parts' own, so the cuts are nearest to 9, 18 and 27 of 1 2 6 15 17 20 21 25 28 30 34 36.
LISTS = [["ZebraTests", "OtterTests", "ParentTests"], ["CamelTests", "SkippedTests"],
         ["EchoTests", "FoxTests", "GolfTests", "AardvarkTests"], ["KiwiTests", "LimaTests", "MikeTests"]]
OWN = [6, 11, 11, 8]
TOTAL, EXPECT = 41, 35          # 38 execute; the 6 skips allowed leave a dropped test above every count floor
FLOORS = [5, 10, 10, 7]
# What the made-up run answers when a case says nothing: 3 skipped, 2 expected failures, 3 known issues.
ANSWERS = {"SkippedTests/one()": "Skipped", "SkippedTests/two()": "Skipped", "LimaTests/four()": "Skipped",
           "CamelTests/each(_:)": "Expected Failure", "GolfTests/two()": "Expected Failure"}
KNOWN = {"CamelTests/each(_:)": 1, "GolfTests/two()": 2}
GREEN_SUMMARY = ("41 tests enumerated, every one with a result, none twice (the 5 instruments run in every part: 15 repeats "
                 "taken out); executed 38 of at least 35 (11 + 14 + 16 + 12 - 15), skipped 3, expected failures 2, failed 0, "
                 "known issues 3; thin margin: none; VERDICT: GREEN (0)\n")


def names_of(chosen):
    return [f"{t}/{test}" for t in chosen for test in TESTS[t]]


def enumeration(chosen=None):
    """As xcodebuild lists them: the types in byte order of their names."""
    names = ["VariorumTests/" + n for n in names_of(sorted(chosen or TESTS))]
    return {"errors": [], "values": [{"testPlan": "Variorum", "disabledTests": [], "enabledTests": [{"identifier": n} for n in names]}]}


def sources():
    """A declaration on its own line, others behind an attribute or modifiers, and decoys that must not win."""
    text = {name: "import Testing\n\n" + "".join(f"@Suite struct {t} {{\n}}\n" for t in types_in) for name, types_in in FILES}
    text["AlphaTests.swift"] = ("import Testing\n// struct MikeTests is declared elsewhere\n@MainActor\n"
                                "struct ZebraTests {\n    struct GolfTests {}\n}\nfinal class OtterTests {\n}\n")
    text["BetaTests.swift"] = "@Suite(\"A (nested) one\") struct ParentTests {\n    @Suite struct InnerTests {\n    }\n}\n"
    text["GolfTests.swift"] = "\nenum Golf {}\n@MainActor @Suite(.serialized) final class GolfTests {\n}\n"
    return text


# --- one part of a made-up run ----------------------------------------------------------------------------------------
# A shape says how a part's run differs from the plain one: answers {test: result} · known {test: count} · drop [test] ·
# extra {test: result} · again [test] (two repetitions) · twice [test] (two cases) · crash · outside (an issue outside
# every test) · unreadable (no Info.plist) · no_close · close (the words after the close's pid) · table (MiB in use, MiB held) · table_line · line (the run's line)
# · other_reading {test: result} (every second reading of the tree) · told · wrote (the exit written down) · tree · start.
def case_node(name, result, known=0, again=False):
    node = {"nodeType": "Test Case", "name": name.split("/", 1)[1], "nodeIdentifier": name, "children": []}
    if result is not None:
        node["result"] = result
    under = node["children"]
    if name.endswith("(_:)"):
        under.append({"nodeType": "Arguments", "name": "1", "children": []})
        under = under[0]["children"]
    under += [{"nodeType": "Expected Failure", "name": "a known issue"} for _ in range(known)]
    under += [{"nodeType": "Failure Message", "name": "Expectation failed: 1 == 2"}] if result == "Failed" else []
    under += [{"nodeType": "Skip Message", "name": "skipped by a trait"}] if result == "Skipped" else []
    under += [{"nodeType": "Repetition", "name": f"run {n}"} for n in (1, 2)] if again else []
    return node


def tree_of(answers, shape):
    known = {**KNOWN, **shape.get("known", {})}
    cases = [case_node(n, r, known.get(n, 0) if r else 0, n in shape.get("again", ())) for n, r in answers.items()]
    cases += [case_node(n, answers[n], known.get(n, 0)) for n in shape.get("twice", ())]
    if shape.get("crash"):
        failed = next(c for c in cases if c.get("result") == "Failed")
        failed["children"] = [{"nodeType": "Failure Message", "name": "Crash: Variorum at AG::precondition_failure"}]
    if shape.get("outside"):
        orphan = "Issues recorded without an associated test or suite"
        cases.append({"nodeType": "Test Case", "name": orphan, "nodeIdentifier": orphan, "result": "Failed",
                      "children": [{"nodeType": "Failure Message", "name": "an issue at the host's launch"}]})
    return {"testNodes": [{"nodeType": "Test Plan", "name": "Variorum", "children": [
        {"nodeType": "Unit test bundle", "name": "VariorumTests", "children": [
            {"nodeType": "Test Suite", "name": "made-up suites", "children": cases}]}]}]}


def write_bundle(bundle, answers, shape):
    bundle.mkdir(parents=True)
    if not shape.get("unreadable"):
        (bundle / "Info.plist").write_text("made up\n")
    (bundle / "tests.json").write_text(json.dumps(tree_of(answers, shape)))
    if shape.get("other_reading"):
        (bundle / "tests.other.json").write_text(json.dumps(tree_of({**answers, **shape["other_reading"]}, shape)))
    tally = collections.Counter(answers.values())
    (bundle / "summary.json").write_text(json.dumps({
        "passedTests": tally["Passed"], "failedTests": tally["Failed"], "expectedFailures": tally["Expected Failure"],
        "skippedTests": tally["Skipped"], "testFailures": []}))


def answers_for(chosen, shape):
    given = {n: ANSWERS.get(n, "Passed") for n in names_of(chosen) if n not in shape.get("drop", ())}
    given.update((n, r) for n, r in shape.get("answers", {}).items() if n in given)
    given.update(shape.get("extra", {}))
    return given


def own_line(answers, shape):
    if "line" in shape:
        return shape["line"]
    failed = list(answers.values()).count("Failed")
    known = sum({**KNOWN, **shape.get("known", {})}.get(n, 0) for n in answers)
    counted = len(answers) + len(shape.get("twice", ()))
    issues = f"{known} known issue{'s' if known != 1 else ''}"
    ending = (f"failed after 1.234 seconds with {failed + known} issues" + (f" (including {issues})" if known else "")
              if failed else "passed after 1.234 seconds" + (f" with {issues}" if known else ""))
    return f"{'✘' if failed else '✔'} Test run with {counted} tests in 9 suites {ending}."


def console_lines(k, chosen, answers, shape, bundle):
    """The lines a part's console carries, as the host, its road and xcodebuild print them."""
    pid = 4100 + k
    lines = ["◇ Test run started."]
    if "ActiveHostHoldTests" in chosen:
        lines += [f"ACTIVE-HOST|READY pid={pid} — waiting up to 60 s", f"ACTIVE-HOST|HOLD ACTIVE pid={pid} after 700 ms"]
    for t in chosen:
        lines.append(f'◇ Suite "{t}" started.')
        for name, result in answers.items():
            if name.startswith(t + "/") and result:
                function = name.rpartition("/")[2]
                lines.append(f"✘ Test {function} failed after 0.001 seconds with 1 issue." if result == "Failed" else
                             f'➜ Test {function} skipped: "by a trait"' if result == "Skipped" else
                             f"✔ Test {function} passed after 0.001 seconds.")
    if shape.get("crash"):
        lines.append("Restarting after unexpected exit, crash, or test timeout; summary will include totals from previous launches.")
    if "GraphTableAlarmTests" in chosen:
        used, held = shape.get("table", (12.5, 0))
        more = f"; {held} MiB more held by the compressor, live or let go" if held else ""
        lines.append(shape.get("table_line") or
                     f"graph table: step 64 of 1,024 MiB (that ceiling is an outside reading); {used} MiB in use now, the highest "
                     f"page in use ends at 14.2 MiB{more} (4 map entries from 0x13ba58000; pid {pid + (900 if shape.get('crash') else 0)}, "
                     "host up 588 s; macOS 27.0.1)")
    if "ActiveHostCloseTests" in chosen and not shape.get("no_close"):
        lines.append(f"ACTIVE-HOST|CLOSE pid={pid} " + shape.get("close", "active since 06:35:21.301 (586 s); 0 event(s); verdict: held the front"))
    failed = "Failed" in answers.values()
    return lines + [own_line(answers, shape), "", "Test session results, code coverage, and logs:", f"\t{bundle}", "",
                    f"** TEST EXECUTE {'FAILED' if failed else 'SUCCEEDED'} **"]


def write_part(folder, k, chosen, floor, shape, facts):
    """A folder as Tools/hosted-run leaves it; its verdict is the real Tools/assert-tests-ran's."""
    folder = Path(folder)
    folder.mkdir(parents=True, exist_ok=True)
    bundle, log = folder / "result.xcresult", folder / "console.log"
    answers = answers_for(chosen, shape)
    write_bundle(bundle, answers, shape)
    log.write_text("\n".join(console_lines(k, chosen, answers, shape, bundle)) + "\n")
    line = own_line(answers, shape)
    ran = subprocess.run([str(facts["assert"]), str(bundle), str(log), "--expect-at-least", str(floor)],
                         env=facts["env"], capture_output=True, text=True)
    code = shape.get("wrote", ran.returncode)
    (folder / "meta.txt").write_text("\n".join([
        "hosted-run — one hosted test run", "mode: targeted --gate", f"start: {shape.get('start', facts['start'])}",
        f"tree: {shape.get('tree', facts['tree'])}", f"products: -xctestrun {facts['xctestrun']}", "knobs: none",
        "the command's exit: 0 (by itself)", f"the run's own line: {line}",
        f'restarts ("Restarting after unexpected exit"): {1 if shape.get("crash") else 0}',
        "new crash reports since the start (by time, Retired/ included): 0", "Problem Reporter: none",
        "Variorum instances at the end: none"]) + "\n")
    told = ["TOLD TO STOP (TERM): the run was stopped before it ended by itself"] if shape.get("told") else []
    code_said = 143 if shape.get("told") else code
    (folder / "result.txt").write_text("\n".join([
        f"hosted-run result — {folder}", f"the run's own line: {line}", *told,
        f"Tools/assert-tests-ran {bundle} {log} --expect-at-least {floor} — exit {code}:",
        *("  " + l for l in ran.stdout.splitlines()), f"hosted-run exit: {code_said}"]) + "\n")
    return code_said


# --- the stand-ins ----------------------------------------------------------------------------------------------------
def note(case, name, text):
    with open(case / name, "a") as handle:
        handle.write(text + "\n")


def beside_a_run(case, k, acts):
    """What a case makes happen on the machine while part k runs."""
    if acts.get("release"):
        subprocess.run([str(case / "Tools/stage"), "release", "--who", CLAIM_OF(case)], stdout=subprocess.DEVNULL)
    if acts.get("hand_over"):
        subprocess.run([str(case / "Tools/stage"), "release", "--who", CLAIM_OF(case)], stdout=subprocess.DEVNULL)
        subprocess.run([str(case / "Tools/stage"), "claim", "--who", acts["hand_over"], "--reason", "another"], stdout=subprocess.DEVNULL)
    if acts.get("spoil"):
        (case / "App/Variorum/DerivedData/evidence/whole/enumeration/enum.json").write_text("{")
    if acts.get("rebuild"):
        note(case, tests_of(case).relative_to(case), "rebuilt")
    if acts.get("blind"):
        helper_of(case).chmod(0)
    if acts.get("commit"):
        facts = json.loads((case / "facts.json").read_text())
        (case / "facts.json").write_text(json.dumps(dict(facts, tree=commit_in(case, dict(os.environ)))))
    if acts.get("leave_app"):
        left = named_process(app_of(case), f"/bin/sleep {acts['leave_app']}; print -r -- $EPOCHREALTIME > {case}/app.gone")
        (case / "app.pid").write_text(str(left.pid))
    if acts.get("wait"):
        note(case, "waiting", str(k))
        until = time.monotonic() + acts["wait"]
        while time.monotonic() < until:
            time.sleep(0.02)


def commit_in(folder, env):
    """An empty commit in a case's checkout; the tree as Tools/hosted-run would then say it."""
    sign = ["git", "-c", "user.name=pins", "-c", "user.email=pins@example.invalid"]
    subprocess.run([*sign, "commit", "-q", "--allow-empty", "-m", "made up"], cwd=folder, env=env, check=True, capture_output=True)
    sha = subprocess.run(["git", "rev-parse", "--short=9", "HEAD"], cwd=folder, env=env, capture_output=True, text=True)
    return sha.stdout.strip() + " — clean"


def CLAIM_OF(case):
    return (case / "claim").read_text().strip()


def app_of(case):
    return case / "App/Variorum/DerivedData/p/Build/Products/Debug/Variorum.app/Contents/MacOS/Variorum"


def tests_of(case):
    return app_of(case).parents[1] / "PlugIns/VariorumTests.xctest/Contents/MacOS/VariorumTests"


def helper_of(case):
    """A second executable beside the app's own."""
    return app_of(case).with_name("helper")


def named_process(path, script):
    """A process ps shows under this path: a shell started by that name, in a group of its own."""
    script = f"zmodload zsh/datetime\n{script}\n:"   # the last word keeps the shell itself there to the end
    return subprocess.Popen(["/bin/zsh", "-c", f"exec -a {shlex.quote(str(path))} /bin/zsh -c {shlex.quote(script)}"],
                            stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)


def end(process):
    """Ends a process named_process started, with all of its group."""
    os.killpg(process.pid, signal.SIGKILL)
    process.wait()


def shape_of(case, k, which="shapes"):
    return json.loads((case / f"{which}.json").read_text()).get(str(k), {})


def named_in(command):
    return [a.partition(":")[2].partition("/")[2] for a in command if a.startswith("-only-testing:")]


def in_target_order(chosen):
    return [t for t in RUN_ORDER if t in chosen] + [t for t in chosen if t not in RUN_ORDER]


def stand_in_hosted_run(arguments):
    case = Path(os.environ["PIN_CASE"])
    note(case, "hosted-run.calls", json.dumps(arguments))
    at = arguments.index("--")
    options, command = arguments[:at], arguments[at + 1:]
    value = {options[i]: options[i + 1] for i in range(len(options) - 1) if options[i].startswith("--")}
    folder = Path(value["--evidence"])
    k = int(re.search(r"part-(\d+)", folder.name)[1])
    acts, shape = shape_of(case, k, "acts"), shape_of(case, k)
    if folder.exists() or acts.get("refuses"):
        return 71
    facts = dict(json.loads((case / "facts.json").read_text()), env=dict(os.environ), start=f"{time.time():.6f}",
                 xctestrun=command[command.index("-xctestrun") + 1])

    def told(*_):
        note(case, "signals", f"TERM hosted-run {os.getpid()}")
        write_part(folder, k, chosen, int(value["--expect-at-least"]), dict(shape, told=True, unreadable=True), facts)
        os._exit(143)

    signal.signal(signal.SIGTERM, told)
    chosen = named_in(command)
    if any(a.endswith("/active-host") for a in command[:1]):
        chosen = chosen + EVERYWHERE[:2]
    chosen = in_target_order(dict.fromkeys(chosen))
    beside_a_run(case, k, acts)
    code = write_part(folder, k, chosen, int(value["--expect-at-least"]), shape, facts)
    note(case, "order", f"part {k} ended {time.time():.6f}")
    return code


def stand_in_xcodebuild(arguments):
    """The real hosted-run's command, reached through the stand-in active-host: a run's lines and its bundle."""
    case = Path(os.environ["PIN_CASE"])
    bundle = Path(arguments[arguments.index("-resultBundlePath") + 1])
    k = int(re.search(r"part-(\d+)", bundle.parent.name)[1])
    shape, chosen = shape_of(case, k), in_target_order(dict.fromkeys(named_in(arguments)))
    answers = answers_for(chosen, shape)
    write_bundle(bundle, answers, shape)
    print("\n".join(console_lines(k, chosen, answers, shape, bundle)), flush=True)
    return 65 if "Failed" in answers.values() else 0


XCODEBUILD = r"""#!/bin/zsh
if [[ -z ${PIN_AS_XCODEBUILD-} ]]; then export PIN_AS_XCODEBUILD=1; exec -a xcodebuild /bin/zsh $0 "$@"; fi
print -r -- "$*" >> $PIN_CASE/xcodebuild.calls
if (( ${@[(Ie)-enumerate-tests]} )); then
  out=${@[$(( ${@[(Ie)-test-enumeration-output-path]} + 1 ))]}
  how=$(<$PIN_CASE/enumeration.how)
  trap 'print -r -- "TERM xcodebuild $$" >> $PIN_CASE/signals; exit 143' TERM
  [[ $how == late ]] && for i in {1..100}; do sleep 0.1; done
  [[ $how != absent ]] && cp $PIN_CASE/enum.json $out
  [[ $how == failed ]] && exit 65
  exit 0
fi
python3 -I @PINS@ --stand-in xcodebuild "$@"; rc=$?
if [[ -e $PIN_CASE/hang ]] && [[ "$*" == *$(<$PIN_CASE/hang)/result.xcresult* ]]; then
  trap 'print -r -- "TERM xcodebuild $$" >> $PIN_CASE/signals; exit 143' TERM
  for i in {1..150}; do sleep 0.1; done
fi
exit $rc
"""
XCRUN = r"""#!/bin/sh
# xcrun xcresulttool get test-results <kind> --path <bundle>
b=$6
[ -f "$b/Info.plist" ] || { echo "Error: Failed to create a new result bundle reader, underlying error: Info.plist at $b/Info.plist does not exist" >&2; exit 64; }
if [ "$4" = tests ] && [ -f "$b/tests.other.json" ]; then
  if [ -e "$b/read" ]; then rm "$b/read"; cat "$b/tests.other.json"; exit 0; fi
  : > "$b/read"
fi
cat "$b/$4.json"
"""
SAMPLE = r"""#!/bin/zsh
for (( i = 1; i < $#; i++ )); do [[ ${@[i]} == -file ]] && print -r -- "a stand-in sample" > ${@[i+1]}; done
"""
OSASCRIPT = r"""#!/bin/sh
echo "$*" >> "$PIN_CASE/osascript.calls"; echo "1 Finder"
"""
GUARD = r"""#!/bin/zsh
zmodload zsh/datetime
print -r -- "guard $EPOCHREALTIME $*" >> $PIN_CASE/order
n=$(grep -c '^guard' $PIN_CASE/order)
if [[ " $(<$PIN_CASE/guard.refuses) " == *" $n "* ]]; then print -r -- "GUARD: HID idle 0s — someone is at the machine — STOP"; exit 4; fi
print -r -- "GUARD OK (author: idle 9s)"
"""
ACTIVE_HOST_STAND_IN = r"""#!/bin/zsh
[[ ${1-} == -- ]] && shift
"$@" -only-testing:VariorumTests/ActiveHostHoldTests -only-testing:VariorumTests/ActiveHostCloseTests 2>&1 | tee -a $PIN_CASE/active-host.copy
exit ${pipestatus[1]}
"""
HOSTED_RUN_STAND_IN = """#!/bin/sh
exec python3 -I @PINS@ --stand-in hosted-run "$@"
"""


# --- a case's checkout ------------------------------------------------------------------------------------------------
WAITS = {"ENUMERATION_SECONDS = 300": "ENUMERATION_SECONDS = 20", "HOST_GONE_SECONDS = 30": "HOST_GONE_SECONDS = 1",
         "QUIET_SECONDS = 5": "QUIET_SECONDS = 0.15", "POLL_SECONDS = 0.25": "POLL_SECONDS = 0.02"}
REAL_WAITS = {"grace=120 poll=2": "grace=1 poll=0.2"}


def replaced(text, pieces):
    for old, new in pieces:
        if text.count(old) != 1:
            raise LookupError(f"{text.count(old)} of: {old}")
        text = text.replace(old, new)
    return text


def write_tool(path, text):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text.replace("@PINS@", shlex.quote(str(Path(__file__).resolve()))))
    path.chmod(0o755)


class World:
    """A throwaway checkout: the tool under test, the tools it calls, the target, its products and a stage."""

    def __init__(self, folder, text, real=False, git=False, claimed=CLAIM, **waits):
        self.folder = Path(folder)
        self.app = self.folder / "App" / "Variorum"
        tools, products = self.folder / "Tools", self.app / "DerivedData/p/Build/Products"
        write_tool(tools / "hosted-run-parts", replaced(text, [(k, f"{k.split(' = ')[0]} = {waits.get(k.split(' = ')[0], v.split(' = ')[1])}")
                                                               for k, v in WAITS.items()]))
        for name in ("stage", "assert-tests-ran"):
            shutil.copy2(HERE / name, tools / name)
        write_tool(tools / "hosted-run", replaced((HERE / "hosted-run").read_text(), REAL_WAITS.items()) if real else HOSTED_RUN_STAND_IN)
        write_tool(tools / "active-host", (HERE / "active-host").read_text() if real == "road" else ACTIVE_HOST_STAND_IN)
        write_tool(tools / "WalkKit/guard.sh", GUARD)
        for name, shim in (("xcodebuild", XCODEBUILD), ("xcrun", XCRUN), ("sample", SAMPLE), ("osascript", OSASCRIPT)):
            write_tool(self.folder / "bin" / name, shim)
        (self.folder / "bin/python3").symlink_to(sys.executable)
        self.write_sources(sources())
        self.xctestrun = products / "Variorum_made-up.xctestrun"
        for path in (app_of(self.folder), helper_of(self.folder), tests_of(self.folder)):
            write_tool(path, "made up\n")
        self.xctestrun.write_text("made up\n")
        for name in ("home", "tmp"):
            (self.folder / name).mkdir()
        self.env = {"HOME": str(self.folder / "home"), "TMPDIR": str(self.folder / "tmp"), "PIN_CASE": str(self.folder),
                    "PATH": f"{self.folder / 'bin'}:/usr/bin:/bin:/usr/sbin:/sbin", "LANG": "en_US.UTF-8"}
        self.tree = "not in a git checkout"
        if git:
            (self.folder / ".gitignore").write_text("*\n")
            subprocess.run(["git", "init", "-q"], cwd=self.folder, env=self.env, check=True, capture_output=True)
            self.tree = commit_in(self.folder, self.env)
        self.evidence = self.app / "DerivedData/evidence/whole"
        self.facts = {"assert": str(tools / "assert-tests-ran"), "tree": self.tree, "xctestrun": str(self.xctestrun)}
        self.put("facts.json", json.dumps(self.facts))
        self.put("claim", CLAIM)
        self.put("enum.json", json.dumps(enumeration()))
        self.put("enumeration.how", "plain")
        self.put("guard.refuses", "")
        self.shapes({}, {})
        if claimed:
            self.stage("claim", "--who", claimed, "--reason", "the pins' own", "--minutes", "5")

    def put(self, name, text):
        (self.folder / name).write_text(text)

    def got(self, name):
        path = self.folder / name
        return path.read_text() if path.exists() else ""

    def shapes(self, shapes, acts=None):
        self.put("shapes.json", json.dumps(shapes))
        self.put("acts.json", json.dumps(acts or {}))

    def write_sources(self, files):
        folder = self.app / "VariorumTests"
        shutil.rmtree(folder, ignore_errors=True)
        (folder / "scratchpad").mkdir(parents=True)
        for n, (name, text) in enumerate(files.items()):
            (folder / ("scratchpad" if n % 3 == 1 else ".") / name).write_text(text)

    def stage(self, *arguments):
        return subprocess.run([str(self.folder / "Tools/stage"), *arguments], env=self.env, capture_output=True, text=True).stdout.strip()

    def tool(self, *arguments):
        done = subprocess.run([sys.executable, str(self.folder / "Tools/hosted-run-parts"), *map(str, arguments)],
                              cwd=self.app, env=self.env, stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=120)
        self.said = done.stdout + done.stderr
        return done.returncode

    def run_arguments(self, *more, claim=CLAIM):
        return ["run", *(["--claim", claim] if claim else []), "--xctestrun", "DerivedData/p/Build/Products/Variorum_made-up.xctestrun",
                "--evidence", "DerivedData/evidence/whole", "--expect-at-least", str(EXPECT), *more]

    def run(self, *more, claim=CLAIM):
        return self.tool(*self.run_arguments(*more, claim=claim))

    def plan(self, *more, enum=None, out="plan-out"):
        path = self.folder / f"{out}.json"
        path.write_text(json.dumps(enum or enumeration()))
        code = self.tool("plan", "--enumeration", path, "--out", self.folder / out, *more)
        return code, [(self.folder / out / f"part-{k}.txt").read_text().split() for k in range(1, 13)
                      if (self.folder / out / f"part-{k}.txt").exists()]

    @property
    def result(self):
        path = self.evidence / "result.txt"
        return path.read_text() if path.exists() else ""

    @property
    def calls(self):
        return [json.loads(line) for line in self.got("hosted-run.calls").splitlines()]

    def parts_run(self):
        return [int(re.search(r"part-(\d+)$", call[call.index("--evidence") + 1])[1]) for call in self.calls]


class Bench:
    """One text of the tool, and a green run's evidence for the CHECK cases to start from."""

    def __init__(self, text, folder, green=None):
        self.text, self.folder, self.made = text, Path(folder), 0
        self.green = green
        self.desk = None

    def world(self, **how):
        self.made += 1
        return World(self.folder / f"w{self.made}", self.text, **how)

    @functools.cached_property
    def module(self):
        module = types.ModuleType("hosted_run_parts")
        module.__file__ = str(HERE / "hosted-run-parts")
        exec(compile(self.text, "hosted-run-parts", "exec"), module.__dict__)
        return module

    def evidence(self, shapes=None, state=None):
        """A copy of the green run's folder with some parts made again in another shape."""
        self.made += 1
        folder = self.folder / f"e{self.made}" / "whole"
        moved(self.green.evidence, folder)
        for k, shape in (shapes or {}).items():
            self.part(folder / f"part-{k}", k, shape)
        if state:
            change_state(folder, state)
        return folder

    def part(self, folder, k, shape):
        start = json.loads((self.green.evidence / "run.json").read_text())["parts"][str(k)]["start"]
        shutil.rmtree(folder, ignore_errors=True)
        chosen = in_target_order(LISTS[k - 1] + EVERYWHERE)
        write_part(folder, k, chosen, FLOORS[k - 1], shape, dict(self.green.facts, env=self.green.env, start=start))

    def check(self, folder):
        """(exit, text) of CHECK by the text under test."""
        if self.desk is None:
            self.desk = self.world(claimed=None)
        code = self.desk.tool("check", folder)
        return code, self.desk.said


def moved(source, folder):
    """A copy whose files name the new place, so nothing in it leads back to the old one."""
    shutil.copytree(source, folder)
    for path in folder.rglob("*"):
        if path.suffix in (".log", ".txt", ".command") and path.is_file():
            path.write_text(path.read_text().replace(str(source), str(folder)))


def change_state(folder, change):
    path = folder / "run.json"
    state = json.loads(path.read_text())
    change(state)
    path.write_text(json.dumps(state))


# --- the pins: each returns nothing when it holds, or what it saw -----------------------------------------------------
PINS = collections.OrderedDict()


def pin(what):
    def keep(function):
        PINS[function.__name__.replace("_", "-")] = (what, function)
        return function
    return keep


def wants(text, *pieces):
    for piece in pieces:
        if piece not in text:
            return f"no {piece!r} in: {text[-2600:]}"
    return None


def first(*seen):
    return next((s for s in seen if s), None)


def differs(got, want, name):
    return None if got == want else f"{name}: {got!r}, not {want!r}"


@pin("the same enumeration, listed in any order, gives the same lists")
def plan_same_twice(bench):
    world, seen = bench.world(claimed=None), []
    for n, turn in enumerate((0, 1, 17)):
        enum = enumeration()
        tests = enum["values"][0]["enabledTests"]
        enum["values"][0]["enabledTests"] = (tests[turn:] + tests[:turn])[::-1 if n else 1]
        seen.append(world.plan(enum=enum, out=f"out{n}"))
    return differs(seen, [(0, LISTS)] * 3, "exits and lists")


@pin("the parts follow the run's order: file name in bytes, then line; a declaration at a line's start wins; never the type's name")
def plan_run_order(bench):
    code, lists = bench.world(claimed=None).plan()
    return differs((code, [t for part in lists for t in part]), (0, [t for t in RUN_ORDER if t not in EVERYWHERE]), "exit and order")


@pin("the cuts balance the tests, each part within the largest type's count of an even share; a tie takes the earlier place")
def plan_balance(bench):
    code, lists = bench.world(claimed=None).plan()
    sizes = [len(names_of(part)) for part in lists]
    return first(differs((code, lists, sizes), (0, LISTS, OWN), "exit, lists and sizes"),
                 None if all(abs(size - 9) <= 9 for size in sizes) else f"sizes {sizes}",
                 differs(bench.module.cut(["a", "b", "c"], [2, 2, 2], 2), [["a"], ["b", "c"]], "a tie"))


@pin("a type the search cannot place is still in a part, where a file of its own name would stand, counted and named")
def plan_unplaced(bench):
    world = bench.world(claimed=None)
    files = sources()
    files["HotelTests.swift"] = "// struct AardvarkTests\nlet text = \"AardvarkTests\"\n"
    world.write_sources(files)
    code, lists = world.plan()
    return first(differs((code, [t for part in lists for t in part][:2]), (0, ["AardvarkTests", "ZebraTests"]), "exit and first types"),
                 wants(world.said, "types the source search could not place: 1 (AardvarkTests)", "= 15 types", "= 41 tests"))


@pin("a nested suite rides with its parent: its tests are counted there and no list or line holds its name")
def plan_nested(bench):
    world = bench.world(claimed=None)
    code, lists = world.plan()
    lines = "".join(path.read_text() for path in (world.folder / "plan-out").glob("part-*"))
    return first(differs(code, 0, "exit"), "InnerTests is named" if "InnerTests" in lines else None,
                 wants(world.said, "part 1: 3 types, 6 tests, 11 with the instruments; ZebraTests … ParentTests"))


@pin("the alarm is in every part's line, the hold and the close in none, and none of the three in a list")
def plan_instruments(bench):
    world = bench.world(claimed=None)
    code, lists = world.plan()
    lines = [(world.folder / f"plan-out/part-{k}.command").read_text() for k in range(1, 5)]
    return first(differs(code, 0, "exit"),
                 differs([line.count("-only-testing:VariorumTests/GraphTableAlarmTests") for line in lines], [1] * 4, "the alarm in each line"),
                 "the hold or the close is named" if any("ActiveHostHoldTests" in line or "ActiveHostCloseTests" in line for line in lines) else None,
                 differs([t for part in lists for t in part if t in EVERYWHERE], [], "instruments in the lists"),
                 wants(world.said, "ActiveHostHoldTests 2, ActiveHostCloseTests 2 (Tools/active-host adds them), GraphTableAlarmTests 1 = 5 tests"))


@pin("a part must execute its own count less the skips the whole run is allowed; a floor above what is enumerated is refused")
def plan_floors(bench):
    world = bench.world(claimed=None)
    code, _ = world.plan("--expect-at-least", EXPECT)
    floors = [int(n) for n in re.findall(r"must execute at least (\d+)", world.said)]
    typed = [int(re.search(r"--expect-at-least (\d+)", (world.folder / f"plan-out/part-{k}.command").read_text())[1]) for k in range(1, 5)]
    above, _ = world.plan("--expect-at-least", TOTAL + 1, out="above")
    return first(differs((code, floors, typed), (0, FLOORS, FLOORS), "exit and floors"), differs(above, 75, "a floor of 42"),
                 differs(world.plan("--expect-at-least", TOTAL, out="all")[0], 0, "a floor of 41"),
                 differs(world.plan("--parts", 12, out="twelve")[0], 0, "12 parts of 12 types"))


@pin("a list with a type taken out, put in twice, not enumerated or an instrument is no proof: PLAN refuses it, CHECK gives no verdict")
def proof(bench):
    tool, listed = bench.module, bench.module.Enumeration(["VariorumTests/" + n for n in names_of(TESTS)])
    wrong = {
        "FoxTests is in no part's list": [LISTS[0], LISTS[1], ["EchoTests", "GolfTests", "AardvarkTests"], LISTS[3]],
        "FoxTests is in part 3's list and in part 4's": [*LISTS[:3], LISTS[3] + ["FoxTests"]],
        "GhostTests is in part 1's list and not in the enumeration": [LISTS[0] + ["GhostTests"], *LISTS[1:]],
        "GraphTableAlarmTests is in part 2's list, and it runs in every part": [LISTS[0], LISTS[1] + ["GraphTableAlarmTests"], *LISTS[2:]]}
    seen = [differs(tool.faults_of(LISTS, listed), [], "the proof of the right lists")]
    for fault, lists in wrong.items():
        seen.append(differs(tool.faults_of(lists, listed), [fault], "the faults"))
        folder = bench.evidence()
        for k, part in enumerate(lists, 1):
            (folder / f"plan/part-{k}.txt").write_text("".join(t + "\n" for t in part))
        code, text = bench.check(folder)
        seen += [differs(code, 5, "CHECK's exit"), wants(text, "the plan on disk does not hold: " + fault)]
    right, tool.cut = tool.cut, lambda ordered, weights, parts: right(ordered[1:], weights[1:], parts)
    with tempfile.TemporaryDirectory() as out:
        try:
            tool.make_plan(listed, Path(out), 4, EXPECT, out, out, None)
            seen.append("PLAN took a cut that drops a type")
        except tool.Refused as refusal:
            seen.append(differs(refusal.code, 75, "PLAN's refusal"))
        finally:
            tool.cut = right
    return first(*seen)


def refused_enumeration(why, change=None, how="plain", **waits):
    def holds(bench):
        world = bench.world(**waits)
        enum = enumeration()
        if change:
            enum = change(enum, enum["values"][0]) or enum
        world.put("enum.json", enum if isinstance(enum, str) else json.dumps(enum))
        world.put("enumeration.how", how)
        code = world.run()
        return first(differs(code, 74, "exit"), differs(world.calls, [], "parts started"),
                     wants(world.result, "REFUSED (74) — the enumeration: ", why, "no part was started", "hosted-run-parts exit: 74"),
                     differs(world.stage("status")[:11], "STAGE HELD ", "the stage"))
    return holds


for name, holds in {
        "enum-failed": refused_enumeration("xcodebuild ended 65", how="failed"),
        "enum-late": refused_enumeration("had not ended after 0.5 s and was stopped", how="late", ENUMERATION_SECONDS=0.5),
        "enum-absent": refused_enumeration("no file to read", how="absent"),
        "enum-not-json": refused_enumeration("not JSON", lambda enum, plan: "{"),
        "enum-errors": refused_enumeration("it carries an errors entry", lambda enum, plan: enum.update(errors=["no host"])),
        "enum-two-plans": refused_enumeration("it lists 2 test plans, not one", lambda enum, plan: enum["values"].append(plan)),
        "enum-empty": refused_enumeration("it lists no tests", lambda enum, plan: plan.update(enabledTests=[])),
        "enum-disabled": refused_enumeration("1 test switched off", lambda enum, plan: plan.update(
            disabledTests=[{"identifier": "VariorumTests/FoxTests/off()"}])),
        "enum-other-target": refused_enumeration("1 test outside VariorumTests", lambda enum, plan: plan["enabledTests"].append(
            {"identifier": "OtherTests/FoxTests/one()"})),
        "enum-no-suite": refused_enumeration("1 test in no suite", lambda enum, plan: plan["enabledTests"].append(
            {"identifier": "VariorumTests/loose()"})),
        "enum-twice-listed": refused_enumeration("1 name listed twice", lambda enum, plan: plan["enabledTests"].append(
            {"identifier": "VariorumTests/FoxTests/one()"}))}.items():
    PINS[name] = ("an enumeration refused by name before any part: " + name[5:].replace("-", " "), holds)


@pin("an enumeration stopped, at its limit or by a signal, whose host is still there: the process named and never signalled, and a "
     "release said to have been made over it")
def enum_leaves_a_host(bench):
    seen = []
    for release, told in ((True, False), (False, False), (True, True)):
        world = bench.world(ENUMERATION_SECONDS=20 if told else 1.5)
        world.put("enumeration.how", "late")
        child = subprocess.Popen([sys.executable, str(world.folder / "Tools/hosted-run-parts"), *world.run_arguments(*["--release"][:release])],
                                 cwd=world.app, env=world.env, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
        waited = time.monotonic()
        while not world.got("xcodebuild.calls") and time.monotonic() - waited < 30:
            time.sleep(0.02)
        host = named_process(app_of(world.folder), "sleep 30")
        if told:
            time.sleep(0.5)
            child.send_signal(signal.SIGTERM)
        world.said = child.communicate(timeout=60)[0]
        alive = host.poll() is None
        end(host)
        over = f"; released over a process that still runs the built app (pid {host.pid})"
        why = ["told to stop (TERM) during the enumeration"] if told else ["REFUSED (74) — the enumeration: xcodebuild (pid ",
                                                                           "had not ended after 1.5 s and was stopped"]
        seen += [differs((child.returncode, alive, world.stage("status") == "STAGE FREE"), (143 if told else 74, True, release),
                         "exit, host alive, stage free"),
                 wants(world.result, *why, f"\nleft running: a process still runs the built app {0 if told else 1} s after the enumeration "
                                           f"(pid {host.pid}; not signalled)\n"),
                 differs(over in claim_line(world.result), release, "the claim's line says it was released over the process")]
    return first(*seen)


@pin("RUN refuses, and starts nothing: no claim named, the stage free or another's, a folder in use, a run file of another "
     "checkout, the guard refusing, the built app already running")
def run_refused(bench):
    seen = []

    def refused(code, why, claim=CLAIM, claimed=CLAIM, before=None, more=()):
        world = bench.world(claimed=claimed)
        started = before(world) if before else None
        log = world.got("home/.variorum/stage.log")
        got = world.run(*more, claim=claim)
        if started:
            end(started)
        seen.append(first(differs(got, code, f"exit ({why})"), wants(world.said, f"REFUSED ({code}) — ", why, "nothing was started"),
                          differs((world.got("xcodebuild.calls"), world.calls), ("", []), "what was started"),
                          differs(world.got("home/.variorum/stage.log"), log, "the stage's log")))

    def running(world):
        process = named_process(app_of(world.folder), "sleep 20")
        time.sleep(0.3)
        return process

    refused(70, "--claim", claim=None)
    refused(73, "STAGE FREE", claimed=None)
    refused(73, f"STAGE HELD by '{OTHER}'", claimed=OTHER)
    refused(71, "already holds something", before=lambda w: (w.evidence.mkdir(parents=True), (w.evidence / "x").write_text("x"))[2:] or None)
    refused(70, "is not in this script's checkout", more=("--xctestrun", str(bench.green.xctestrun)))
    refused(76, "guard.sh --author refused (exit 4", before=lambda w: w.put("guard.refuses", "1"))
    refused(76, "a process already runs the built app", before=running)
    refused(70, "at most 12", more=("--parts", "13"))
    return first(*seen)


@pin("a green run: four parts, its text, and the summary's numbers")
def run_green(bench):
    world = bench.world(git=True)
    code = world.run("--note", "a note")
    return first(differs((code, world.parts_run()), (0, [1, 2, 3, 4]), "exit and parts"),
                 wants(world.result, GREEN_SUMMARY, f"tree: {world.tree} (the same in every part)", "(the same around every part)",
                       f"IN 4 PARTS, tree {world.tree.split()[0]} (clean): ", "enumeration: 41 tests in 15 top-level types",
                       "part 2 of 4 — GREEN (0) — CamelTests … SkippedTests\n  the run's own line: ✔ Test run with 16 tests",
                       "  by name: 16 of 16 with one result: executed 14 (passed 13, failed 0, expected failures 1), skipped 2, known issues 1",
                       "failed: none\nno result: none\nmore than one result: none\na result and not in the enumeration: none\n",
                       f"the claim: held as '{CLAIM}' before the enumeration, before parts 1, 2, 3, 4 and at the end; not released (no --release)\n"
                       "hosted-run-parts exit: 0\n"),
                 differs(world.said.count(world.result), 1, "times the result was printed"),
                 None if json.loads((world.evidence / "run.json").read_text()).get("pid") else "run.json names no pid to stop it by")


@pin("every part's line, word for word: hosted-run as a gate's named leg, active-host after the --, one run file, its own list")
def run_line(bench):
    world = bench.world()
    code, tools, seen = world.run(), world.folder / "Tools", []
    for k, call in enumerate(world.calls, 1):
        folder = world.evidence / f"part-{k}"
        want = ["--targeted", "--gate", "--evidence", str(folder), "--expect-at-least", str(FLOORS[k - 1]), "--note",
                f"part {k} of 4: {LISTS[k - 1][0]} … {LISTS[k - 1][-1]}", "--", str(tools / "active-host"), "--", "xcodebuild",
                "test-without-building", "-xctestrun", str(world.xctestrun), "-destination", "platform=macOS",
                *(f"-only-testing:VariorumTests/{t}" for t in LISTS[k - 1] + ["GraphTableAlarmTests"])]
        written = (world.evidence / f"plan/part-{k}.command").read_text().splitlines()[-1]
        seen += [differs(call, want, f"part {k}'s line"),
                 differs(shlex.split(written), [str(tools / "hosted-run"), *want], f"part {k}'s line as written")]
    return first(differs((code, len(world.calls)), (0, 4), "exit and parts"), *seen)


@pin("a red part: the later parts still run, the verdict is RED and names the test")
def run_red_goes_on(bench):
    world = bench.world()
    world.shapes({2: {"answers": {"CamelTests/t3()": "Failed"}}})
    return first(differs((world.run(), world.parts_run()), (1, [1, 2, 3, 4]), "exit and parts"),
                 wants(world.result, "part 2 of 4 — RED (1) — CamelTests", "  FAILURE - 1 test case(s) failed",
                       "failed: VariorumTests/CamelTests/t3() (part 2)\n", "failed 1,", "VERDICT: RED (1) — part 2 RED\n"))


@pin("a crashed part: the later parts still run, the verdict is HOST CRASH")
def run_crash_goes_on(bench):
    world = bench.world()
    world.shapes({3: {"answers": {"GolfTests/one()": "Failed"}, "crash": True}})
    return first(differs((world.run(), world.parts_run()), (3, [1, 2, 3, 4]), "exit and parts"),
                 wants(world.result, "part 3 of 4 — HOST CRASH (3) — EchoTests", "VERDICT: HOST CRASH (3) — part 3 HOST CRASH\n"))


def stops_before(world, code, k, why):
    got = world.run()
    return first(differs((got, world.parts_run()), (code, list(range(1, k))), "exit and parts"),
                 wants(world.result, f"part {k} of 4 — NOT STARTED — ", why, "VERDICT: INCOMPLETE (5) — no verdict: ",
                       f"part {k} was not started", f"hosted-run-parts exit: {code}\n"))


@pin("a claim that lapses: no further part, INCOMPLETE, the stage's own words")
def run_claim_lapses(bench):
    world = bench.world()
    world.shapes({}, {2: {"release": True}})
    return first(stops_before(world, 5, 3, f"the stage is no longer held as '{CLAIM}' (Tools/stage status: STAGE FREE)"),
                 wants(world.result, "19 enumerated tests have no result", "part 4 was not started",
                       f"the claim: held as '{CLAIM}' before the enumeration and before parts 1, 2; no longer held as '{CLAIM}' at the end "
                       "(Tools/stage status: STAGE FREE); not released (no --release)\n"))


@pin("the guard refusing before a part: no further part, INCOMPLETE, asked once and never again")
def run_guard_refuses(bench):
    world = bench.world()
    world.put("guard.refuses", "4")
    return first(stops_before(world, 5, 3, "Tools/WalkKit/guard.sh --author refused (exit 4: GUARD: HID idle 0s"),
                 differs(world.got("order").count("guard "), 4, "times the guard was asked"))


@pin("the guard is asked only once the last host is gone and the quiet has passed")
def run_guard_waits(bench):
    world = bench.world()
    world.shapes({}, {1: {"leave_app": 0.6}})
    code = world.run()
    asked = [float(line.split()[1]) for line in world.got("order").splitlines() if line.startswith("guard")]
    gone = float(world.got("app.gone") or "inf")
    return first(differs((code, len(asked)), (0, 5), "exit and times the guard was asked"),
                 None if asked[2] - gone >= 0.14 else f"asked {asked[2] - gone:.3f} s after the host was gone")


@pin("a host that does not go away: no further part, INCOMPLETE, its pid named and never signalled")
def run_app_left(bench):
    world = bench.world()
    world.shapes({}, {2: {"leave_app": 20}})
    seen = stops_before(world, 5, 3, "a process still runs the built app 1 s after part 2 (pid ")
    pid = int(world.got("app.pid") or 0)
    alive = subprocess.run(["ps", "-o", "pid=", "-p", str(pid)], capture_output=True, text=True).stdout.strip()
    if alive:
        os.killpg(pid, signal.SIGKILL)
    ended = bench.world()
    ended.shapes({}, {4: {"leave_app": 20}})
    seen = [seen, wants(world.result, f"(pid {pid}; not signalled)"), None if alive else "it was signalled",
            None if "left running" not in world.result else "the process is named twice", differs(ended.run("--release"), 0, "exit, left by the last part")]
    pid = int(ended.got("app.pid") or 0)
    if subprocess.run(["ps", "-o", "pid=", "-p", str(pid)], capture_output=True, text=True).stdout.strip():
        os.killpg(pid, signal.SIGKILL)
    return first(*seen, wants(ended.result, f"\nleft running: a process still runs the built app 1 s after part 4 (pid {pid}; not signalled)\n",
                              f"; released over a process that still runs the built app (pid {pid})\n"))


@pin("told to stop while it waits for a host to go away: no further part, and the process is still named, never signalled")
def run_told_while_waiting(bench):
    world = bench.world(HOST_GONE_SECONDS=20)
    world.shapes({}, {1: {"leave_app": 30}})
    child = subprocess.Popen([sys.executable, str(world.folder / "Tools/hosted-run-parts"), *world.run_arguments()], cwd=world.app,
                             env=world.env, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
    waited = time.monotonic()
    while "part 1 ended" not in world.got("order") and time.monotonic() - waited < 30:
        time.sleep(0.02)
    time.sleep(1.2)
    child.send_signal(signal.SIGTERM)
    world.said = child.communicate(timeout=60)[0]
    pid = int(world.got("app.pid") or 0)
    alive = subprocess.run(["ps", "-o", "pid=", "-p", str(pid)], capture_output=True, text=True).stdout.strip()
    if alive:
        os.killpg(pid, signal.SIGKILL)
    return first(differs((child.returncode, world.parts_run(), bool(alive)), (143, [1], True), "exit, parts, process alive"),
                 wants(world.result, "part 2 of 4 — NOT STARTED — told to stop (TERM) after part 1\n"),
                 None if re.search(rf"^left running: a process still runs the built app \d+ s after part 1 \(pid {pid}; not signalled\)$",
                                   world.result, re.M) else "the process is not named: " + world.result[-700:])


@pin("products that change under the run: the part they changed under is INCOMPLETE, and no further part starts")
def run_products_change(bench):
    world = bench.world()
    world.shapes({}, {2: {"rebuild": True}})
    return first(stops_before(world, 5, 3, "the products are not the ones enumerated: checksum "),
                 wants(world.result, "part 2 of 4 — INCOMPLETE — the products changed around it", "NOT the same around every part"))


@pin("products that cannot be read are never shown to be the ones enumerated: at the start they refuse the run; under a part, that "
     "part is INCOMPLETE and no further one starts; for a part run by hand, INCOMPLETE; two readings that failed never agree")
def run_products_unread(bench):
    start = bench.world()
    start.shapes({}, {2: {"rebuild": True}})
    helper_of(start.folder).chmod(0)
    seen = [differs((start.run("--release"), start.parts_run()), (70, []), "exit and parts, a file unreadable from the start"),
            wants(start.said, "REFUSED (70) — the products cannot be checksummed (unreadable: Permission denied: ", "nothing was started"),
            wants(start.stage("status"), f"STAGE HELD by '{CLAIM}'"), "it made the folder" if start.evidence.exists() else None]
    under = bench.world()
    under.shapes({}, {2: {"blind": True}})
    seen += [stops_before(under, 5, 3, "the products cannot be checksummed, so nothing shows they are the ones enumerated (unreadable: "),
             wants(under.result, "part 2 of 4 — INCOMPLETE — the products could not be checksummed around it (unreadable: ",
                   "NOT the same around every part")]
    hand = bench.world()
    hand.put("guard.refuses", "5")
    seen.append(differs(hand.run(), 5, "RUN's exit"))
    helper_of(hand.folder).chmod(0)
    subprocess.run(["/bin/zsh", str(hand.evidence / "plan/part-4.command")], env=hand.env, cwd="/", capture_output=True)
    seen += [differs(hand.tool("check", hand.evidence), 5, "CHECK's exit, a part by hand"),
             wants(hand.said, "RUN did not see it end, and the products cannot be checksummed, so nothing shows ")]

    def never_read(state):
        for reading, names in ((state["products"], ["checksum"]), *((ran, ["before", "after"]) for ran in state["parts"].values())):
            reading.update({name: "unreadable: Permission denied: helper" for name in names})
    return first(*seen, checks({}, 5, "part 1 of 4 — INCOMPLETE — the products could not be checksummed around it", state=never_read)(bench))


@pin("a commit in the checkout under the run: no further part, INCOMPLETE, both commits named; the part it came under keeps its reading")
def run_tree_moves(bench):
    world = bench.world(git=True)
    world.shapes({}, {1: {"commit": True}})
    seen = stops_before(world, 5, 2, f"the checkout is not at the commit enumerated: {world.tree.split()[0]} then, ")
    return first(seen, wants(world.result, f"{json.loads(world.got('facts.json'))['tree'].split()[0]} now", "part 1 of 4 — GREEN (0)",
                             f"tree: {world.tree} (the same in every part)"))


@pin("told to stop: TERM reaches its own hosted-run or its own enumeration and nothing else, no later part, 143, and a result")
def run_told_to_stop(bench):
    seen = []
    for during in ("part 2", "the enumeration"):
        world = bench.world()
        world.shapes({}, {2: {"wait": 4}})
        world.put("enumeration.how", "late" if during == "the enumeration" else "plain")
        bystander = named_process(world.folder / "Tools/hosted-run", f"trap 'print TERM bystander >> {world.folder}/signals' TERM; "
                                  "for i in {1..300}; do sleep 0.1; done")
        child = subprocess.Popen([sys.executable, str(world.folder / "Tools/hosted-run-parts"), *world.run_arguments()], cwd=world.app,
                                 env=world.env, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
        waited = time.monotonic()
        while not world.got("waiting" if during == "part 2" else "xcodebuild.calls") and time.monotonic() - waited < 30:
            time.sleep(0.02)
        time.sleep(0.2)
        child.send_signal(signal.SIGTERM)
        world.said = child.communicate(timeout=60)[0]
        alive = bystander.poll() is None
        if alive:
            end(bystander)
        signals = world.got("signals").split()[:2] + world.got("signals").split()[3:]
        own = "hosted-run" if during == "part 2" else "xcodebuild"
        seen += [differs(child.returncode, 143, f"exit in {during}"), differs((signals, alive), (["TERM", own], True), "signals, bystander alive"),
                 differs(world.parts_run(), [1, 2] if during == "part 2" else [], f"parts, told in {during}"),
                 wants(world.result, "INCOMPLETE (5)", "told to stop (TERM)", during, "hosted-run-parts exit: 143\n")]
    return first(*seen)


@pin("a part Tools/hosted-run refuses to start: the later parts still run, INCOMPLETE, its exit said")
def run_part_refused(bench):
    world = bench.world()
    world.shapes({}, {2: {"refuses": True}})
    return first(differs((world.run(), world.parts_run()), (5, [1, 2, 3, 4]), "exit and parts"),
                 wants(world.result, "part 2 of 4 — INCOMPLETE — Tools/hosted-run ended 71 and its folder is not here",
                       "no verdict: 11 enumerated tests have no result; part 2 INCOMPLETE"))


@pin("evidence that cannot be read at the end still leaves a result file, INCOMPLETE")
def run_unread_evidence(bench):
    world = bench.world()
    world.shapes({}, {4: {"spoil": True}})
    return first(differs(world.run(), 5, "exit"), wants(world.result, "VERDICT: INCOMPLETE (5) — the evidence cannot be read: ",
                                                        "hosted-run-parts exit: 5\n"))


@pin("a list of more than twenty names is cut in the result, with its count, and whole in missing.txt")
def run_long_list(bench):
    world, dropped = bench.world(), names_of(EVERYWHERE)
    world.shapes({k: {"drop": names_of(LISTS[k - 1]) + dropped} for k in (2, 3)})
    code, kept = world.run(), world.evidence / "missing.txt"
    names = [line for line in (kept.read_text() if kept.exists() else "").splitlines() if line.startswith("  VariorumTests/")]
    return first(differs((code, len(names), len(set(names))), (5, 32, 32), "exit and names in missing.txt"),
                 wants(world.result, " … and 12 more (the run wrote them all to missing.txt)\n"),
                 differs(bench.check(world.evidence), (5, world.result), "CHECK of the same folder"))


@pin("the claim: untouched without --release; with it released once, after green, red and a stop, and never another's")
def run_release(bench):
    seen = []
    for release, shapes, acts, code in ((False, {}, {}, 0), (True, {}, {}, 0), (True, {2: {"answers": {"CamelTests/t1()": "Failed"}}}, {}, 1),
                                        (True, {}, {4: {"rebuild": True}}, 5), (True, {}, {2: {"hand_over": OTHER}}, 5)):
        world = bench.world()
        world.shapes(shapes, acts)
        log = world.got("home/.variorum/stage.log")
        got, others = world.run(*(["--release"] if release else [])), "hand_over" in acts.get(2, {})
        now, added = world.stage("status"), world.got("home/.variorum/stage.log")[len(log):]
        seen.append(differs(got, code, "exit"))
        if others:
            seen += [wants(now, f"STAGE HELD by '{OTHER}'"), "forced" if "FORCED" in added else None]
        elif release:
            seen += [differs((now, added.count(f"RELEASED  who={CLAIM}")), ("STAGE FREE", 1), "the stage and its releases"),
                     wants(world.result, f"Tools/stage release --who {CLAIM} (exit 0): STAGE RELEASED")]
        else:
            seen += [wants(now, f"STAGE HELD by '{CLAIM}'"), differs(added, "", "the stage's log")]
    world = bench.world()
    world.put("enumeration.how", "failed")
    seen += [differs((world.run("--release"), world.stage("status")), (74, "STAGE FREE"), "exit and stage after a refused enumeration")]
    return first(*seen)


@pin("with the REAL Tools/hosted-run: a green run reads green")
def run_real_green(bench):
    world = bench.world(real=True, git=True)
    code = world.run()
    return first(differs(code, 0, "exit"), wants(world.result, GREEN_SUMMARY, f"tree: {world.tree} (the same in every part)",
                                                 "restarts 0; new crash reports 0; Variorum instances at the end: "))


@pin("with the REAL Tools/hosted-run and Tools/active-host: each part's line passes both, and xcodebuild is asked for the part's "
     "own types, the alarm, the hold and the close, each once")
def run_real_road(bench):
    world = bench.world(real="road")
    code = world.run()
    asked = [sorted(named_in(line.split())) for line in world.got("xcodebuild.calls").splitlines() if "-enumerate-tests" not in line]
    return first(differs((code, asked), (0, [sorted(part + EVERYWHERE) for part in LISTS]), "exit and types asked for"),
                 wants(world.result, "the command's exit: 90 (by itself)"),
                 "it brought something forward" if "set frontmost" in world.got("osascript.calls") else None)


@pin("with the REAL Tools/hosted-run: a part stopped after its verdict with no readable bundle is INCOMPLETE, though its log reads GREEN")
def run_real_hang(bench):
    world = bench.world(real=True)
    world.shapes({4: {"unreadable": True}})
    world.put("hang", "part-4")
    code = world.run()
    return first(differs(code, 5, "exit"), wants(world.got("signals"), "TERM xcodebuild"),
                 wants(world.result, "part 4 of 4 — INCOMPLETE — its results cannot be read by name (the result bundle: \"",
                       "its own word was GREEN, read from the console log, which names no suites", "  HANG AFTER THE VERDICT",
                       "no result: 8 tests, all of part 4's own (the instruments too, in that part)\n",
                       "INCOMPLETE (5) — no verdict: 8 enumerated tests have no result; part 4 INCOMPLETE\n"))


@pin("a part never started, run by hand from its written line, completes the run; on other products it does not")
def run_by_hand(bench):
    seen = []
    for rebuilt in (False, True):
        world = bench.world()
        world.put("guard.refuses", "5")
        seen.append(differs(world.run(), 5, "RUN's exit"))
        if rebuilt:
            beside_a_run(world.folder, 4, {"rebuild": True})
        subprocess.run(["/bin/zsh", str(world.evidence / "plan/part-4.command")], env=world.env, cwd="/", capture_output=True)
        code = world.tool("check", world.evidence)
        seen += [differs(code, 5, "CHECK's exit on other products"), wants(world.said, "the products are not the ones enumerated")] if rebuilt \
            else [differs(code, 0, "CHECK's exit"), wants(world.said, "part 4 of 4, run by hand — GREEN (0)", GREEN_SUMMARY)]
    return first(*seen)


def by_hand(world, *parts):
    """The parts' own written lines, each run as a person would type it."""
    for k in parts:
        subprocess.run(["/bin/zsh", str(world.evidence / f"plan/part-{k}.command")], env=world.env, cwd="/", capture_output=True)


@pin("CHECK sends nobody to a file that does not hold the list: no missing.txt, or one of an older list, and it prints every name")
def check_long_list(bench):
    seen, failing = [], lambda parts: {k: {"answers": {n: "Failed" for n in names_of(LISTS[k - 1])}} for k in parts}
    for older in (False, True):
        world = bench.world()
        world.put("guard.refuses", "" if older else "3")
        world.shapes({k: {"drop": names_of(LISTS[k - 1] + EVERYWHERE)} for k in (2, 3)} if older else {})
        again = (2, 3) if older else (2, 3, 4)
        seen += [differs((world.run(), world.parts_run()), (5, [1, 2, 3, 4] if older else [1]), "RUN's exit and parts"),
                 differs((world.evidence / "missing.txt").exists(), older, "a missing.txt from RUN")]
        for k in again if older else ():
            (world.evidence / f"part-{k}").rename(world.evidence / f"part-{k}.aside-1")
        world.shapes(failing(again))
        by_hand(world, *again)
        before = contents(world.evidence)
        code = world.tool("check", world.evidence)
        line = next((l for l in world.said.splitlines() if l.startswith("failed: ")), "")
        absent = [n for k in again for n in names_of(LISTS[k - 1]) if f"VariorumTests/{n} (part {k})" not in line]
        seen += [differs((code, absent), (1, []), "CHECK's exit and the failed names it leaves out"),
                 "it names missing.txt" if "missing.txt" in world.said else None, "it wrote" if contents(world.evidence) != before else None]
    return first(*seen)


def claim_line(text):
    return next((l for l in text.splitlines() if l.startswith("the claim: ")), "no claim line")


@pin("the claim's line vouches for what RUN asked the stage about, part by part, and says of a part run by hand that it was not asked for")
def run_claim_line(bench):
    asked = f"the claim: held as '{CLAIM}' before the enumeration, before "
    ends, seen = " and at the end; not released (no --release)", []
    world = bench.world()
    world.put("guard.refuses", "4")
    world.run()
    seen.append(differs(claim_line(world.result), asked + "parts 1, 2" + ends, "RUN's line"))
    by_hand(world, 3, 4)
    seen += [differs(world.tool("check", world.evidence), 0, "CHECK's exit"),
             differs(claim_line(world.said), asked + "parts 1, 2" + ends + "; parts 3, 4 were run by hand, and this script did not ask the "
                     "stage for them", "CHECK's line")]
    world = bench.world()
    world.shapes({2: {"no_close": True}})
    world.run()
    (world.evidence / "part-2").rename(world.evidence / "part-2.aside-1")
    world.shapes({})
    by_hand(world, 2)
    seen += [differs(world.tool("check", world.evidence), 0, "CHECK's exit, a part run again"),
             differs(claim_line(world.said), asked + "parts 1, 2, 3, 4" + ends + "; part 2 was run by hand, and this script did not ask the "
                     "stage for it", "CHECK's line, a part run again")]
    world = bench.world()
    world.shapes({}, {2: {"refuses": True}})
    seen.append(differs(world.run(), 5, "RUN's exit, a part refused"))
    world.shapes({}, {})
    by_hand(world, 2)
    seen += [differs(world.tool("check", world.evidence), 0, "CHECK's exit, a refused part run by hand"),
             wants(world.said, "part 2 of 4, run by hand — GREEN (0)"),
             differs(claim_line(world.said), asked + "parts 1, 2, 3, 4" + ends + "; part 2 was run by hand, and this script did not ask the "
                     "stage for it", "CHECK's line, a refused part run by hand")]
    early = bench.world()
    early.put("guard.refuses", "2")
    early.run()
    return first(*seen, differs(claim_line(early.result), f"the claim: held as '{CLAIM}' before the enumeration" + ends, "the line with no part started"))


def contents(folder):
    return {str(p.relative_to(folder)): (p.stat().st_mtime_ns, p.read_bytes() if p.is_file() else None) for p in folder.rglob("*")}


@pin("CHECK prints the result file's own bytes and writes nothing")
def check_same_text(bench):
    world, seen = bench.world(), []
    world.shapes({2: {"answers": {"CamelTests/t3()": "Failed"}}, 4: {"unreadable": True}})
    code, refused = world.run(), bench.world()
    refused.put("enumeration.how", "failed")
    refused.run()
    for folder, want, text in ((world.evidence, code, world.result), (bench.green.evidence, 0, bench.green.result),
                               (refused.evidence, 74, refused.result)):
        before = contents(folder)
        seen += [differs(bench.check(folder), (want, text), "CHECK"), "it wrote" if contents(folder) != before else None]
    return first(differs(code, 5, "RUN's exit"), *seen)


def checks(shapes, code, *pieces, state=None):
    def holds(bench):
        got, text = bench.check(bench.evidence(shapes, state))
        return first(differs(got, code, "exit"), wants(text, *pieces))
    return holds


def add(name, what, *cases):
    PINS[name] = (what, lambda bench: first(*(case(bench) for case in cases)))


add("check-missing", "a suite dropped whole, one test dropped above every count floor, a part never started: INCOMPLETE, named",
    checks({3: {"drop": ["FoxTests/one()"]}}, 5, "part 3 of 4 — INCOMPLETE — 1 of its 16 tests have no result",
           "no result: VariorumTests/FoxTests/one() (part 3)\n", "41 tests enumerated, 40 with a result",
           "no verdict: 1 enumerated test has no result; part 3 INCOMPLETE"),
    checks({2: {"drop": names_of(["SkippedTests"])}}, 5, "no result: VariorumTests/SkippedTests/one() (part 2), VariorumTests/SkippedTests/two() (part 2)\n"),
    lambda bench: never_started(bench))


def never_started(bench):
    folder = bench.evidence(state=lambda state: state["parts"].pop("4"))
    shutil.rmtree(folder / "part-4")
    code, text = bench.check(folder)
    return first(differs(code, 5, "exit"), wants(text, "part 4 of 4 — NOT STARTED", "no result: 8 tests, all of part 4's own",
                                                 "no verdict: 8 enumerated tests have no result"))


add("check-doubled", "a test with results in two parts, or run more than once inside one: INCOMPLETE, named",
    checks({3: {"extra": {"ZebraTests/one()": "Passed"}}}, 5, "more than one result: VariorumTests/ZebraTests/one() (parts 1, 3)\n",
           "a result in a part it was not planned for: VariorumTests/ZebraTests/one() (part 3)", "1 test has more than one result"),
    checks({3: {"again": ["FoxTests/one()"]}}, 5, "more than one result: VariorumTests/FoxTests/one() (more than once in part 3)\n"),
    checks({3: {"twice": ["FoxTests/one()"]}}, 5, "more than one result: VariorumTests/FoxTests/one() (more than once in part 3)\n"))
add("check-unlisted", "a result for a test the enumeration does not list: INCOMPLETE, named",
    checks({1: {"extra": {"GhostTests/one()": "Passed"}}}, 5, "a result and not in the enumeration: VariorumTests/GhostTests/one() (part 1)\n",
           "1 result is for tests the enumeration does not list"))
add("check-instrument-missing", "an instrument absent from one part: INCOMPLETE, though it ran in the others",
    checks({3: {"drop": ["ActiveHostCloseTests/closes()"]}}, 5, "no result: VariorumTests/ActiveHostCloseTests/closes() (part 3)\n",
           "every one with a result", "no verdict: 1 instrument test has no result in a part"))
add("check-unknown-result", "a case whose result is unknown, or that has none, has no result",
    checks({2: {"answers": {"CamelTests/t2()": "unknown"}}}, 5, "no result: VariorumTests/CamelTests/t2() (part 2)\n"),
    checks({2: {"answers": {"CamelTests/t2()": None}}}, 5, "no result: VariorumTests/CamelTests/t2() (part 2)\n"))
add("check-zero", "a part whose tests all skipped is ZERO EXECUTED",
    checks({4: {"answers": {n: "Skipped" for n in names_of(LISTS[3] + EVERYWHERE)}}}, 2, "part 4 of 4 — ZERO EXECUTED (2) — KiwiTests"))
add("check-crash-complete", "a crashed host whose bundle holds every test once is HOST CRASH, and its line is said to be the restarted host's",
    checks({3: {"answers": {"GolfTests/one()": "Failed"}, "crash": True, "line": "✔ Test run with 4 tests in 2 suites passed after 0.5 seconds."}},
           3, "part 3 of 4 — HOST CRASH (3) — EchoTests", "  HOST CRASH MARK - ", "by name: 16 of 16 with one result",
           "covers only the restarted host, and so does its graph table line (pid 5003; the hold was pid 4103)", "every one with a result"))
add("check-outside-issue", "an issue outside every test is RED, quoted",
    checks({1: {"outside": True}}, 1, "part 1 of 4 — RED (1)", "  FAILURE - an issue recorded outside every test"))
add("check-never-in-front", "a part whose log holds no close line is INCOMPLETE",
    checks({2: {"no_close": True}}, 5, "part 2 of 4 — INCOMPLETE — its log shows no ACTIVE-HOST|CLOSE line", "no verdict: part 2 INCOMPLETE"))
add("check-incomplete-names-its-red", "a part that is itself INCOMPLETE and read RED or HOST CRASH is named so in the summary; one that read neither is not",
    checks({3: {"answers": {"GolfTests/one()": "Failed"}, "crash": True, "drop": ["AardvarkTests/one()"]}}, 5,
           "VERDICT: INCOMPLETE (5) — no verdict: 1 enumerated test has no result; part 3 INCOMPLETE — besides: part 3 read HOST CRASH\n"),
    checks({2: {"answers": {"CamelTests/t3()": "Failed"}, "unreadable": True}}, 5, "failed: none; not read by name in part 2\n",
           "failed 0 (not read by name in part 2),", "part 2 INCOMPLETE — besides: part 2 read RED\n"),
    checks({2: {"answers": {"CamelTests/t3()": "Failed"}, "no_close": True}}, 5, "failed: VariorumTests/CamelTests/t3() (part 2)\n",
           "VERDICT: INCOMPLETE (5) — no verdict: part 2 INCOMPLETE — besides: part 2 read RED\n"),
    checks({2: {"no_close": True}}, 5, "failed: none\n", "VERDICT: INCOMPLETE (5) — no verdict: part 2 INCOMPLETE\n"))
add("check-total-floor", "every part over its floor and the total under: ZERO EXECUTED",
    checks({k: {"answers": {n: "Skipped" for n in skipped}} for k, skipped in (
        (1, ["ZebraTests/one()", "OtterTests/one()"]), (2, ["CamelTests/t1()", "CamelTests/t2()"]),
        (3, ["EchoTests/one()", "EchoTests/two()"]), (4, ["KiwiTests/one()", "KiwiTests/two()"]))}, 2,
           "part 1 of 4 — GREEN", "part 2 of 4 — GREEN", "part 3 of 4 — GREEN", "part 4 of 4 — GREEN",
           "executed 30 of at least 35 (9 + 12 + 14 + 10 - 15), skipped 11", "VERDICT: ZERO EXECUTED (2) — 30 executed in all, under the 35 asked for"))
add("check-counts-disagree", "the driver's names and Tools/assert-tests-ran's counts differ: INCOMPLETE",
    checks({2: {"other_reading": {"CamelTests/t1()": "Expected Failure"}}}, 5, "part 2 of 4 — INCOMPLETE — the two readings differ: "))
add("check-verdict-written", "a verdict that is no longer the one Tools/hosted-run wrote: INCOMPLETE",
    checks({2: {"wrote": 1}}, 5, "part 2 of 4 — INCOMPLETE — Tools/hosted-run wrote RED, and it now reads GREEN"))
add("check-line-disagrees", "the run's own line and its bundle count differently, with no restart: INCOMPLETE",
    checks({1: {"line": "✔ Test run with 12 tests in 9 suites passed after 1.2 seconds."}}, 5,
           "part 1 of 4 — INCOMPLETE — the run's own line counts 12 tests and 0 known issues, and its bundle 11 and 0"))
add("check-trees-differ", "two parts on two trees: INCOMPLETE",
    checks({3: {"tree": "0a1b2c3d4 — clean"}}, 5, "0a1b2c3d4 — clean (part 3)", "no verdict: the parts are not of one tree"))
add("check-other-products", "a part on another run file, or one the products changed under: INCOMPLETE",
    checks({}, 5, "part 2 of 4 — INCOMPLETE — the products changed around it", state=lambda state: state["parts"]["2"].update(after="0" * 64)),
    lambda bench: other_run_file(bench))


def other_run_file(bench):
    folder = bench.evidence()
    meta = folder / "part-1/meta.txt"
    meta.write_text(meta.read_text().replace("Variorum_made-up.xctestrun", "Other.xctestrun"))
    code, text = bench.check(folder)
    return first(differs(code, 5, "exit"), wants(text, "part 1 of 4 — INCOMPLETE — it ran on another run file"))


@pin("every pair of verdicts gives the worse one, whichever part it is in")
def check_worst(bench):
    kinds = [(0, lambda n: {}), (1, lambda n: {"answers": {n: "Failed"}}), (2, lambda n: {"answers": {m: "Skipped" for m in every}}),
             (3, lambda n: {"answers": {n: "Failed"}, "crash": True}), (5, lambda n: {"no_close": True})]
    every, seen = names_of(TESTS), []
    for (a, one), (b, two) in itertools.product(kinds, kinds):
        code, _ = bench.check(bench.evidence({1: one("ZebraTests/one()"), 4: two("KiwiTests/one()")}))
        seen.append(differs(code, max(a, b), f"exit of {a} in part 1 and {b} in part 4"))
    return first(*seen)


add("check-summary", "every number of the summary, worked out by hand: failures in three parts, one test's in two, known issues from the bundles",
    checks({1: {"answers": {"ZebraTests/one()": "Failed", "ActiveHostCloseTests/closes()": "Failed"}},
            2: {"answers": {"CamelTests/t1()": "Skipped", "ActiveHostCloseTests/closes()": "Failed"}, "known": {"CamelTests/each(_:)": 4}},
            3: {"answers": {"GolfTests/one()": "Failed"}, "crash": True, "line": "✔ Test run with 4 tests in 2 suites passed after 0.5 seconds."}},
           3, "failed: VariorumTests/ActiveHostCloseTests/closes() (parts 1, 2), VariorumTests/GolfTests/one() (part 3), VariorumTests/ZebraTests/one() (part 1)\n",
           "41 tests enumerated, every one with a result, none twice (the 5 instruments run in every part: 15 repeats taken out); "
           "executed 37 of at least 35 (11 + 13 + 16 + 12 - 15), skipped 4, expected failures 2, failed 3, known issues 6; thin margin: none; "
           "VERDICT: HOST CRASH (3) — part 1 RED; part 2 RED; part 3 HOST CRASH\n"))
add("check-margin", "over half the ceiling is named, what the compressor holds added to it; a table not read is named",
    checks({3: {"table": (602.4, 0)}}, 0, "thin margin: part 3 (602.4 of 1,024 MiB in use; take more parts next time); VERDICT: GREEN"),
    checks({2: {"table": (412.0, 101.5)}}, 0, "thin margin: part 2 (513.5 of 1,024 MiB in use, 101.5 of them held by the compressor; "),
    checks({2: {"table": (512.0, 0)}}, 0, "thin margin: none; VERDICT"),
    checks({1: {"table_line": "graph table: not read — no map entry begins at the table's base 0x1 (macOS 27.0.1)"}}, 0,
           "  graph table: not read — no map entry", "thin margin: none; the table was not read in part 1; VERDICT"))


@pin("a folder set aside is listed whatever its name; one that read RED or HOST CRASH still counts, by either reading; one that gave none does not")
def check_set_aside(bench):
    seen, red = [], {"answers": {"KiwiTests/one()": "Failed"}}
    for name, shape, code, words in (
            ("part-4.aside-1", red, 1, "RED — it read RED, and that still counts"),
            ("an old one", dict(red, unreadable=True), 1, "and that still counts"),
            ("part-4.aside-2", dict(red, crash=True), 3, "HOST CRASH — it read HOST CRASH, and that still counts"),
            ("part-4.aside-3", {"unreadable": True}, 0, "it does not count"), ("part-4.aside-4", {"no_close": True}, 0, "it does not count"),
            ("part-4.aside-5", {"wrote": 1, "unreadable": True}, 1, "and that still counts")):
        folder = bench.evidence()
        bench.part(folder / name, 4, shape)
        got, text = bench.check(folder)
        line = next((l for l in text.splitlines() if l.startswith(f"set aside: {name} — ")), "")
        seen += [differs(got, code, f"exit with {name}"), wants(line, words), wants(text, "part 4 of 4 — GREEN (0)", "failed 0,"),
                 wants(text, f"{name}, set aside, read ") if code else None]
    return first(*seen)


@pin("a folder set aside whose only failing tests are the in-front road's own does not count once its part has been run again: listed, its "
     "close line quoted, the summary says so; with another failing test, a crash, an issue outside every test, no names or no second run, it counts")
def check_lost_front(bench):
    close, hold, words = "ActiveHostCloseTests/closes()", "ActiveHostHoldTests/holds()", "active since 06:35:21.301 (586 s); 3 event(s); verdict: 1 failure(s)"
    lost = {"answers": {close: "Failed"}, "close": words}
    counts, forgiven = "it read RED, and that still counts", "RED — lost the front; run again, so it does not count\n"
    never_again = lambda folder: shutil.rmtree(folder / "part-4")
    seen = []
    for name, shape, before, code, line, ending in (
            ("part-4.aside-1", lost, None, 0, forgiven, "VERDICT: GREEN (0) — part 4 was run again: part-4.aside-1 lost the front\n"),
            ("part-4.aside-1", dict(lost, answers={hold: "Failed", close: "Failed"}), None, 0, forgiven, "part-4.aside-1 lost the front\n"),
            ("part-4.aside-1", dict(lost, answers={close: "Failed", "KiwiTests/one()": "Failed"}), None, 1, counts, "part-4.aside-1, set aside, read RED\n"),
            ("part-4.aside-1", dict(lost, crash=True), None, 3, "it read HOST CRASH, and that still counts", "set aside, read HOST CRASH\n"),
            ("part-4.aside-1", dict(lost, outside=True), None, 1, counts, "part-4.aside-1, set aside, read RED\n"),
            ("part-4.aside-1", dict(lost, unreadable=True), None, 1, counts, "part-4.aside-1, set aside, read RED\n"),
            ("an old one", lost, None, 1, counts, "an old one, set aside, read RED\n"),
            ("part-4.aside-1", lost, never_again, 5, counts, "part 4 INCOMPLETE — besides: part-4.aside-1, set aside, read RED\n"),
            ("part-4.aside-1", lost, lambda folder: bench.part(folder / "part-4", 4, lost), 1, forgiven,
             "VERDICT: RED (1) — part 4 RED; part 4 was run again: part-4.aside-1 lost the front\n")):
        folder = bench.evidence()
        bench.part(folder / name, 4, shape)
        if before:
            before(folder)
        got, text = bench.check(folder)
        block = text.partition(f"set aside: {name} — ")[2].partition("\n\n")[0] + "\n"
        seen += [differs(got, code, f"exit with {name}, {shape}"), wants(block, line), wants(text, ending),
                 wants(block, f"\n  ACTIVE-HOST|CLOSE pid=4104 {words}\n", "failed there: VariorumTests/") if line is forgiven else None]
    return first(*seen)


@pin("a folder set aside is read by its own bundle, never by the one that stands at its old path now")
def check_aside_reads_its_own(bench):
    folder = bench.evidence({4: {"answers": {"KiwiTests/one()": "Failed"}}})
    bench.part(folder / "part-4.aside-1", 4, {"told": True, "unreadable": True})
    log = folder / "part-4.aside-1/console.log"
    log.write_text(log.read_text().replace("/part-4.aside-1/", "/part-4/"))
    code, text = bench.check(folder)
    return first(differs(code, 1, "exit"), wants(text, "set aside: part-4.aside-1 — INCOMPLETE — it was told to stop before it ended; ",
                                                 "VERDICT: RED (1) — part 4 RED\n"))


@pin("evidence moved whole, its old place gone, reads as it did")
def check_moved(bench):
    folder = bench.evidence()
    for log in folder.glob("part-*/console.log"):
        log.write_text(log.read_text().replace(str(folder), "/nowhere/whole"))
    code, text = bench.check(folder)
    return first(differs(code, 0, "exit"), wants(text, GREEN_SUMMARY))


@pin("a run whose driver was killed in part 3: CHECK reads what is there and gives no verdict")
def check_run_killed(bench):
    def killed(state):
        state["parts"].pop("4")
        state["parts"]["3"] = {n: state["parts"]["3"][n] for n in ("started", "before")}
    folder = bench.evidence(state=killed)
    shutil.rmtree(folder / "part-4")
    (folder / "part-3/result.txt").unlink()
    code, text = bench.check(folder)
    return first(differs(code, 5, "exit"), wants(
        text, "part 3 of 4 — INCOMPLETE — Tools/hosted-run did not finish in it (no result.txt)",
        "part 4 of 4 — NOT STARTED — the run ended before it", "no verdict: 8 enumerated tests have no result; part 3 INCOMPLETE; part 4 was not started"))


@pin("a run RUN started and nobody can show any more: INCOMPLETE")
def check_run_gone(bench):
    folder = bench.evidence({4: {"start": "another time"}})
    code, text = bench.check(folder)
    return first(differs(code, 5, "exit"), wants(text, "part 4 of 4, run by hand — GREEN (0)", "no verdict: the run of part 4 that started "))


# --- the mutants ------------------------------------------------------------------------------------------------------
OF_THE_NAMES = ("self.code = ran.returncode if ran.returncode in WORDS else None",
                "self.code = RED if self.number(\"Failed\") and not self.log.count(\"unexpected exit\") else GREEN")
MUTANTS = [
    ("order-from-the-enumeration", [("ordered = in_run_order(own, placed)", "ordered = list(own)")], "plan-same-twice plan-run-order"),
    ("order-by-type-name", [('return sorted(types, key=lambda t: (placed.get(t, (os.fsencode(t + ".swift"), 0)), os.fsencode(t)))',
                             "return sorted(types)")], "plan-run-order"),
    ("cut-by-types", [("[len(enumeration.types[t]) for t in ordered]", "[1 for t in ordered]")], "plan-balance"),
    ("unplaced-dropped", [("ordered = in_run_order(own, placed)", "ordered = in_run_order([t for t in own if t in placed], placed)")], "plan-unplaced"),
    ("nested-named", [('self.types.setdefault(name.split("/")[1], [])', 'self.types.setdefault(name.partition("/")[2].rpartition("/")[0], [])')],
     "plan-nested"),
    ("alarm-once", [("for t in plan.lists[k - 1] + [ALARM])", "for t in plan.lists[k - 1] + [ALARM][k > 1:])")], "plan-instruments"),
    ("floor-shared-out", [("len(self.expected(k)) - self.skips_allowed)", "len(self.expected(k)) - self.skips_allowed // self.parts)")], "plan-floors"),
    ("proof-blind-to-missing", [('faults.append(f"{name} is in no part\'s list")', "pass")], "proof"),
    ("proof-blind-to-doubled", [('faults.append(f"{name} is in part {where[name]}\'s list and in part {k}\'s")', "pass")], "proof"),
    ("proof-blind-to-unknown", [('faults.append(f"{name} is in part {k}\'s list and not in the enumeration")', "pass")], "proof"),
    ("proof-unheeded", [("    if plan.faults:\n        raise", "    if False:\n        raise")], "proof"),
    ("errors-pass", [('if found.get("errors"):', "if False:")], "enum-errors"),
    ("two-plans-pass", [("or len(plans) != 1:", "or not plans:")], "enum-two-plans"),
    ("empty-passes", [("    if not names:\n        refuse(", "    if False:\n        refuse(")], "enum-empty"),
    ("disabled-passes", [("    if disabled:\n", "    if False:\n")], "enum-disabled"),
    ("other-target-passes", [("    if outside:\n", "    if False:\n")], "enum-other-target"),
    ("no-suite-passes", [("    if loose:\n", "    if False:\n")], "enum-no-suite"),
    ("twice-listed-passes", [("    if twice:\n", "    if False:\n")], "enum-twice-listed"),
    ("enumeration-unbounded", [("and time.monotonic() < limit:\n            time.sleep(POLL_SECONDS)\n        if child.poll()",
                                ":\n            time.sleep(POLL_SECONDS)\n        if child.poll()")], "enum-late"),
    ("enumeration-exit-unread", [("        if child.returncode:\n", "        if False:\n")], "enum-failed"),
    ("claim-unasked", [("    if not held:\n        raise", "    if False:\n        raise")], "run-refused"),
    ("guard-unasked", [("    if not clear:\n        raise", "    if False:\n        raise")], "run-refused"),
    ("running-app-unseen", [("    if running:\n", "    if False:\n")], "run-refused"),
    ("no-active-host", [('str(ACTIVE_HOST), "--", "xcodebuild"', '"xcodebuild"')], "run-line run-green"),
    ("not-a-gate-leg", [('"--targeted", "--gate", "--evidence"', '"--targeted", "--evidence"')], "run-line"),
    ("stop-at-the-first-red", [("            self.run_part(plan, k)\n",
                                "            self.run_part(plan, k)\n            if self.state['parts'][str(k)]['exit']:\n"
                                "                return self.stop('a part was not green')\n")], "run-red-goes-on run-crash-goes-on"),
    ("claim-asked-once", [("        if not held:\n            return", "        if False:\n            return")], "run-claim-lapses"),
    ("guard-asked-once", [("return None if clear else", "return None if True else")], "run-guard-refuses"),
    ("guard-asked-at-once", [("time.monotonic() + QUIET_SECONDS", "time.monotonic()")], "run-guard-waits"),
    ("app-left-ignored", [("        if left:\n            self.named = True\n            return left\n", "")], "run-app-left"),
    ("host-named-twice", [("            self.named = True\n", "")], "run-app-left"),
    ("refused-then-by-hand-unseen", [('("exit" in ran and ran.get("start") != part.started)', 'ran.get("start") not in (None, part.started)')],
     "run-claim-line"),
    ("host-at-the-end-unlooked-for", [("        if not self.named:\n", "        if False:\n")],
     "enum-leaves-a-host run-app-left run-told-while-waiting"),
    ("refusal-keeps-it-quiet", [('"no part was started", *state.get("notes", []),', '"no part was started",')], "enum-leaves-a-host"),
    ("stop-keeps-it-quiet", [("            *state.get(\"notes\", []),\n            f\"the claim: {state.get('claim_said', 'unread')}\", f\"hosted",
                              "            f\"the claim: {state.get('claim_said', 'unread')}\", f\"hosted")], "enum-leaves-a-host"),
    ("released-over-it-unsaid", [("if left and not ran.returncode else", "if False else")], "enum-leaves-a-host run-app-left"),
    ("products-unwatched", [("        if changed:\n            return changed\n", "")], "run-products-change"),
    ("unread-products-agree", [("return one == other and CHECKSUM.fullmatch(one) is not None", "return one == other"),
                               ("    if not CHECKSUM.fullmatch(checksum):\n        raise", "    if False:\n        raise")], "run-products-unread"),
    ("unread-products-start", [("    if not CHECKSUM.fullmatch(checksum):\n        raise", "    if False:\n        raise")], "run-products-unread"),
    ("unread-products-agree-in-check", [("return one == other and CHECKSUM.fullmatch(one) is not None", "return one == other")], "run-products-unread"),
    ("commits-unwatched", [("        if now != then:\n", "        if False:\n")], "run-tree-moves"),
    ("stop-ignored", [("self.signal = self.signal or number", "pass")], "run-told-to-stop"),
    ("always-releases", [("if not self.options.release:", "if False:")], "run-release"),
    ("never-releases", [("if not self.options.release:", "if True:")], "run-release"),
    ("release-forced", [('"release", "--who", name]', '"release", "--who", name, "--force"]')], "run-release"),
    ("log-accepted", [("        if self.unreadable:\n            word", "        if self.unreadable:\n            return\n            word"),
                      ("        if part.unreadable:\n            self.missing.append(", "        if part.unreadable:\n            return\n            self.missing.append(")],
     "run-real-hang"),
    ("hand-products-unread", [("            if changed:\n                part.why", "            if False:\n                part.why")],
     "run-by-hand run-products-unread"),
    ("missing-ignored", [("absent = [n for n in self.plan.expected(k) if part.results.get(n) is None]", "absent = []")], "check-missing"),
    ("part-not-started-ignored", [("never = [k for k in range(1, self.plan.parts + 1) if k not in self.parts]", "never = []")], "check-missing"),
    ("doubled-ignored", [("if len(seen) > 1 and name not in everywhere]", "if False]")], "check-doubled"),
    ("repetition-ignored", [('or under["Repetition"] > 1:', "or False:")], "check-doubled"),
    ("second-case-ignored", [('if name in self.results or under', "if under")], "check-doubled"),
    ("unlisted-ignored", [("strays = [n for n in part.results if n not in own and n not in instruments]", "strays = []")], "check-unlisted check-doubled"),
    ("instruments-once-is-enough", [("absent = [n for n in self.plan.expected(k)", "absent = [n for n in self.plan.own[k - 1]")], "check-instrument-missing"),
    ("unknown-counts", [('self.results[name] = result if result in EXECUTED + ("Skipped",) else None', 'self.results[name] = result or "Passed"')],
     "check-unknown-result"),
    ("verdict-from-names-alone", [OF_THE_NAMES, ("if self.written and self.wrote != self.code:", "if False:")],
     "check-zero check-crash-complete check-outside-issue"),
    ("front-unasked", [("        if not self.close:\n", "        if False:\n")], "check-never-in-front"),
    ("incomplete-hides-its-red", [('reasons += [f"part {k} read {WORDS[against]}"] if against is not None else []', "pass")],
     "check-incomplete-names-its-red"),
    ("failures-unread-unsaid", [('if part.unreadable)\n        unread', "if False)\n        unread")], "check-incomplete-names-its-red"),
    ("total-floor-unread", [('if self.executed < state["expect"]:', "if False:")], "check-total-floor"),
    ("first-verdict-wins", [("code = INCOMPLETE if voids else max(codes)", "code = next((c for c in codes if c), 0)")], "check-worst"),
    ("counts-unmatched", [("if mine != theirs and not self.repeated:", "if False:")], "check-counts-disagree"),
    ("written-verdict-unread", [("if self.written and self.wrote != self.code:", "if False:")], "check-verdict-written"),
    ("run-line-unread", [("if said != (self.cases, self.known):", "if False:")], "check-line-disagrees"),
    ("trees-unread", [("if len(commits) > 1:", "if False:")], "check-trees-differ"),
    ("part-products-unread", [('elif not all(same_products(ran[when], sealed) for when in ("before", "after")):', "elif False:")],
     "check-other-products run-products-unread"),
    ("run-file-unread", [('if self.state["products"]["path"] not in (field(part.meta, "products") or ""):', "if False:")], "check-other-products"),
    ("repeats-left-in", [("self.executed = sum(1 for results in ran.values() if results)", "self.executed = sum(len(r) for r in ran.values())")],
     "check-summary run-green"),
    ("known-issues-from-the-lines", [("self.known = sum(part.known for part in self.parts.values())",
                                      'self.known = sum(int((KNOWN.search(part.run_line or "") or [0, 0])[1]) for part in self.parts.values())')],
     "check-summary"),
    ("margin-unsaid", [('return self.in_use is not None and self.in_use > float(self.ceiling.replace(",", "")) / 2', "return False")], "check-margin"),
    ("compressor-left-out", [("self.in_use = float(use[2]) + self.held if use else None", "self.in_use = float(use[2]) if use else None")], "check-margin"),
    ("set-aside-ignored", [("        for reading in self.aside:\n", "        for reading in ():\n")], "check-set-aside"),
    ("lost-front-still-counts", [("against = None if reading.replaced else reading.counts_against", "against = reading.counts_against")],
     "check-lost-front"),
    ("any-red-is-a-lost-front", [("bool(failing) and failing <= set(ROAD) and", "bool(failing) and")], "check-lost-front"),
    ("lost-front-over-a-crash", [("failing <= set(ROAD) and self.counts_against == RED \\\n", "failing <= set(ROAD) \\\n"),
                                 ("            and all(FAILING_TESTS.fullmatch(line) for line in self.findings)\n", "\n")], "check-lost-front"),
    ("lost-front-over-an-outside-issue", [("            and all(FAILING_TESTS.fullmatch(line) for line in self.findings)\n", "            and True\n")],
     "check-lost-front"),
    ("lost-front-not-run-again", [("k if k in self.parts and reading.lost_the_front else None", "k if reading.lost_the_front else None")],
     "check-lost-front"),
    ("run-again-unsaid", [('            elif reading.replaced:\n                reasons.append', '            elif False:\n                reasons.append')],
     "check-lost-front"),
    ("aside-by-one-reading", [("codes = [c for c in (self.code, self.wrote) if c is not None]", "codes = [c for c in (self.code,) if c is not None]")],
     "check-set-aside"),
    ("aside-reads-its-successor", [("        if not moved:\n", "        if True:\n")], "check-aside-reads-its-own check-moved"),
    ("reading-failure-unsaid", [("        except Exception as error:\n            traceback.print_exc()\n            outcome",
                                 "        except KeyError as error:\n            traceback.print_exc()\n            outcome")], "run-unread-evidence"),
    ("lapse-unsaid", [('held += "" if stands else', 'held += "" if True else')], "run-claim-lapses"),
    ("parts-asked-unsaid", [('parts_named(list(self.state[\'parts\']))', "parts_named(range(1, self.state['parts_asked'] + 1))")],
     "run-claim-line run-claim-lapses"),
    ("by-hand-vouched-for", [("        if not hand:\n", "        if True:\n")], "run-claim-line"),
    ("long-list-lost", [("        if outcome.cut_lists:\n", "        if False:\n")], "run-long-list"),
    ("missing-file-taken-for-granted", [("and (self.kept is None or whole_list(title, names) in self.kept):", "and True:")], "check-long-list"),
    ("any-missing-file-will-do", [("or whole_list(title, names) in self.kept):", "or self.kept):")], "check-long-list"),
    ("kept-list-unread", [('        return (evidence / "missing.txt").read_text(encoding="utf-8")\n', '        return ""\n')], "run-long-list"),
    ("gone-run-unnoticed", [('if ran.get("start") and ran["start"] not in starts:', "if False:")], "check-run-gone"),
]


# --- the harness ------------------------------------------------------------------------------------------------------
def failures(text, names, folder, green):
    """The named pins against this text of the tool: what each saw when it does not hold."""
    seen = {}
    for name in names:
        bench = Bench(text, Path(folder) / name, green)
        try:
            seen[name] = PINS[name][1](bench)
        except Exception as error:
            seen[name] = f"{type(error).__name__}: {error}"
    return seen


def mutants_go_red(text, only, folder, green):
    survived = total = 0
    for name, pieces, want in MUTANTS:
        if only and name not in only:
            continue
        total += 1
        try:
            mutant = replaced(text, pieces)
            compile(mutant, name, "exec")
        except (LookupError, SyntaxError) as error:
            survived += 1
            print(f"NOT RED {name} — STALE: {error}", flush=True)
            continue
        seen = failures(mutant, want.split(), Path(folder) / f"mutant-{name}", green)
        green_still = [n for n, saw in seen.items() if saw is None]
        survived += bool(green_still)
        print(f"{'NOT RED' if green_still else 'RED'} {name} — " + (f"still passing: {' '.join(green_still)}" if green_still else f"red: {want}"), flush=True)
        if os.environ.get("PIN_SHOW"):
            print("".join(f"      {n}: {str(saw)[:600]}\n" for n, saw in seen.items()), end="")
    print(f"hosted-run-parts-pins: {total} mutants, {total - survived} red, {survived} not")
    return 1 if survived else 0


def escaped():
    """Whether the machine's real stage ever heard of this run's claims: every stage act above has a HOME of its own."""
    log = Path.home() / ".variorum" / "stage.log"
    text = log.read_text(errors="replace") if log.exists() else ""
    return CLAIM in text or OTHER in text


def main(arguments):
    if arguments[:1] == ["--stand-in"]:
        return {"hosted-run": stand_in_hosted_run, "xcodebuild": stand_in_xcodebuild}[arguments[1]](arguments[2:])
    under, mutants, only = HERE / "hosted-run-parts", False, []
    while arguments:
        word = arguments.pop(0)
        if word == "--mutants":
            mutants = True
        elif word in ("--under", "--only") and arguments:
            value = arguments.pop(0)
            under, only = (Path(value), only) if word == "--under" else (under, value.split())
        else:
            print(__doc__ if word in ("-h", "--help") else f"hosted-run-parts-pins: cannot read {word}", file=sys.stderr)
            return 2
    if not under.is_file():
        print(f"hosted-run-parts-pins: no tool at {under}", file=sys.stderr)
        return 2
    text = under.read_text()
    with tempfile.TemporaryDirectory(prefix="hosted-run-parts-pins.") as folder:
        folder = Path(os.path.realpath(folder))
        try:
            green = World(folder / "green", text, git=True)
        except LookupError as error:
            print(f"hosted-run-parts-pins: a wait it shortens is not in the tool once: {error}", file=sys.stderr)
            return 2
        code = green.run()
        if code:
            print(f"hosted-run-parts-pins: the plain run the CHECK pins start from ended {code}:\n{green.said}")
            return 1
        if mutants:
            code = mutants_go_red(text, only, folder, green)
        else:
            names = [n for n in PINS if not only or n in only]
            red = []
            for name in names:
                saw = failures(text, [name], folder, green)[name]
                red += [name] if saw else []
                print(f"FAIL {name} — {PINS[name][0]} — {saw}" if saw else f"PASS {name} — {PINS[name][0]}", flush=True)
            print(f"hosted-run-parts-pins: {len(names)} pins, {len(names) - len(red)} hold, {len(red)} fail" + (f" ({' '.join(red)})" if red else ""))
            code = 1 if red else 0
    if escaped():
        print("FAIL the REAL stage's log names this run's claims: a stage act escaped its case's HOME")
        code = 1
    return code


if __name__ == "__main__":
    sys.dont_write_bytecode = True
    sys.exit(main(sys.argv[1:]))
