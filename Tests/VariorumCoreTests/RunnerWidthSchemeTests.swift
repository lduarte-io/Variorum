import Foundation
import Testing

/// The Mac app's test runs cap Swift Testing's width, set where the hosted run reads it.
///
/// With no cap, every case body of a target runs at once whenever Swift Testing runs in
/// parallel, and a test's own cooperative-pool hop then waits behind the whole run's queue (the
/// reading and the measurements: `notes/plans/fixes/vx-984-test-hygiene-flakes.md`). The hosted
/// Mac run takes the cap from the test host's launch environment, which the shared scheme's TEST
/// action supplies — never the launch action, whose environment is the Debug app's own launch.
/// The test action's own variables count only with `shouldUseLaunchSchemeArgsEnv = "NO"`: with
/// `"YES"` it takes the launch action's instead, and xcodebuild leaves its own out of the run it
/// hands the test host. Swift Testing ignores a malformed value without a word (anything but a
/// positive integer runs unbounded), so the pin reads the exact value.
@Suite("The Mac scheme's test action caps the test runner's width")
struct RunnerWidthSchemeTests {
    static let key = "SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH"
    static let width = "24"

    static let scheme = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent()  // Tests/VariorumCoreTests
        .deletingLastPathComponent()  // Tests
        .deletingLastPathComponent()  // repo root
        .appendingPathComponent("App/Variorum/Variorum.xcodeproj/xcshareddata/xcschemes/Variorum.xcscheme")

    @Test func theTestActionAloneSetsTheCap() throws {
        let document = try XMLDocument(contentsOf: Self.scheme)
        let testAction = try #require(try document.nodes(forXPath: "/Scheme/TestAction").first as? XMLElement)
        #expect(testAction.attribute(forName: "shouldUseLaunchSchemeArgsEnv")?.stringValue == "NO",
                "with YES the test action's own variables never reach the test host")

        let inTest = try document.nodes(
            forXPath: "/Scheme/TestAction/EnvironmentVariables/EnvironmentVariable[@key='\(Self.key)']")
        #expect(inTest.count == 1)
        let variable = try #require(inTest.first as? XMLElement)
        #expect(variable.attribute(forName: "value")?.stringValue == Self.width)
        #expect(variable.attribute(forName: "isEnabled")?.stringValue == "YES")

        let anywhere = try document.nodes(forXPath: "//EnvironmentVariable[@key='\(Self.key)']")
        #expect(anywhere.count == 1, "only the test action carries it: the launch action's environment is the Debug app's own")
    }
}
