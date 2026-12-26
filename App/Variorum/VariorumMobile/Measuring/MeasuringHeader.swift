//
//  MeasuringHeader.swift
//  VariorumMobile
//
//  VM-297 — WHAT STANDS AT THE HEAD OF THE RECORD: which build wrote it, on what,
//  and what an app cannot read. This file is compiled into the measuring build only
//  (`MEASURING_BUILD`, the phone target's Debug configuration on the measuring
//  branch). (`notes/plans/vm-297-phone-editor-measuring-build.md`, P1 item 1.)
//

#if MEASURING_BUILD

import MachO
import UIKit

@MainActor
enum MeasuringHeader {
    /// The shape of the file, and what the build can read; each goes up by one when it changes.
    static let format = 8
    static let instrument = 5

    /// What recording itself costs: every time in the file was taken with it in.
    static let cost = "recording adds about 0.5 to 0.8 ms to a key on the 100,000-word note (6.1 to 7.5 ms without it), and "
        + "up to about 1.1 ms at the 95th percentile, measured in a test's host on a simulator; not measured on a phone"

    /// The header of a launch.
    static func lines(record: MeasuringRecord) -> [String] {
        let title = "RECORD format \(format) · instrument \(instrument) · written \(MeasuringWords.moment(record.calendar()))"
        return [title] + facts(record: record)
    }

    /// The header of an export: the moment's facts, and the whole file's totals. Letters that could not be read whole have a
    /// line where there are any. It names the character and does not hold it, so that a search finds the places alone.
    static func exportLines(record: MeasuringRecord, totals: MeasuringRecord.Totals) -> [String] {
        let title = "EXPORT format \(format) · instrument \(instrument) · made \(MeasuringWords.moment(record.calendar()))"
        let sums = [
            "  in the whole file: visits opened \(totals.opened), closed \(totals.ended)",
            MeasuringWords.bindingSentence(totals.bindingMisses, of: totals.bindingReads),
            "stops passed \(totals.stops)",
        ]
        let unread: [String] = totals.unreadable == 0 ? [] : [
            "  LETTERS THAT COULD NOT BE READ WHOLE: \(totals.unreadable), each standing below as U+FFFD",
        ]
        return [title, sums.joined(separator: " · ")] + unread + facts(record: record)
    }

    private static func facts(record: MeasuringRecord) -> [String] {
        let info = Bundle.main.infoDictionary ?? [:]
        let version = info["CFBundleShortVersionString"] as? String ?? "?"
        let build = info["CFBundleVersion"] as? String ?? "?"
        let keyboards = UITextInputMode.activeInputModes.compactMap { $0.primaryLanguage }
        let trial = MeasuringListening.trial
        func line(_ cells: String...) -> String { "  " + cells.joined(separator: " · ") }
        var lines: [String] = []
        lines.append(line(
            "build \(version) (\(build)) Debug, instrumented", "code \(codeFingerprint() ?? "unknown")"))
        lines.append(line(
            model(), "iOS \(ProcessInfo.processInfo.operatingSystemVersionString)",
            "language \(Locale.preferredLanguages.first ?? "?")",
            "keyboards turned on: \(keyboards.isEmpty ? "not told" : keyboards.joined(separator: ", "))"))
        let switches = MeasuringProbe.allCases.map { "\($0.rawValue) \(record.switchIsOn($0) ? "on" : "off")" }
        lines.append(line(
            "Record \(record.isOn ? "on" : "off")", "the probes' switches: \(switches.joined(separator: ", "))"))
        lines.append(line(
            trial.hears
                ? "the listener can be put on (tried on a text stack of the build's own)"
                : "THE LISTENER CANNOT BE PUT ON: every visit records the page's true difference alone",
            "a text stack's storage is \(trial.storageClass)"))
        lines.append(line(
            "not readable by an app, so written down by hand: the keyboard's own settings (auto-correction, predictive text, "
                + "inline predictions, the double-space full stop) and which keyboard is in use"))
        lines.append(line(
            "requests refused \(MeasuringFence.refusedRequests)",
            "this launch's own check of the fence \(MeasuringFence.launchCheckPassed ? "passed" : "not passed, or not yet back")"))
        lines.append(line(
            "times are milliseconds from their visit's opening, all from an instrumented Debug build",
            "ranges are (start,length) in UTF-16 units",
            "\"by the keyboard\" is iOS asking, \"by the app itself\" the editor's own question before an edit of its own"))
        lines.append(line(
            "the lines stand in the order things ended and carry the time they began, so they are read by their times",
            "a \"frame\" is one display-link tick: a frame handed over, never the glass"))
        lines.append(line(
            "a save's times come from a trace on the library's one writer, which counts statements and keeps none of them",
            "\"rows\" are the note's rows as the library answered them, on a connection that never writes"))
        lines.append(line(cost))
        return lines
    }

    /// The device's model as the system names it ("iPhone18,1"); on a simulator, the one it stands for.
    private static func model() -> String {
        if let stands = ProcessInfo.processInfo.environment["SIMULATOR_MODEL_IDENTIFIER"] { return "\(stands), a simulator" }
        var system = utsname()
        uname(&system)
        return withUnsafeBytes(of: &system.machine) { String(decoding: $0.prefix { $0 != 0 }, as: UTF8.self) }
    }

    /// The `LC_UUID` of the image this code is in. A Debug build keeps the app's code in a library beside a small
    /// launcher, so the main executable's own fingerprint (`AppTiming.buildFingerprint`) does not move with the code.
    private static func codeFingerprint() -> String? {
        let header = #dsohandle.assumingMemoryBound(to: mach_header_64.self)
        guard header.pointee.magic == MH_MAGIC_64 else { return nil }
        var cursor = UnsafeRawPointer(header) + MemoryLayout<mach_header_64>.size
        for _ in 0..<header.pointee.ncmds {
            let command = cursor.loadUnaligned(as: load_command.self)
            if command.cmd == UInt32(LC_UUID) {
                return UUID(uuid: cursor.loadUnaligned(as: uuid_command.self).uuid).uuidString
            }
            cursor += Int(command.cmdsize)
        }
        return nil
    }

    /// Of the typing traits, those the text view does not leave to iOS.
    static func traitsSet(on view: UITextView) -> [String] {
        let left: [(String, Bool)] = [
            ("capitals at sentences", view.autocapitalizationType == .sentences),
            ("auto-correction", view.autocorrectionType == .default),
            ("spelling", view.spellCheckingType == .default),
            ("curly quotes", view.smartQuotesType == .default),
            ("joined dashes", view.smartDashesType == .default),
            ("spaces at an insert", view.smartInsertDeleteType == .default),
            ("inline predictions", view.inlinePredictionType == .default),
            ("writing tools", view.writingToolsBehavior == .default),
        ]
        return left.filter { !$0.1 }.map { "\($0.0) set by the app" }
    }
}

#endif
