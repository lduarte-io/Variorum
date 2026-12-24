//
//  OnBoardDrop.swift
//  Variorum (Mac)
//
//  **A drop target that stands on the Bookcase's board** — a book's row, a
//  section's header. The board behind it takes files (`BookcaseImportDrop`),
//  but AppKit asks only the front target under the pointer and never the one
//  behind it: a target that refused a file would swallow it, with nothing lit
//  and nothing said, where the board an inch away imports it. So whatever
//  stands on the board takes its own drags and hands a file to the board's own
//  import, which lights the board and lands it exactly as beside the rows. The
//  board's own target is this one too, with no drags of its own: a file crosses
//  between it and what stands on it, and all of them share one light.
//

import CoreTransferable
import SwiftUI
import UniformTypeIdentifiers

struct OnBoardDrop: DropDelegate {
    /// One declared token the target takes: its hover, and what a drop does.
    struct Take {
        let type: UTType
        let hover: @MainActor (Bool) -> Void
        let drop: @MainActor ([NSItemProvider]) -> Void

        static func token<T: Transferable & Sendable>(
            _: T.Type, hover: @escaping @MainActor (Bool) -> Void,
            drop: @escaping @MainActor ([T]) -> Void
        ) -> Take {
            Take(type: T.importedContentTypes().first ?? .data, hover: hover) { providers in
                Task { @MainActor in
                    var tokens: [T] = []
                    for provider in providers {
                        if let token = await OnBoardDrop.load(T.self, from: provider) { tokens.append(token) }
                    }
                    drop(tokens)
                }
            }
        }
    }

    let takes: [Take]
    let board: BookcaseImportDrop

    var types: [UTType] { takes.map(\.type) + BookcaseImportDrop.types }

    /// The token this drag carries, of those the target takes; nil leaves the
    /// drag to the board.
    private func take(_ info: DropInfo) -> Take? {
        takes.first { info.hasItemsConforming(to: [$0.type]) }
    }

    func validateDrop(info: DropInfo) -> Bool {
        take(info) != nil || board.validateDrop(info: info)
    }

    func dropEntered(info: DropInfo) {
        if let take = take(info) { take.hover(true) } else { board.dropEntered(info: info) }
    }

    func dropUpdated(info: DropInfo) -> DropProposal? {
        if take(info) != nil { return DropProposal(operation: .copy) }
        // One light for the whole board, set by every target on it: the next
        // one's arrival may come before this one's departure puts it out.
        if !board.targeted { board.dropEntered(info: info) }
        return board.dropUpdated(info: info)
    }

    func dropExited(info: DropInfo) {
        takes.forEach { $0.hover(false) }
        board.dropExited(info: info)
    }

    func performDrop(info: DropInfo) -> Bool {
        takes.forEach { $0.hover(false) }
        guard let take = take(info) else { return board.performDrop(info: info) }
        let providers = info.itemProviders(for: [take.type])
        guard !providers.isEmpty else { return false }
        take.drop(providers)
        return true
    }

    nonisolated private static func load<T: Transferable & Sendable>(
        _: T.Type, from provider: NSItemProvider
    ) async -> T? {
        await withCheckedContinuation { continuation in
            _ = provider.loadTransferable(type: T.self) { continuation.resume(returning: try? $0.get()) }
        }
    }
}

extension View {
    func onBoardDrop(_ drop: OnBoardDrop) -> some View {
        self.onDrop(of: drop.types, delegate: drop)
    }
}
