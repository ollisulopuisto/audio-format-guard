import AppKit
import SwiftUI

/// Everything that lives as long as the app, and the two windows it owns.
@MainActor
final class AppModel {
    static let shared = AppModel()

    let manager = AudioDeviceManager()
    let whatsNew = WhatsNewState()
    let updater = AppUpdater()

    private(set) lazy var mainWindow = AppWindowController { [manager, whatsNew] in
        WindowFactory.main(MainWindow().environmentObject(manager).environmentObject(whatsNew))
    }
    private(set) lazy var settingsWindow = AppWindowController { [updater] in
        WindowFactory.settings(general: GeneralPane(updater: updater))
    }

    func showWhatsNew() {
        mainWindow.show()
        whatsNew.showHistory()
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        AppModel.shared.updater.start()
        AppModel.shared.mainWindow.show()
    }

    /// Opening the app again, from Finder or Spotlight, brings its window back.
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        AppModel.shared.mainWindow.show()
        return false
    }
}

@main
@MainActor
struct AudioFormatGuardApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var delegate
    @StateObject private var manager = AppModel.shared.manager

    var body: some Scene {
        MenuBarExtra {
            // Read at a glance and not edited: Selkeä's monitor density.
            MenuBarView(model: .shared, updater: AppModel.shared.updater)
                .environmentObject(manager)
                .environment(\.selkeaDensity, .monitor)
        } label: {
            Label("Audio Format Guard", systemImage: manager.isConnected ? "waveform" : "waveform.slash")
        }
        .menuBarExtraStyle(.window)
        .commands {
            AppCommands(model: .shared, manager: manager, updater: AppModel.shared.updater)
        }
    }

    init() {
        NSApplication.shared.setActivationPolicy(.accessory)
    }
}
