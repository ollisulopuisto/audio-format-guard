import AppKit
import SwiftUI
import XCTest
@testable import AudioFormatGuard

/// Real AppKit: a window of a menu-bar app must be findable while it is open.
@MainActor
final class WindowTests: XCTestCase {
    private func makeController() -> AppWindowController {
        AppWindowController {
            NSWindow(contentRect: NSRect(x: 0, y: 0, width: 300, height: 200),
                     styleMask: [.titled, .closable, .miniaturizable], backing: .buffered, defer: false)
        }
    }

    func testTheAppIsOrdinaryUntilItsLastWindowCloses() throws {
        NSApplication.shared.setActivationPolicy(.accessory)
        let main = makeController(), settings = makeController()
        main.show()
        settings.show()
        let window = try XCTUnwrap(main.window)
        XCTAssertTrue(window.isVisible)
        XCTAssertEqual(NSApp.activationPolicy(), .regular)
        XCTAssertEqual(window.level, .normal)
        XCTAssertFalse(window.hidesOnDeactivate)
        XCTAssertTrue(window.collectionBehavior.contains(.moveToActiveSpace))

        settings.window?.close()
        XCTAssertEqual(NSApp.activationPolicy(), .regular, "the main window is still open")
        window.close()
        XCTAssertEqual(NSApp.activationPolicy(), .accessory)

        main.show()
        XCTAssertTrue(main.window === window, "a second show() reuses the window")
        XCTAssertEqual(NSApp.activationPolicy(), .regular)
        window.close()
    }

    func testSettingsIsTitledByItsPaneAndFitsIt() {
        _ = NSApplication.shared
        let window = WindowFactory.settings(general: GeneralPane(updater: AppUpdater()))
        XCTAssertEqual(window.title, "General")
        XCTAssertEqual(window.contentLayoutRect.width, 640, accuracy: 1)
        XCTAssertGreaterThan(window.contentLayoutRect.height, 80)
        XCTAssertLessThan(window.contentLayoutRect.height, 560)
    }

    func testEveryReasonForNoFormatsHasItsOwnWords() {
        func reason(devices: Bool, selection: Bool, connected: Bool, choices: Bool) -> FormatEmptyReason? {
            FormatEmptyReason(hasDevices: devices, hasSelection: selection, isConnected: connected, hasChoices: choices)
        }
        XCTAssertNil(reason(devices: true, selection: true, connected: true, choices: true))
        XCTAssertEqual(reason(devices: false, selection: false, connected: false, choices: false), .noDevices)
        XCTAssertEqual(reason(devices: true, selection: false, connected: false, choices: false), .nothingChosen)
        XCTAssertEqual(reason(devices: true, selection: true, connected: false, choices: false), .waiting)
        XCTAssertEqual(reason(devices: true, selection: true, connected: true, choices: false), .noFormats)
        XCTAssertEqual(Set(FormatEmptyReason.allCases.map(\.text)).count, FormatEmptyReason.allCases.count)
    }

    /// Pictures of every view in light and dark, for a person to look at.
    func testSnapshots() throws {
        guard let folder = ProcessInfo.processInfo.environment["AFG_SNAPSHOT_DIR"] else {
            throw XCTSkip("AFG_SNAPSHOT_DIR is not set")
        }
        _ = NSApplication.shared
        let directory = URL(fileURLWithPath: folder)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let choices = [44_100, 48_000, 96_000, 192_000].flatMap { rate in
            [16, 24].flatMap { depth in
                [2, 6, 8].map { AudioFormatChoice(sampleRate: rate, bitDepth: depth, channels: $0) }
            }
        }
        let amp = AudioOutputDevice(id: "amp", deviceID: 0, name: "DENON-AVR", isAlive: true,
                                    currentFormat: choices[0], choices: choices)
        let off = AudioOutputDevice(id: "amp", deviceID: 0, name: "DENON-AVR", isAlive: false,
                                    currentFormat: nil, choices: [])
        let connected = AudioDeviceManager(previewDevices: [amp], format: choices[23])
        let waiting = AudioDeviceManager(previewDevices: [off], format: choices[23])
        let views: [(String, NSSize?, AnyView)] = [
            ("main", NSSize(width: 760, height: 720), AnyView(MainWindow().environmentObject(connected))),
            ("main-waiting", NSSize(width: 760, height: 480), AnyView(MainWindow().environmentObject(waiting))),
            ("panel", nil, AnyView(panel(connected))),
            ("panel-waiting", nil, AnyView(panel(waiting))),
            ("settings", nil, AnyView(GeneralPane(updater: AppUpdater()))),
            ("whats-new", nil, AnyView(WhatsNewSheet(
                title: "What’s new in 1.2",
                sections: [ChangelogSection(version: "1.2", items: ["One thing.", "Another thing."])],
                onClose: {})))
        ]
        for (name, size, view) in views {
            for (theme, appearance) in [("light", NSAppearance.Name.aqua), ("dark", .darkAqua)] {
                let host = NSHostingView(rootView: view.environmentObject(WhatsNewState()))
                host.frame.size = size ?? host.fittingSize
                let window = NSWindow(contentRect: host.frame, styleMask: [.titled], backing: .buffered, defer: false)
                window.isReleasedWhenClosed = false
                window.appearance = NSAppearance(named: appearance)
                window.contentView = host
                window.orderFrontRegardless()
                RunLoop.main.run(until: Date().addingTimeInterval(0.4))
                let bitmap = try XCTUnwrap(host.bitmapImageRepForCachingDisplay(in: host.bounds))
                host.cacheDisplay(in: host.bounds, to: bitmap)
                let png = try XCTUnwrap(bitmap.representation(using: .png, properties: [:]))
                try png.write(to: directory.appendingPathComponent("\(name)-\(theme).png"))
                window.close()
            }
        }
    }

    private func panel(_ manager: AudioDeviceManager) -> some View {
        MenuBarView(model: .shared, updater: AppUpdater())
            .environmentObject(manager)
            .environment(\.selkeaDensity, .monitor)
            .background(Color(nsColor: .windowBackgroundColor))
    }
}
