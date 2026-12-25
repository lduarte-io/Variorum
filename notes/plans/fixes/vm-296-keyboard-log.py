#!/usr/bin/env python3
"""Every tap of a turn, read from the simulator's own log.

  A turn:   vm-296-keyboard-log.py turn --log <folder> --run <console.log>=<tree> [--run ...] [--load <file>=<run>]
                                        [--untimed] [--short] [--pictures] [--lines <file>]
  On file:  vm-296-keyboard-log.py on-file --log <folder> --readings <readings.txt> --from "<time>" --to "<time>"
  A clip:   vm-296-keyboard-log.py clip --log <folder> --clip <recording.mp4> --from "<time>" --to "<time>"

--log       the device's `diagnostics` folder, or a copy of it with `uuidtext` beside it (Devices/<id>/data/var/db)
--run       a run's console log and its tree, `fix` or `today`, in the order the runs were made
--load      a file with the `uptime` lines before and after a run, and that run's name; a name no run has stops the reader
--untimed   prints every table under UNTIMED and gives no outcome
--short     two rounds a run: 8 taps a tree for the box and the other app, of which 6 must be left
--pictures  the threshold of the pictures' road: 34 ms in place of 17
--lines     writes the log lines that were used, one a line

`turn` reads the VM296-KEY lines of MobileOtherAppKeyboardUITests, finds each tap in the log by its clock time, and prints:
each tap; each field's times on each tree, the later taps by themselves and the taps set apart by themselves; the checks of
section 10.19's item 6; the method against the probe; the outcome by the numbers of item 5 as ruled in 10.18.
`on-file` lays an older turn's log beside the probe's printed lines, tap by tap, and prints how far apart they are.
`clip` lays the simulator's own recording beside the log. The recording has a clock of its own, so it is tied on where most of
the log's starts have a move of the lowest 30 points of the screen beside them. Then the keyboard itself is followed picture by
picture, by its keys, and each rise is told by the moment it has half its way behind it: from the touch, and from the log's
"starts". A tie that is off moves every rise of a clip alike, so the last number is for laying the apps beside each other. It
needs ffmpeg and numpy.

The moments of a tap, in ms from the finger's touch, all from one clock:
  asks       the field asks for its keyboard          KeyboardSignposts, reload
  announced  the keyboard is announced                KeyboardSignposts, notificationWill.show
  starts     the keyboard starts to move              KeyboardSignposts, animationStarted
  stands     the keyboard is up                       KeyboardSignposts, notificationDid.show
The touch is the touch service's own line; the others are UIKit's, in the process that was touched.
The record: vm-296-capture-box-lags.md, 10.18 and 10.19.
"""
import argparse
import datetime
import json
import re
import statistics
import subprocess
import sys

TICKS = 24000.0            # the machine's clock, in ticks a millisecond
OURS = "io.lduarte.VariorumMobile"
BUNDLES = {"box": OURS, "bare": OURS, "search": OURS, "contacts": "com.apple.MobileAddressBook", "settings": "com.apple.Preferences"}
MOMENTS = ["asks", "announced", "starts", "stands"]
STRETCHES = [("touch to asks", None, "asks"), ("asks to announced", "asks", "announced"), ("announced to starts", "announced", "starts"),
             ("starts to stands", "starts", "stands"), ("touch to starts", None, "starts"), ("touch to stands", None, "stands")]
BOX_ON_FILE = 173.5        # touch to starts, seven later taps of the second turn, today's tree
# How much later than the log says our keyboard moves beside the other app's, on the glass: half its way behind it 66 ms after
# the log's "starts" in our fields, 55 in Contacts and 52 in Settings, in the untimed turn's recording (`clip`; the medians of
# its later taps and returns, five of ours, three of Contacts' and three of Settings'). That recording is of the fix alone, and
# the number is added on both trees. Few rises, with the recorder on; that it holds without the recorder is suspected and not
# known. It is for the start of the move alone: at the standing the clip shows no steady lean.
LEAN = {"contacts": 11.0, "settings": 14.0}
LOAD_SPOILS = 8.0
WITNESSES = ("SpringBoard", "kbd", "InputUI", "backboardd")
PREDICATE = (
    '(subsystem == "com.apple.TextInput" AND category == "KeyboardSignposts" AND NOT process IN {"kbd", "SpringBoard"})'
    ' OR (subsystem == "com.apple.BackBoard" AND category == "TouchEvents" AND eventMessage CONTAINS "presence:")'
    ' OR (subsystem == "com.apple.KeyboardArbiter" AND eventMessage CONTAINS "TX signalKeyboardChanged")')


