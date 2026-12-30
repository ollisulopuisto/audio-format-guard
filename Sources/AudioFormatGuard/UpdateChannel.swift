import Foundation

/// Which builds the updater may offer: releases, or test versions as well.
///
/// There is one feed. scripts/make_appcast.py marks a test version in it with
/// `<sparkle:channel>test</sparkle:channel>`, and Sparkle passes over every marked item
/// whose channel the app does not name. Off unless the person chose it.
enum UpdateChannel {
    static let test = "test"
    static let defaultsKey = "offerTestVersions"

    /// Asked at every check, so the setting works without a restart.
    static func allowed(defaults: UserDefaults = .standard) -> Set<String> {
        defaults.bool(forKey: defaultsKey) ? [test] : []
    }

    /// Sparkle refuses updates without a key, and a build without a feed has nowhere to
    /// look. Local builds have no key and do not update themselves.
    static func isConfigured(feedURL: String?, publicKey: String?) -> Bool {
        !(feedURL ?? "").isEmpty && !(publicKey ?? "").isEmpty
    }
}
