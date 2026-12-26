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

    /// The whole file as it stands, everything appended so far in it; empty where there is no file. Bytes that are no whole
    /// letter, as where a write was cut short, come out as a replacement character, so that they cost that letter and not
    /// the recording. A file that is there and cannot be read is an error, so that it never passes for no recording.
    func contents() throws -> String {
        try queue.sync {
            write()
            guard FileManager.default.fileExists(atPath: url.path) else { return "" }
            return try String(decoding: Data(contentsOf: url), as: UTF8.self)
        }
    }

    /// Everything appended so far stands in the file, and the file stands aside under the next free number, whole; what is
    /// appended from here on begins a new one. nil where there is no file. A name that is taken is never written over: the
    /// number is one past the highest in the folder.
    func putAside() throws -> URL? {
        try queue.sync {
            write()
            guard FileManager.default.fileExists(atPath: url.path) else { return nil }
            let number = (try numbered().last?.number ?? 0) + 1
            let kept = folder.appendingPathComponent("\(stem)\(number).\(url.pathExtension)")
            try FileManager.default.moveItem(at: url, to: kept)
            return kept
        }
    }

    /// The files put aside, the first one first.
    func kept() throws -> [URL] {
        try queue.sync { try numbered().map { $0.file } }
    }

    private var folder: URL { url.deletingLastPathComponent() }
    /// A file put aside is named by this and its number.
    private var stem: String { url.deletingPathExtension().lastPathComponent + "-" }

    /// On the queue only. By the number and not by the name, so that 10 comes after 9.
    private func numbered() throws -> [(number: Int, file: URL)] {
        guard FileManager.default.fileExists(atPath: folder.path) else { return [] }
        let names = try FileManager.default.contentsOfDirectory(atPath: folder.path)
        let found = names.compactMap { name -> (number: Int, file: URL)? in
            guard name.hasPrefix(stem), name.hasSuffix("." + url.pathExtension),
                  let number = Int(name.dropFirst(stem.count).dropLast(url.pathExtension.count + 1))
            else { return nil }
            return (number, folder.appendingPathComponent(name))
        }
        return found.sorted { $0.number < $1.number }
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