def epoch(stamp):
    return datetime.datetime.strptime(stamp, "%Y-%m-%d %H:%M:%S.%f%z").timestamp()


def say_time(seconds):
    return datetime.datetime.fromtimestamp(seconds).strftime("%H:%M:%S.%f")[:-3]


def events(folder, start, end):
    """The log's lines between two times, in the clock's order."""
    form = "%Y-%m-%d %H:%M:%S"
    command = ["/usr/bin/log", "show", "-D", folder, "--style", "ndjson", "--info", "--debug", "--signpost",
               "--start", datetime.datetime.fromtimestamp(start - 15).strftime(form),
               "--end", datetime.datetime.fromtimestamp(end + 15).strftime(form), "--predicate", PREDICATE]
    done = subprocess.run(command, capture_output=True, text=True)
    out = []
    for line in done.stdout.splitlines():
        try:
            entry = json.loads(line)
        except ValueError:
            continue
        if "machTimestamp" not in entry:
            continue
        out.append({"mach": entry["machTimestamp"], "epoch": epoch(entry["timestamp"]), "pid": entry["processID"],
                    "process": entry["processImagePath"].split("/")[-1], "name": entry.get("signpostName") or "",
                    "begins": entry.get("signpostType") == "begin", "text": entry.get("eventMessage") or ""})
    if not out:
        sys.exit(f"nothing read from {folder}: {done.stderr.strip()[:300]}")
    return sorted(out, key=lambda e: e["mach"])


def is_touch(e):
    return e["process"] == "backboardd" and "presence: touching" in e["text"]


def read_tap(log, at, until):
    """What the log says of the touch at place `at`, up to the clock time `until`."""
    touch = log[at]
    ms = lambda e: (e["mach"] - touch["mach"]) / TICKS
    tap = {"at": touch["epoch"], "mach": touch["mach"], "touch": touch, "why": [], "used": [touch], "lines": {}}
    after = [e for e in log[at + 1:] if e["mach"] < until]
    for e in after:
        if e["process"] == "backboardd" and "presence: none" in e["text"]:
            tap["held"] = ms(e)
            tap["used"].append(e)
            break
    # The process whose field it was: the one that announces a keyboard.
    shown = [e for e in after if e["begins"] and e["name"] == "notificationWill.show"]
    if not shown:
        tap["why"].append("no keyboard was announced")
        return tap
    pid = tap["pid"] = shown[0]["pid"]
    tap["process"] = shown[0]["process"]
    own = [e for e in after if e["pid"] == pid]

    def first(name, key, said, since=0.0):
        """The moment is the first of its lines from `since` on. A tap has one of each, so a second one anywhere in it spoils it."""
        lines = [e for e in own if e["begins"] and e["name"] == name]
        found = [e for e in lines if ms(e) >= since]
        tap["lines"][key] = len(lines)
        if len(lines) > 1:
            early = len(lines) - len(found)
            tap["why"].append(f"{said} {len(lines)} times" + (f", {early} before the keyboard was announced" if early else ""))
        if not found:
            tap["why"].append(f"no line for '{key}'")
            return
        tap[key] = ms(found[0])
        tap["used"].append(found[0])

    first("reload", "asks", "asked for")
    first("notificationWill.show", "announced", "announced")
    first("animationStarted", "starts", "started to move", since=tap.get("announced", 0.0))
    first("notificationDid.show", "stands", "up")
    order = [tap.get(k) for k in MOMENTS]
    if None not in order and order != sorted(order):
        tap["why"].append("its moments are out of order")
    for e in own:
        if "TX signalKeyboardChanged" in e["text"] and "onScreen:Y" in e["text"] and ms(e) <= tap.get("stands", 1e9):
            place = re.search(r"pos:\{\{[-\d.]+, ([-\d.]+)\}, \{[-\d.]+, ([-\d.]+)\}\}", e["text"])
            named = re.search(r"\bbundle:([\w.\-]+)", e["text"])
            if place:
                tap["place"] = (float(place.group(1)), float(place.group(2)))
            if named:
                tap["bundle"] = named.group(1)
            tap["used"].append(e)
    return tap


