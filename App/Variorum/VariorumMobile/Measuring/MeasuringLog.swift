//
//  MeasuringLog.swift
//  VariorumMobile
//
//  VM-297 — THE MEASURING BUILD'S OWN LINES. This file is compiled into the
//  measuring build only (`MEASURING_BUILD`, the phone target's Debug
//  configuration on the measuring branch).
//
//  Each line goes to the system's log under the app's own subsystem, category
//  "measuring". On a simulator it also goes to the process's error stream: a
//  run there waits on these lines before it takes a capture, and a stream the
//  run's own launch command writes to a file is there whatever the log keeps.
//
//  A line is a plain fact about the build. It never carries a word of a note, an
//  address that was asked for, or anything of the once-shown words card.
//

#if MEASURING_BUILD

import Foundation
import os

nonisolated enum MeasuringLog {
    private static let log = Logger(subsystem: "io.lduarte.Variorum", category: "measuring")

    /// An ordinary line.
    static func say(_ line: String) {
        log.notice("\(line, privacy: .public)")
        echo(line)
    }

    /// A line that ends a run: something the build promises is not so.
    static func shout(_ line: String) {
        log.fault("\(line, privacy: .public)")
        echo("STOP: " + line)
    }

    /// What refused, by its domain and its number: neither carries an id or a word of anybody's.
    static func reason(of error: any Error) -> String {
        let told = error as NSError
        return "\(told.domain) \(told.code)"
    }

    private static func echo(_ line: String) {
        #if targetEnvironment(simulator)
        FileHandle.standardError.write(Data("measuring: \(line)\n".utf8))
        #endif
    }
}

#endif
