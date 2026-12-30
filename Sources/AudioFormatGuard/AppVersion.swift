import Foundation

/// What the running copy calls itself. build-app.sh writes both values into Info.plist.
enum AppVersion {
    /// The commit of a test version, nil in a release.
    static var testBuild: String? {
        (Bundle.main.object(forInfoDictionaryKey: "AFGTestBuild") as? String).flatMap { $0.isEmpty ? nil : $0 }
    }

    static var current: String {
        display(version: Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String,
                testBuild: testBuild)
    }

    /// "26.12.02.2", or "26.12.02.2 test bc6fd10": the release a test version builds on,
    /// the word test, and which build it is. The update window says the same
    /// (scripts/make_appcast.py).
    static func display(version: String?, testBuild: String?) -> String {
        guard let version, !version.isEmpty else { return "Development build" }
        guard let testBuild, !testBuild.isEmpty else { return version }
        return "\(version) test \(testBuild)"
    }
}