def parse_run(path):
    """A run's own name, its taps as the test printed them, whatever else it said, and the sheets and alerts it counted: the
    app's name, how many taps came before, and the line."""
    name, taps, said, sheets = None, [], [], []
    for line in open(path, errors="replace"):
        at = line.find("VM296-KEY|")
        if at < 0:
            continue
        parts = line[at:].rstrip("\n").split("|")
        name = parts[1]
        if parts[2].startswith("tap="):
            values = dict(p.split("=", 1) for p in parts[5:] if "=" in p)
            number = lambda key: float(values[key]) if values.get(key) not in (None, "none") else None
            taps.append({"run": name, "tap": int(parts[2][4:]), "field": parts[3], "kind": parts[4], "epoch": float(values["epoch"]),
                         "expects": values["bundle"], "probe": (number("announced"), number("up"))})
        else:
            said.append("|".join(parts[2:]))
            if parts[3:4] == ["sheets"] and re.search(r"alerts=[1-9]|sheets=[1-9]", said[-1]):
                sheets.append((parts[2], len(taps), said[-1]))
    return name, taps, said, sheets


def middle(values):
    return statistics.median(values) if values else None


def quarters(values):
    if len(values) < 2:
        return (values[0], values[0]) if values else (None, None)
    low, _, high = statistics.quantiles(values, n=4, method="inclusive")
    return low, high


def show(values):
    return "none" if not values else f"{middle(values):.1f} ({min(values):.1f} to {max(values):.1f})"


def exact(values):
    return "none" if not values else f"{middle(values):.2f} ({min(values):.2f} to {max(values):.2f})"


def loads(path):
    """The one-minute load in each `uptime` line of a file."""
    return [float(m.group(1)) for m in re.finditer(r"load averages?: ([\d.]+)", open(path).read())]


