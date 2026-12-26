//
//  MeasuringRecordFile.swift
//  VariorumMobile
//
//  VM-297 — THE RECORD'S ONE FILE. This file is compiled into the measuring build
//  only (`MEASURING_BUILD`, the phone target's Debug configuration on the measuring
//  branch).
//
//  A hook appends a value in memory. A utility queue of the file's own makes the
//  lines and writes them, about a second after the first of a batch, or when it is
//  asked to. So an app that ends by itself loses about the last second.
//

#if MEASURING_BUILD

import Foundation
import Synchronization

nonisolated final class MeasuringRecordFile: Sendable {
    let url: URL
    private let batch: DispatchTimeInterval
    private let queue = DispatchQueue(label: "io.lduarte.VariorumMeasuring.record", qos: .utility)
    private let pending = Mutex(Pending())

    private struct Pending {
        var entries: [MeasuringRecordEntry] = []
        var writeIsDue = false
    }

    init(url: URL, batch: DispatchTimeInterval = .seconds(1)) {
        self.url = url
        self.batch = batch
    }

    func append(_ entry: MeasuringRecordEntry) {
        let isFirst = pending.withLock { held in
            held.entries.append(entry)
            defer { held.writeIsDue = true }
            return !held.writeIsDue
        }
        if isFirst { queue.asyncAfter(deadline: .now() + batch) { self.write() } }
    }

    /// Writes what is pending now. Waiting is for the moments after which there may be no other: before a stop is
    /// passed, and as the app leaves the screen.
    func flush(waiting: Bool) {
        if waiting { queue.sync { write() } } else { queue.async { self.write() } }
    }

    /// The whole file as it stands, everything appended so far in it.
    func contents() -> String {
        queue.sync {
            write()
            return (try? String(contentsOf: url, encoding: .utf8)) ?? ""
        }
    }

    /// Everything appended so far stands in the file, and the file stands aside under the next free number, whole; what is
    /// appended from here on begins a new one. nil where there is no file. A name that is taken is never written over: the
    /// number is one past the highest in the folder.
    func putAside() throws -> URL? {
        try queue.sync {
            write()
            let files = FileManager.default
            guard files.fileExists(atPath: url.path) else { return nil }
            let folder = url.deletingLastPathComponent()
            let stem = url.deletingPathExtension().lastPathComponent + "-"
            let taken = try files.contentsOfDirectory(atPath: folder.path).compactMap { name -> Int? in
                guard name.hasPrefix(stem), name.hasSuffix("." + url.pathExtension) else { return nil }
                return Int(name.dropFirst(stem.count).dropLast(url.pathExtension.count + 1))
            }
            let kept = folder.appendingPathComponent("\(stem)\((taken.max() ?? 0) + 1).\(url.pathExtension)")
            try files.moveItem(at: url, to: kept)
            return kept
        }
    }

    /// On the queue only.
    private func write() {
        let entries = pending.withLock { held in
            defer { held = Pending() }
            return held.entries
        }
        guard !entries.isEmpty else { return }
        let text = entries.flatMap(MeasuringWords.lines(for:)).joined(separator: "\n") + "\n"
        do {
            if !FileManager.default.fileExists(atPath: url.path) {
                try FileManager.default.createDirectory(
                    at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
                try Data().write(to: url)
            }
            let handle = try FileHandle(forWritingTo: url)
            defer { try? handle.close() }
            try handle.seekToEnd()
            try handle.write(contentsOf: Data(text.utf8))
        } catch {
            MeasuringLog.shout("record: \(entries.count) entries could not be written to the file")
        }
    }
}

#endif
