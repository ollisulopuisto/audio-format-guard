import SwiftUI

/// The menu bar, shown while one of the app's windows is open. Every command is here, and
/// one that cannot run now is disabled, never hidden.
struct AppCommands: Commands {
    let model: AppModel
    @ObservedObject var manager: AudioDeviceManager
    @ObservedObject var updater: AppUpdater
    @AppStorage(UpdateChannel.defaultsKey) private var offerTestVersions = false

    var body: some Commands {
        CommandGroup(after: .appInfo) {
            Button("Check for Updates…") { updater.checkForUpdates() }
                .disabled(!updater.canCheckForUpdates)
        }
        CommandGroup(replacing: .appSettings) {
            Button("Settings…") { model.settingsWindow.show() }
                .keyboardShortcut(",", modifiers: .command)
        }
        CommandGroup(replacing: .newItem) {
            Button("Open Main Window") { model.mainWindow.show() }
                .keyboardShortcut("0", modifiers: .command)
        }
        CommandMenu("Device") {
            Button("Apply Format") { manager.applySelectedFormat() }
                .keyboardShortcut(.return, modifiers: .command)
                .disabled(!manager.canApply)
            Toggle("Restore Automatically", isOn: $manager.automaticallyRestore)
                .disabled(manager.selectedUID == nil)
            Divider()
            Button("Refresh Devices") { manager.refresh() }
                .keyboardShortcut("r", modifiers: .command)
        }
        CommandGroup(replacing: .help) {
            Button("What’s New") { model.showWhatsNew() }
            Toggle("Offer Test Versions Too", isOn: $offerTestVersions)
                .disabled(!updater.isEnabled)
        }
    }
}