def turn(args):
    runs = []
    for spec in args.run:
        path, tree = spec.rsplit("=", 1)
        name, taps, said, sheets = parse_run(path)
        if not taps:
            sys.exit(f"no tap lines in {path}")
        runs.append({"name": name, "tree": tree, "taps": taps, "said": said, "sheets": sheets, "why": []})
    if len({r["name"] for r in runs}) != len(runs):
        sys.exit("two runs have one name")
    for spec in args.load:
        if spec.rsplit("=", 1)[-1] not in [r["name"] for r in runs]:
            sys.exit(f"--load {spec}: no run has that name; the runs are " + ", ".join(r["name"] for r in runs))
    every = [t for r in runs for t in r["taps"]]
    log = events(args.log, min(t["epoch"] for t in every), max(t["epoch"] for t in every))
    touches = [i for i, e in enumerate(log) if is_touch(e)]
    mark = "UNTIMED|" if args.untimed else ""
    limit = 34.0 if args.pictures else 17.0

    print(f"{mark}runs|" + " · ".join(f"{r['name']} ({r['tree']}, {len(r['taps'])} taps)" for r in runs) + f"|a picture's threshold {limit:.0f} ms")
    for r in runs:
        for line in r["said"]:
            if not line.startswith(" ") and "elements" not in line:
                print(f"{mark}said|{r['name']}|{line}")

    # Each printed tap is the first touch after its printed time.
    hides = [e for e in log if e["name"].endswith((".show", ".hide")) and e["process"] not in WITNESSES]
    used = []
    for r in runs:
        rises = {}
        for tap in r["taps"]:
            tap["tree"], tap["at"], tap["why"] = r["tree"], None, []
            found = next((i for i in touches if log[i]["epoch"] >= tap["epoch"] - 0.002), None)
            if found is None or log[found]["epoch"] - tap["epoch"] > 3:
                tap["why"].append("its touch is not in the log")
                continue
            until = log[found]["mach"] + 1400 * TICKS
            following = next((i for i in touches if i > found), None)
            if following is not None:
                until = min(until, log[following]["mach"])
            tap.update(read_tap(log, found, until))
            tap["lines"]["touch"] = sum(tap["mach"] <= log[i]["mach"] < tap["mach"] + 1400 * TICKS for i in touches)
            used += tap["used"]
            why = tap["why"]
            if tap.get("bundle") not in (None, tap["expects"]):
                why.append(f"the keyboard was {tap['bundle']}'s")
            if "held" not in tap or not 60 <= tap["held"] <= 80:
                why.append(f"the finger was down {tap.get('held', 0):.0f} ms")
            before = [e for e in hides if e["mach"] < tap["mach"] and e["begins"]]
            if before:
                last = before[-1]
                tap["rest"] = (tap["mach"] - last["mach"]) / TICKS / 1000
                if last["name"] != "notificationDid.hide":
                    why.append(f"a keyboard before it: {last['name']}")
                elif tap["rest"] < 4:
                    why.append(f"a keyboard went {tap['rest']:.1f} s before it")
            if "pid" in tap:
                tap["rises"] = rises.get(tap["pid"], 0)
                rises[tap["pid"]] = tap["rises"] + 1
                if tap["kind"] == "later" and tap["rises"] < 2:
                    why.append("a cold process")
            for ours, theirs in zip(tap["probe"], ("announced", "stands")):
                if ours is not None and theirs in tap:
                    tap["off " + theirs] = ours - tap[theirs]
        for bundle in {t["expects"] for t in r["taps"]}:
            pids = {t["pid"] for t in r["taps"] if t["expects"] == bundle and "pid" in t}
            if len(pids) > 1:
                r["why"].append(f"{bundle} was {len(pids)} processes")
    for spec in args.load:
        path, name = spec.rsplit("=", 1)
        r = next(r for r in runs if r["name"] == name)
        read = loads(path)
        print(f"{mark}load|{name}|" + ", ".join(f"{x:.2f}" for x in read))
        if any(x >= LOAD_SPOILS for x in read):
            r["why"].append(f"the load read {max(read):.2f}")
    for r in runs:
        for tap in r["taps"]:
            tap["why"] += [f"its run: {w}" for w in r["why"]]
        # In an untimed turn a sheet makes the app unfit for the timed one, and spoils no tap.
        for field, before, _ in [] if args.untimed else r["sheets"]:
            for tap in r["taps"][before:]:
                if tap["field"] == field:
                    tap["why"].append("a sheet or an alert came before it")

    for tap in every:
        times = "|".join(f"{k} {tap[k]:.1f}" if k in tap else f"{k} none" for k in MOMENTS)
        place = "top %.0f, %.0f tall" % tap["place"] if "place" in tap else "no place"
        off = ", ".join(f"{k} {tap['off ' + k]:+.2f}" for k in ("announced", "stands") if "off " + k in tap)
        rest = f"rested {tap['rest']:.1f} s" if "rest" in tap else "no keyboard before it"
        print("|".join([f"{mark}tap", tap["run"], tap["tree"], str(tap["tap"]), tap["field"], tap["kind"],
                        say_time(tap["at"]) if tap["at"] else "no touch", times, place, f"pid {tap.get('pid', 'none')}", rest]), end="|")
        print((f"the probe later by {off}" if off else "no probe") + "|" + ("SPOILED: " + "; ".join(tap["why"]) if tap["why"] else "counted"))

    # The tables.
    trees = [t for t in ("fix", "today") if any(r["tree"] == t for r in runs)]
    fields = [f for f in BUNDLES if any(t["field"] == f for t in every)]
    good = lambda tree, field, kind, run=None: [t for t in every if t["tree"] == tree and t["field"] == field and t["kind"] == kind
                                                and not t["why"] and (run is None or t["run"] == run)]
    span = lambda taps, a, b: [t[b] - (t[a] if a else 0) for t in taps]
    for kind in ("later", "back", "first", "launch"):
        for tree in trees:
            for field in fields:
                made = [t for t in every if t["tree"] == tree and t["field"] == field and t["kind"] == kind]
                if not made:
                    continue
                taps = good(tree, field, kind)
                cells = "|".join(f"{name} {show(span(taps, a, b))}" for name, a, b in STRETCHES)
                print(f"{mark}table|{kind}|{tree}|{field}|{len(taps)} of {len(made)}|{cells}")

    # The checks.
    spoiled = False
    box_places = {t["place"] for t in every if t["field"] == "box" and "place" in t}
    for field in fields:
        places = {t["place"] for t in every if t["field"] == field and "place" in t}
        same = bool(places) and places == box_places
        print(f"{mark}check 1|the keyboard's place|{field}|" + " · ".join("top %.0f, %.0f tall" % p for p in sorted(places))
              + ("" if field == "box" else "|the box's" if same else "|NOT THE BOX'S"))
        if field in ("contacts", "settings") and not same:
            spoiled = True
    for field in fields:
        made = [t for t in every if t["field"] == field]
        times = lambda key: [t.get("lines", {}).get(key, 0) for t in made]
        print(f"{mark}check 5|each line once a tap|{field}|" + "|".join(
            f"{key} {times(key).count(1)} of {len(made)}" + (f", MORE THAN ONCE on {n}" if (n := sum(x > 1 for x in times(key))) else "")
            for key in ["touch"] + MOMENTS))
    sheets = [f"{r['name']}: {line}" for r in runs for _, _, line in r["sheets"]]
    print(f"{mark}check 7|sheets and alerts|" + (" · ".join(sheets) if sheets else "none"))
    offs = [t for t in every if "off announced" in t or "off stands" in t]
    beyond = [t for t in offs if abs(t.get("off announced", 0)) > 2 or abs(t.get("off stands", 0)) > 3]
    unheard = [t for t in every if t["expects"] == OURS and (None in t["probe"] or "off announced" not in t or "off stands" not in t)]
    failed = len(beyond) + len(unheard) > 2
    print(f"{mark}check 8|the method against the probe|{len(offs)} taps|announced {exact([t['off announced'] for t in offs if 'off announced' in t])}"
          f"|stands {exact([t['off stands'] for t in offs if 'off stands' in t])}|{len(beyond)} beyond 2 and 3 ms|{len(unheard)} not laid"
          + ("|THE METHOD HAS FAILED" if failed else "|it holds"))
    for tree in trees:
        box = middle(span(good(tree, "box", "later"), None, "starts"))
        if box is not None:
            print(f"{mark}check 9|the box beside its later taps on file ({BOX_ON_FILE})|{tree}|{box:.1f}, {box - BOX_ON_FILE:+.1f}"
                  + ("|MORE THAN 17 OFF" if abs(box - BOX_ON_FILE) > 17 else ""))
    whys = [t for t in every if t["why"]]
    print(f"{mark}spoiled|{len(whys)} of {len(every)} taps")

    if args.lines:
        with open(args.lines, "w") as out:
            for e in sorted({id(e): e for e in used}.values(), key=lambda e: e["mach"]):
                what = e["name"] or re.sub(r"\s+", " ", re.sub(r"src\{.*", "", e["text"]))
                out.write(f"{say_time(e['epoch'])}|{e['mach']}|{e['process']}|{e['pid']}|{what}\n")
        print(f"{mark}lines|{len(used)} of the log's lines written")

    others = [f for f in fields if f in ("contacts", "settings")]
    if args.untimed:
        for field in others:
            seen = [t for t in every if t["field"] == field]
            whole = [t for t in seen if all(k in t for k in MOMENTS)]
            print(f"UNTIMED|the five lines|{field}|{len(whole)} of {len(seen)} taps have all of them")
        return
    for field in others:
        outcome(every, runs, trees, field, limit, 6 if args.short else 9, good, span, failed, spoiled, args)
    # The box beside itself on the two trees: its number and no verdict, since the rule of item 5 is for the box beside another app.
    if len(trees) == 2 and not failed:
        cells = []
        for moment in ("starts", "stands"):
            fix, today = (span(good(tree, "box", "later"), None, moment) for tree in ("fix", "today"))
            if fix and today:
                cells.append(f"touch to {moment} {middle(fix) - middle(today):+.1f} ms ({middle(fix):.1f} and {middle(today):.1f},"
                             f" {len(fix)} and {len(today)} taps)")
        print("outcome|the box on the fix less the box on today's tree|" + ("|".join(cells) or "not told: no counted tap of it on one of them"))


