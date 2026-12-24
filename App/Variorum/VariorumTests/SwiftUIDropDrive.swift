//
//  SwiftUIDropDrive.swift
//  VariorumTests
//
//  **A SwiftUI drop, driven in a mounted window.** Measured on macOS 27.0.1
//  (`notes/plans/vx-1361/probes/swiftui-drop-views.swift.txt`): every SwiftUI
//  drop target — an `onDrop(of:)`, a `dropDestination(for:)` — is one AppKit
//  view of its own in the hosting view's tree, registered for `public.data` and
//  `public.item` whatever it takes. AppKit's four public destination steps
//  drive it: `draggingEntered` answers whether the target takes the drag, its
//  `isTargeted` follows the answer, and `performDragOperation` runs its action.
//  SwiftUI asks the dragging info for one thing outside the protocol,
//  `_lastDragDestinationOperation`, which `DrivenDraggingInfo` answers.
//
//  WHOSE TASK THE DROP RUNS IN. A `DropDelegate`'s `performDrop` runs inside
//  `performDragOperation`, so what it starts keeps the test's task-locals and
//  with them the test's dependency scope. A `dropDestination`'s action runs
//  after that call has answered, outside every test: a `withDependencies`
//  around the pin does not reach it (`withRandomSource(outsideTheTest:)`).
//
//  WHAT IT DOES NOT SHOW. A drag cannot be STARTED here, and nothing here says
//  the system offers a real drag to the view: only a walk does. AppKit names
//  the front registered view under the pointer as a drag's target, so a target
//  under another one may never be asked (`targets(in:at:)` lists the front one
//  first).
//

import AppKit
@_spi(Internals) import Dependencies
import Foundation

@MainActor
enum SwiftUIDropDrive {
    /// Every drop target holding `point` (window space), the front one first.
    static func targets(in root: NSView, at point: NSPoint) -> [NSView] {
        var found: [NSView] = []
        for view in root.subviews.reversed() { found += targets(in: view, at: point) }
        if !root.registeredDraggedTypes.isEmpty, root.bounds.contains(root.convert(point, from: nil)) {
            found.append(root)
        }
        return found
    }

    /// Every drop target under `root`, wherever it stands.
    static func targets(in root: NSView) -> [NSView] {
        root.subviews.flatMap { targets(in: $0) } + (root.registeredDraggedTypes.isEmpty ? [] : [root])
    }

    /// Holds the drag over `target`: entered, then updated. Answers the last
    /// operation, once SwiftUI has redrawn for it.
    static func hold(_ info: DrivenDraggingInfo, over target: NSView) async -> NSDragOperation {
        info._lastDragDestinationOperation = target.draggingEntered(info).rawValue
        await turn()
        let operation = target.draggingUpdated(info)
        info._lastDragDestinationOperation = operation.rawValue
        await turn()
        return operation
    }

    /// The drag leaves `target` without a drop — off it, or cancelled.
    static func leave(_ info: DrivenDraggingInfo, _ target: NSView) async {
        target.draggingExited(info)
        await turn()
    }

    /// Releases the drag on `target`. Answers whether the target took it.
    static func drop(_ info: DrivenDraggingInfo, on target: NSView) async -> Bool {
        guard target.prepareForDragOperation(info), target.performDragOperation(info) else { return false }
        target.concludeDragOperation(info)
        await turn()
        return true
    }

    /// Runs `landing`, a drop on a `dropDestination` whose act mints a position,
    /// with the test's own random source answering outside the test too.
    ///
    /// `FractionalIndex.between` reads `\.withRandomNumberGenerator` from its
    /// caller's context, and that action's context is no test's (the header):
    /// the read found no value and raised "has no test implementation" with no
    /// test around it. An operation's clock and ids are safe on the same road,
    /// captured when the session was made. Where a pin hands in the executor
    /// itself, wrap that instead (`MCPHerEditorDoorTests.ScopedRandomExecutor`).
    ///
    /// The value stands for this one act and is taken back, on every exit: the
    /// library keeps what such a read finds for the rest of the process, so a
    /// value left behind would silence the next road that loses its scope.
    static func withRandomSource(outsideTheTest landing: () async throws -> Void) async rethrows {
        @Dependency(\.withRandomNumberGenerator) var random
        let source = random
        let shared = DependencyValues._current.cachedValues
        shared.resetCache()
        defer { shared.resetCache() }
        // Detached, so that the value is kept under no test, as it is read.
        await Task.detached { prepareDependencies { $0.withRandomNumberGenerator = source } }.value
        try await landing()
    }

    /// Lets the run loop and the main actor run for `seconds`.
    static func turn(_ seconds: TimeInterval = 0.15) async {
        let end = Date().addingTimeInterval(seconds)
        while Date() < end {
            pump()
            await Task.yield()
            try? await Task.sleep(for: .milliseconds(3))
        }
    }

    private static func pump() {
        RunLoop.main.run(until: Date().addingTimeInterval(0.01))
    }

    /// Turns until `done`, at most `seconds`. Answers whether it came.
    static func wait(upTo seconds: TimeInterval, _ done: () async -> Bool) async -> Bool {
        let end = Date().addingTimeInterval(seconds)
        while Date() < end {
            if await done() { return true }
            await turn(0.02)
        }
        return await done()
    }

    /// A private pasteboard, as a drag of one item of `types` would fill it.
    static func board(_ label: String, _ fill: (NSPasteboard) -> Void) -> NSPasteboard {
        let board = NSPasteboard(name: .init("io.lduarte.variorum.tests.\(label).\(UUID().uuidString)"))
        board.clearContents()
        fill(board)
        return board
    }
}

/// What a dragging destination is handed: a pasteboard and a place.
final class DrivenDraggingInfo: NSObject, NSDraggingInfo {
    private let pasteboard: NSPasteboard
    private weak var window: NSWindow?
    private let point: NSPoint
    /// SwiftUI's drop views read it (outside the protocol).
    @objc var _lastDragDestinationOperation: UInt = 0

    init(_ pasteboard: NSPasteboard, in window: NSWindow, at point: NSPoint) {
        self.pasteboard = pasteboard
        self.window = window
        self.point = point
    }

    var draggingDestinationWindow: NSWindow? { window }
    var draggingSourceOperationMask: NSDragOperation { [.copy, .generic] }
    var draggingLocation: NSPoint { point }
    var draggedImageLocation: NSPoint { .zero }
    var draggedImage: NSImage? { nil }
    var draggingPasteboard: NSPasteboard { pasteboard }
    var draggingSource: Any? { nil }
    var draggingSequenceNumber: Int { 1 }
    func slideDraggedImage(to screenPoint: NSPoint) {}
    func enumerateDraggingItems(
        options: NSDraggingItemEnumerationOptions, for view: NSView?,
        classes classArray: [AnyClass],
        searchOptions: [NSPasteboard.ReadingOptionKey: Any],
        using block: @escaping (NSDraggingItem, Int, UnsafeMutablePointer<ObjCBool>) -> Void
    ) {}
    var numberOfValidItemsForDrop: Int {
        get { 1 }
        set {}
    }
    var draggingFormation: NSDraggingFormation {
        get { .default }
        set {}
    }
    var animatesToDestination: Bool {
        get { false }
        set {}
    }
    var springLoadingHighlight: NSSpringLoadingHighlight { .none }
    func resetSpringLoading() {}
}
