//
//  PublishPreview.swift
//  Variorum (Mac)
//
//  The publish sheet's preview: the reader's own page, holding the bytes that
//  would be saved, in a web view. What the page asks of a web view is
//  `notes/plans/vx-24/from-the-reader.md`: it is given as text with no base
//  address, nothing is injected into it, a press on a reading's name may move
//  its address, and no back or forward ever reaches it.
//

import AppKit
import SwiftUI
import VariorumCore
import WebKit

// MARK: - What the page may do here

/// The one decision about where the preview may go, apart from any web view.
nonisolated enum PublishPreviewRule {
    enum Answer: Equatable {
        /// The page itself, or its own move to a named reading.
        case go
        /// A link in a take: the browser's.
        case open(URL)
        case stay
    }

    /// The page's address: it is given as text, with none of its own.
    static let page = "about:blank"

    /// `pageOwed` is whether the app has just handed the web view a page that
    /// has not come up yet. Nothing but the app loads one, so the page's own
    /// address passes then and at no other moment.
    static func answer(
        to url: URL?, kind: WKNavigationType, inNewWindow: Bool, inMainFrame: Bool, pageOwed: Bool
    ) -> Answer {
        if inNewWindow { return openable(url).map(Answer.open) ?? .stay }
        guard inMainFrame, kind == .other || kind == .linkActivated, let address = url?.absoluteString
        else { return .stay }
        if address == page { return pageOwed ? .go : .stay }
        return address.hasPrefix("\(page)#reading=") ? .go : .stay
    }

    /// An `http` or `https` address, and no other kind.
    static func openable(_ url: URL?) -> URL? {
        guard let url, let scheme = url.scheme?.lowercased(), scheme == "http" || scheme == "https" else { return nil }
        return url
    }

    /// The right-click menu's items that act here. Back, Forward and Reload are
    /// not among them: the page is told never to expect one, and a reload of a
    /// page with no address leaves an empty box.
    static func staysInMenu(_ identifier: String?) -> Bool {
        identifier.map(menu.contains) ?? false
    }

    private static let menu: Set<String> = [
        "WKMenuItemIdentifierCopy", "WKMenuItemIdentifierCopyLink", "WKMenuItemIdentifierLookUp",
        "WKMenuItemIdentifierOpenLinkInNewWindow", "WKMenuItemIdentifierTranslate",
    ]
}

// MARK: - The web view

/// One web view and the page it shows. It keeps nothing between two sheets.
@MainActor
final class PublishPreviewPane: NSObject, WKNavigationDelegate, WKUIDelegate {
    private let opener: @MainActor (URL) -> Void
    /// The bytes of the edition on show, so the same one is not loaded twice.
    private var showing: Data?
    private var page: String?
    private var pagesOwed = 0
    private var latest: WKNavigation?

    /// `opener` is given the address of a link pressed in a take.
    init(opener: @escaping @MainActor (URL) -> Void = { NSWorkspace.shared.open($0) }) {
        self.opener = opener
    }

    /// Made when it is first shown.
    private(set) lazy var view: WKWebView = {
        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .nonPersistent()
        let view = PublishPreviewWebView(frame: .zero, configuration: configuration)
        view.navigationDelegate = self
        view.uiDelegate = self
        view.allowsBackForwardNavigationGestures = false
        return view
    }()

    func show(_ edition: Publishing.Edition) {
        guard edition.data != showing else { return }
        showing = edition.data
        page = edition.pageText
        load()
    }

    private func load() {
        guard let page else { return }
        pagesOwed += 1
        latest = view.loadHTMLString(page, baseURL: nil)
    }

    // MARK: Navigation

    func webView(
        _ webView: WKWebView, decidePolicyFor action: WKNavigationAction,
        decisionHandler: @escaping @MainActor @Sendable (WKNavigationActionPolicy) -> Void
    ) {
        let answer = PublishPreviewRule.answer(
            to: action.request.url, kind: action.navigationType, inNewWindow: action.targetFrame == nil,
            inMainFrame: action.targetFrame?.isMainFrame ?? false, pageOwed: pagesOwed > 0)
        switch answer {
        case .go:
            // By the whole address: the `URL` a web view gives for a move inside
            // `about:blank` has no `fragment`.
            if action.request.url?.absoluteString == PublishPreviewRule.page { pagesOwed -= 1 }
            decisionHandler(.allow)
        case .open(let url):
            decisionHandler(.cancel)
            opener(url)
        case .stay:
            decisionHandler(.cancel)
        }
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        // A page replaced before it was asked about is owed no longer.
        if navigation === latest { pagesOwed = 0 }
    }

    /// The page's process has gone, and the box is empty: the same page again.
    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) { load() }

    // MARK: New windows

    /// A window the page's script asks for by itself. None is ever made.
    func webView(
        _ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration,
        for action: WKNavigationAction, windowFeatures: WKWindowFeatures
    ) -> WKWebView? {
        if let url = PublishPreviewRule.openable(action.request.url) { opener(url) }
        return nil
    }
}

private final class PublishPreviewWebView: WKWebView {
    override func willOpenMenu(_ menu: NSMenu, with event: NSEvent) {
        super.willOpenMenu(menu, with: event)
        for item in menu.items where !PublishPreviewRule.staysInMenu(item.identifier?.rawValue) {
            menu.removeItem(item)
        }
    }
}

// MARK: - In the sheet

struct PublishPreview: NSViewRepresentable {
    let pane: PublishPreviewPane
    let edition: Publishing.Edition

    func makeNSView(context: Context) -> WKWebView { pane.view }
    func updateNSView(_ view: WKWebView, context: Context) { pane.show(edition) }
}