def judge(ours, theirs, by_run, limit, least, lean=0.0):
    """One tree and one moment: the box against the other app, by item 5 as ruled. `lean` carries the log's gap to the glass
    (ruling 14): where the two fall on different sides of the limit the outcome is "at the edge", a clean reading of its own."""
    if len(ours) < least or len(theirs) < least:
        return None, f"NOT SETTLED: {len(ours)} and {len(theirs)} taps left, of at least {least}"
    gap = middle(ours) - middle(theirs)
    boxes = [middle(a) for a, _ in by_run if a]
    if len(boxes) > 1 and max(boxes) - min(boxes) > limit:
        return gap, f"NOT SETTLED: the box's runs are {max(boxes) - min(boxes):.1f} ms apart"
    side = lambda x: 0 if abs(x) < limit else 1 if x > 0 else -1
    crosses = side(gap) != side(gap + lean)
    edge = f"AT THE EDGE OF ONE PICTURE: {gap:+.1f} ms by the log, {gap + lean:+.1f} on the glass"
    if abs(gap) < limit:
        return gap, edge if crosses else "NO DIFFERENCE THIS TURN CAN SEE: within one picture"
    slower = gap > 0
    a, b = (ours, theirs) if slower else (theirs, ours)
    apart = quarters(a)[0] > quarters(b)[1]
    agree = all(x and y and (middle(x) > middle(y)) == slower for x, y in by_run)
    if apart and agree:
        return gap, edge if crosses else "THE BOX IS SLOWER" if slower else "THE BOX IS QUICKER"
    return gap, "NOT SETTLED: " + " and ".join(
        ([] if apart else ["the quarters are not apart"]) + ([] if agree else ["the runs do not agree"]))


