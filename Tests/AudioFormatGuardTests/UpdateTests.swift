import XCTest
@testable import AudioFormatGuard

final class UpdateTests: XCTestCase {
    private let suite = "fi.sulopuisto.audio-format-guard.update-tests"

    override func tearDown() {
        UserDefaults().removePersistentDomain(forName: suite)
    }

    func testTestVersionsAreOfferedOnlyWhenChosen() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        XCTAssertEqual(UpdateChannel.allowed(defaults: defaults), [])
        defaults.set(true, forKey: UpdateChannel.defaultsKey)
        XCTAssertEqual(UpdateChannel.allowed(defaults: defaults), ["test"])
        defaults.set(false, forKey: UpdateChannel.defaultsKey)
        XCTAssertEqual(UpdateChannel.allowed(defaults: defaults), [])
    }

    func testABuildWithoutAKeyDoesNotUpdateItself() {
        XCTAssertTrue(UpdateChannel.isConfigured(feedURL: "https://example.com/a.xml", publicKey: "key"))
        XCTAssertFalse(UpdateChannel.isConfigured(feedURL: "https://example.com/a.xml", publicKey: ""))
        XCTAssertFalse(UpdateChannel.isConfigured(feedURL: nil, publicKey: "key"))
    }

    func testATestVersionSaysWhichBuildItIs() {
        XCTAssertEqual(AppVersion.display(version: "26.12.02.2", testBuild: "bc6fd10"), "26.12.02.2 test bc6fd10")
        XCTAssertEqual(AppVersion.display(version: "26.12.02.2", testBuild: ""), "26.12.02.2")
        XCTAssertEqual(AppVersion.display(version: nil, testBuild: nil), "Development build")
    }
}
