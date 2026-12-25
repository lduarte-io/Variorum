//
//  MeasuringFence.swift
//  VariorumMobile
//
//  VM-297 — THE NO-REQUEST FENCE. This file is compiled into the measuring build
//  only (`MEASURING_BUILD`, the phone target's Debug configuration on the
//  measuring branch). The build reaches no server, and this is what holds that
//  whatever door is pressed and whatever the launch was given: a protocol class
//  that takes every request and fails it with the system's own "not connected"
//  error, so a door that asks says the sentence it says offline.
//  (R-A2, `notes/plans/vm-297-phone-editor-measuring-build.md`)
//
//  WHAT IT COVERS. A class registered here is asked by the SHARED session and
//  not by a session made from a configuration of its own (`NSURLSession.h`, on
//  `sharedSession` and on `protocolClasses`). Every client of the phone build
//  sends through the shared session. One that made its own would pass this fence.
//
//  WHAT IT DOES NOT COVER, because it is not a request of this app's: a link
//  handed to the system, which opens it in the browser.
//

#if MEASURING_BUILD

import Foundation
import Synchronization

nonisolated final class MeasuringFence: URLProtocol {
    private struct Refusals {
        var requests = 0
        var selfCheckRefused = false
    }

    private static let refusals = Mutex(Refusals())

    /// How many requests of the app's this process has refused. The launch's own check is not one of them, so the count
    /// is 0 when nothing asked.
    static var refusedRequests: Int { refusals.withLock { $0.requests } }

    /// Whether the fence met this launch's own check and refused it. False until it has. A count of 0 says that nothing
    /// asked only where this is true, so whatever carries the one carries the other.
    static var launchCheckPassed: Bool { refusals.withLock { $0.selfCheckRefused } }

    /// Registered before anything of the app is made, so no client can be built or used ahead of it.
    static func putUp() {
        URLProtocol.registerClass(MeasuringFence.self)
    }

    // MARK: The check at each launch

    /// What the check asks for. The address is this device's own loopback, written as a number so no name is looked up,
    /// and the port is the discard service's, which nothing here answers on. If the fence were not up, the request would
    /// be refused by this device itself, having gone nowhere else.
    private static let selfCheckAddress = URL(string: "https://127.0.0.1:9/measuring-self-check")!

    /// Asks once, through the same call the app's clients make, and says who refused. The fence notes the check when it
    /// meets it, so a refusal by anything else (a closed port, no network) is not taken for the fence's.
    static func checkItself() {
        Task.detached(priority: .utility) {
            var ask = URLRequest(
                url: Self.selfCheckAddress, cachePolicy: .reloadIgnoringLocalAndRemoteCacheData, timeoutInterval: 5)
            ask.httpShouldHandleCookies = false
            var answered = false
            do {
                _ = try await URLSession.shared.data(for: ask)
                answered = true
            } catch {}
            if !answered, Self.refusals.withLock({ $0.selfCheckRefused }) {
                MeasuringLog.say("fence: up; it refused the launch's own check")
            } else {
                MeasuringLog.shout("fence: NOT UP; the launch's own check was not refused by it")
            }
            // Every header carries both of the fence's numbers, so a launch that records has its header from here on.
            await MainActor.run {
                if MeasuringRecord.shared.isOn { MeasuringRecord.shared.writeHeader() }
            }
        }
    }

    // MARK: The refusal

    override class func canInit(with request: URLRequest) -> Bool { true }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    /// Called once for each request the session starts, where `canInit` may be asked several times: the count is here.
    override func startLoading() {
        if request.url == Self.selfCheckAddress {
            Self.refusals.withLock { $0.selfCheckRefused = true }
        } else {
            let count = Self.refusals.withLock { held in
                held.requests += 1
                return held.requests
            }
            MeasuringLog.say("fence: a request was refused (\(count) so far)")
        }
        client?.urlProtocol(self, didFailWithError: URLError(.notConnectedToInternet))
    }

    override func stopLoading() {}
}

#endif