def outcome(every, runs, trees, field, limit, least, good, span, failed, spoiled, args):
    if failed:
        print(f"outcome|the method has failed: the turn says nothing of {field}")
        return
    if spoiled:
        print(f"outcome|{field}'s keyboard is not the box's: NOT SETTLED")
        return
    gaps = {}
    for moment in ("starts", "stands"):
        for tree in trees:
            names = [r["name"] for r in runs if r["tree"] == tree]
            ours, theirs = (span(good(tree, f, "later"), None, moment) for f in ("box", field))
            by_run = [tuple(span(good(tree, f, "later", n), None, moment) for f in ("box", field)) for n in names]
            lean = LEAN[field] if moment == "starts" and not args.pictures else 0.0
            gap, verdict = judge(ours, theirs, by_run, limit, least, lean)
            whole = span(good(tree, "box", "later"), None, "starts")
            size = "" if gap is None else f"|{gap:+.1f} ms, {100 * gap / middle(whole):+.0f} in a hundred of the box's wait from the touch to the move ({middle(whole):.1f})"
            print(f"outcome|touch to {moment}|{tree}|the box {show(ours)}|{field} {show(theirs)}{size}|{verdict}")
            if gap is not None and lean:
                print(f"outcome|touch to starts|{tree}|carried to the glass|{gap + lean:+.1f} ms: the log's gap and {lean:.0f}, by which the untimed turn's"
                      " clip shows our keyboard later beside this app's (few rises, the recorder on; without it SUSPECTED)")
            for n, (a, b) in zip(names, by_run):
                print(f"outcome|touch to {moment}|{tree}|{n} by itself|the box {show(a)}|{field} {show(b)}")
            if gap is not None:
                gaps[(moment, tree)] = (gap, middle(theirs))
        if len(trees) == 2 and all((moment, t) in gaps for t in trees):
            (g1, c1), (g2, c2) = gaps[(moment, "fix")], gaps[(moment, "today")]
            print(f"outcome|touch to {moment}|the two trees|the gaps are {abs(g1 - g2):.1f} ms apart: "
                  + ("the same" if abs(g1 - g2) < limit else "NOT THE SAME")
                  + (f"|{field}'s own medians are {abs(c1 - c2):.1f} apart: the stretch moved, only the gaps are compared" if abs(c1 - c2) > limit else ""))
    # Where a gap lies: said by the same numbers, never whether there is one.
    for tree in trees:
        for a, b in (("box", "search"), ("box", "bare"), ("search", "bare"), ("search", field), ("bare", field)):
            x, y = (span(good(tree, f, "later"), None, "starts") for f in (a, b))
            if x and y:
                gap = middle(x) - middle(y)
                print(f"where|{tree}|{a} less {b}, touch to starts|{gap:+.1f} ms ({len(x)} and {len(y)} taps)|"
                      + ("within one picture" if abs(gap) < limit else "quarters apart" if
                         (quarters(x)[0] > quarters(y)[1] if gap > 0 else quarters(y)[0] > quarters(x)[1]) else "quarters not apart"))
        for name, start, end in STRETCHES[:4]:
            x, y = (middle(span(good(tree, f, "later"), start, end)) for f in ("box", field))
            if x is not None and y is not None:
                print(f"where|{tree}|{name}|the box {x:.1f}, {field} {y:.1f}, {x - y:+.1f} ms")


