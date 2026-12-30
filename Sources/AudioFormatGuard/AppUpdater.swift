import AppKit
import Combine
#if AFG_SPARKLE
import Sparkle
#endif

/// The app's updater: Sparkle, as in the owner's other apps. It reads the signed feed once
/// a day (Info.plist) and on Check for Updates….
///
/// This is a menu-bar app, so a scheduled check that finds something while another app is
/// in front opens no window: the panel then shows "Update to …". The standalone executable
/// is built without Sparkle and never updates itself.
final class AppUpdater: NSObject, ObservableObject {
    /// A newer version that was found and not shown. The panel offers it.
    @Published private(set) var pendingVersion: String?
    @Published private(set) var canCheckForUpdates = false

    #if AFG_SPARKLE
    private var controller: SPUStandardUpdaterController?

    func start() {
        guard UpdateChannel.isConfigured(
            feedURL: Bundle.main.object(forInfoDictionaryKey: "SUFeedURL") as? String,
            publicKey: Bundle.main.object(forInfoDictionaryKey: "SUPublicEDKey") as? String
        ) else { return }
        let controller = SPUStandardUpdaterController(
            startingUpdater: true, updaterDelegate: self, userDriverDelegate: self)
        self.controller = controller
        controller.updater.publisher(for: \.canCheckForUpdates)
            .receive(on: RunLoop.main)
            .assign(to: &$canCheckForUpdates)
    }

    var isEnabled: Bool { controller != nil }

    /// Asked for, so Sparkle shows its window with the answer either way.
    func checkForUpdates() {
        guard let controller else { return }
        NSApp.activate(ignoringOtherApps: true)
        controller.checkForUpdates(nil)
    }
    #else
    func start() {}
    var isEnabled: Bool { false }
    func checkForUpdates() {}
    #endif
}

#if AFG_SPARKLE
extension AppUpdater: SPUUpdaterDelegate {
    func allowedChannels(for updater: SPUUpdater) -> Set<String> {
        UpdateChannel.allowed()
    }
}

extension AppUpdater: SPUStandardUserDriverDelegate {
    var supportsGentleScheduledUpdateReminders: Bool { true }

    func standardUserDriverShouldHandleShowingScheduledUpdate(
        _ update: SUAppcastItem, andInImmediateFocus immediateFocus: Bool
    ) -> Bool {
        immediateFocus
    }

    func standardUserDriverWillHandleShowingUpdate(
        _ handleShowingUpdate: Bool, forUpdate update: SUAppcastItem, state: SPUUserUpdateState
    ) {
        guard !handleShowingUpdate else { return }
        let version = update.displayVersionString
        DispatchQueue.main.async { self.pendingVersion = version }
    }

    func standardUserDriverWillFinishUpdateSession() {
        DispatchQueue.main.async { self.pendingVersion = nil }
    }
}
#endif