def on_file(args):
    form = "%Y-%m-%d %H:%M:%S"
    start, end = (datetime.datetime.strptime(t, form).timestamp() for t in (args.start, args.end))
    log = [e for e in events(args.log, start, end) if start <= e["epoch"] <= end]
    touches = [i for i, e in enumerate(log) if is_touch(e)]
    taps = []
    for n, i in enumerate(touches):
        until = log[touches[n + 1]]["mach"] if n + 1 < len(touches) else log[i]["mach"] + 3000 * TICKS
        tap = read_tap(log, i, until)
        # A door pressed under a keyboard shows and hides one in passing: no rise a field was tapped for.
        if "stands" in tap and tap["stands"] - tap.get("starts", 0) > 300:
            taps.append(tap)
    probes = []
    for line in open(args.readings):
        match = re.search(r"VM296-TAP\|ui\|(first|box|search|launch[^|]*)\|timeline\|tap=(\d+)\|([^|]*)", line)
        if match:
            moments = {k: float(v) for k, v in re.findall(r"(\w+) (-?[\d.]+)", match.group(3))}
            probes.append((f"{match.group(1)} {match.group(2)}", moments))
    print(f"on file|{len(taps)} rises in the log, {len(probes)} taps in the readings" + ("" if len(taps) == len(probes) else "|NOT THE SAME NUMBER"))
    a, b = [], []
    for tap, (name, moments) in zip(taps, probes):
        a.append(moments["keyboardWillShow"] - tap["announced"])
        b.append(moments["keyboardDidShow"] - tap["stands"])
        print(f"on file|{say_time(tap['at'])}|{name}|" + "|".join(f"{k} {tap[k]:.1f}" for k in MOMENTS)
              + f"|the probe later by announced {a[-1]:+.2f}, stands {b[-1]:+.2f}|" + ("; ".join(tap["why"]) or "whole"))
    print(f"on file|the probe later by, ms|announced {exact(a)}|stands {exact(b)}")


def clip(args):
    import numpy
    form = "%Y-%m-%d %H:%M:%S"
    start, end = (datetime.datetime.strptime(t, form).timestamp() for t in (args.start, args.end))
    log = [e for e in events(args.log, start, end) if start <= e["epoch"] <= end]
    starts = []
    for e in log:
        if e["begins"] and e["name"] == "animationStarted" and e["process"] not in WITNESSES:
            if not starts or e["epoch"] - starts[-1][-1] > 0.3:
                starts.append([e["process"], e["epoch"], e["epoch"]])
            else:
                starts[-1][-1] = e["epoch"]
    read = lambda *command: subprocess.run(command, capture_output=True).stdout
    times = sorted(float(t.strip(b",")) for t in read("ffprobe", "-v", "error", "-select_streams", "v:0", "-show_entries",
                                                       "packet=pts_time", "-of", "csv=p=0", args.clip).split() if t.strip(b","))
    wide, tall, foot = 402, 874, 30
    raw = read("ffmpeg", "-v", "error", "-threads", "2", "-i", args.clip, "-vf",
               f"scale={wide}:{tall}:flags=area,crop={wide}:{foot}:0:{tall - foot},format=gray", "-fps_mode", "passthrough", "-f", "rawvideo", "-")
    pictures = numpy.frombuffer(raw, numpy.uint8).reshape(-1, foot, wide).astype(int)
    changed = numpy.abs(pictures[1:] - pictures[:-1]).mean(axis=(1, 2)) > 0.8
    moves = []
    for at in (t for t, c in zip(times[1:], changed) if c):
        if not moves or at - moves[-1][1] > 0.3:
            moves.append([at, at, 0])
        moves[-1][1], moves[-1][2] = at, moves[-1][2] + 1
    moves = [m for m in moves if m[2] > 3]
    print(f"clip|{len(pictures)} pictures, {len(moves)} moves of the foot, {len(starts)} starts in the log")
    if not moves or not starts:
        return
    apart_from = lambda tie: [min((abs(m[0] - tie - s[1]), m[0] - tie - s[1]) for m in moves)[1] for s in starts]
    beside = lambda tie: [x for x in apart_from(tie) if abs(x) < 0.06]
    tie = max((m[0] - s[1] for m in moves for s in starts), key=lambda t: (len(beside(t)), -sum(abs(x) for x in beside(t))))
    tie += statistics.median(beside(tie))
    print(f"clip|tied on by {len(beside(tie))} of {len(starts)} starts, which lie {1000 * min(beside(tie)):+.0f} to {1000 * max(beside(tie)):+.0f} ms from a move of the foot")

    # The rises a finger made, and the pictures from a tenth of a second before each touch to 1.6 s after it.
    rises = []
    touches = [i for i, e in enumerate(log) if is_touch(e)]
    for n, i in enumerate(touches):
        until = log[touches[n + 1]]["mach"] if n + 1 < len(touches) else log[i]["mach"] + 3000 * TICKS
        tap = read_tap(log, i, until)
        if "stands" in tap and tap["stands"] - tap.get("starts", 0) > 300:
            rises.append(tap)
    inside = lambda t: any(tap["at"] + tie - 0.1 <= t <= tap["at"] + tie + 1.6 for tap in rises)
    kept = [t for t in times if inside(t)]
    windows = "+".join(f"between(t\\,{tap['at'] + tie - 0.1:.4f}\\,{tap['at'] + tie + 1.6:.4f})" for tap in rises)
    raw = read("ffmpeg", "-v", "error", "-threads", "2", "-i", args.clip, "-vf", f"select={windows},scale={wide}:{tall}:flags=area,format=gray",
               "-fps_mode", "passthrough", "-f", "rawvideo", "-")
    whole = numpy.frombuffer(raw, numpy.uint8).reshape(-1, tall, wide)
    if len(whole) != len(kept):
        sys.exit(f"{len(whole)} pictures read for {len(kept)} times")
    top, rows, way = 592, 208, 328        # the keys' rows when the keyboard stands, and how far it rises
    edges = lambda picture: numpy.abs(numpy.diff(picture.astype(numpy.float32), axis=1))
    halves = {}
    for tap in rises:
        mine = [(1000 * (t - tie - tap["at"]), k) for k, t in enumerate(kept) if -0.1 <= t - tie - tap["at"] <= 1.6]
        if not mine or mine[-1][0] < tap["stands"] - 100:
            print(f"clip|{say_time(tap['at'])}|{tap['process']}|no picture of it standing")
            continue
        model, path = edges(whole[mine[-1][1]])[top:top + rows], []
        for ms, k in mine:
            if not tap["announced"] - 60 <= ms <= tap["stands"] + 60:
                continue
            now, best = edges(whole[k]), (0.75, None)
            for low in range(0, tall - top - 28):
                size = min(rows, tall - top - low)
                a, b = now[top + low:top + low + size], model[:size]
                match = float((a * b).sum() / (numpy.sqrt((a * a).sum() * (b * b).sum()) + 1e-6))
                if match > best[0]:
                    best = (match, low)
            if best[1] is not None:
                path.append((ms, best[1]))
        half = next((t0 + (t1 - t0) * (s0 - way / 2) / (s0 - s1) for (t0, s0), (t1, s1) in zip(path, path[1:]) if s0 >= way / 2 > s1), None)
        if half is None:
            print(f"clip|{say_time(tap['at'])}|{tap['process']}|its keys were not followed")
            continue
        halves.setdefault(tap["process"], []).append(half - tap["starts"])
        print(f"clip|{say_time(tap['at'])}|{tap['process']}|half its way at {half:.0f} ms from the touch, {half - tap['starts']:.0f} after the log's start")
    for process, all_of_them in halves.items():
        print(f"clip|half its way after the log's start|{process}|{len(all_of_them)} rises|{show(all_of_them)}")


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    roads = parser.add_subparsers(dest="road", required=True)
    one = roads.add_parser("turn")
    one.add_argument("--log", required=True)
    one.add_argument("--run", action="append", required=True, metavar="console.log=tree")
    one.add_argument("--load", action="append", default=[], metavar="file=run")
    for flag in ("--untimed", "--short", "--pictures"):
        one.add_argument(flag, action="store_true")
    one.add_argument("--lines")
    two = roads.add_parser("on-file")
    two.add_argument("--log", required=True)
    two.add_argument("--readings", required=True)
    two.add_argument("--from", dest="start", required=True)
    two.add_argument("--to", dest="end", required=True)
    three = roads.add_parser("clip")
    three.add_argument("--log", required=True)
    three.add_argument("--clip", required=True)
    three.add_argument("--from", dest="start", required=True)
    three.add_argument("--to", dest="end", required=True)
    args = parser.parse_args()
    {"turn": turn, "on-file": on_file, "clip": clip}[args.road](args)


main()
