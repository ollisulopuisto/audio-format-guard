import AppKit
import SwiftUI

/// An ordinary window of this menu-bar app, owned by the app and reused.
///
/// The app has no Dock icon and is not in Cmd-Tab, so a window behind another one could not
/// be found again. While any of these windows is open the app is therefore an ordinary app
/// (`.regular`), and goes back to the menu bar only (`.accessory`) when the last one closes.
@MainActor
final class AppWindowController: NSObject, NSWindowDelegate {
    private static var openWindows = Set<ObjectIdentifier>()

    private(set) var window: NSWindow?
    private let makeWindow: () -> NSWindow
    /// Once it has had the keyboard, stop raising it: the person may have moved on.
    private var hasBeenFront = false

    init(makeWindow: @escaping () -> NSWindow) {
        self.makeWindow = makeWindow
    }

    func show() {
        let window = self.window ?? prepare(makeWindow())
        self.window = window
        hasBeenFront = false
        Self.openWindows.insert(ObjectIdentifier(self))
        // Before activating: an accessory app may not be allowed to the front.
        NSApp.setActivationPolicy(.regular)
        if window.isMiniaturized { window.deminiaturize(nil) }
        raise(window)
        // The policy change reaches the window server a moment later, and an activate sent
        // before that is lost. Ask again until the window has the keyboard.
        for delay in [0.05, 0.15, 0.3, 0.6] {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
                guard let self, let window = self.window, window.isVisible, !self.hasBeenFront else { return }
                self.raise(window)
            }
        }
    }

    func windowDidBecomeKey(_ notification: Notification) {
        if NSApp.isActive { hasBeenFront = true }
    }

    func windowWillClose(_ notification: Notification) {
        Self.openWindows.remove(ObjectIdentifier(self))
        if Self.openWindows.isEmpty { NSApp.setActivationPolicy(.accessory) }
    }

    private func prepare(_ window: NSWindow) -> NSWindow {
        window.isReleasedWhenClosed = false
        window.collectionBehavior.insert(.moveToActiveSpace)
        window.delegate = self
        return window
    }

    private func raise(_ window: NSWindow) {
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
        window.orderFrontRegardless()
    }
}

/// The `MenuBarExtra` panel from the outside. It floats above ordinary windows and does not
/// close when the app opens one. SwiftUI cannot dismiss it, and hiding its window would
/// leave the icon needing two clicks, so this presses the icon as the person would.
@MainActor
enum MenuBarPanel {
    /// For something inside the open panel.
    static func close() {
        NSApp.windows.lazy.compactMap { statusButton(in: $0.contentView) }.first?.performClick(nil)
    }

    private static func statusButton(in view: NSView?) -> NSStatusBarButton? {
        guard let view else { return nil }
        if let button = view as? NSStatusBarButton { return button }
        return view.subviews.lazy.compactMap { statusButton(in: $0) }.first
    }
}

enum WindowFactory {
    @MainActor
    static func main<Content: View>(_ content: Content) -> NSWindow {
        let window = NSWindow(contentViewController: NSHostingController(rootView: content))
        window.title = "Audio Format Guard"
        window.styleMask = [.titled, .closable, .miniaturizable, .resizable]
        window.setContentSize(NSSize(width: 760, height: 720))
        window.center()
        window.setFrameAutosaveName("MainWindow")
        return window
    }

    /// The classic Mac Settings window: a toolbar of panes, and the pane's name as the
    /// title. There is one pane so far; the next topic is one more item here.
    @MainActor
    static func settings<General: View>(general: General) -> NSWindow {
        let pane = NSHostingController(rootView: general)
        pane.title = "General"
        let item = NSTabViewItem(viewController: pane)
        item.label = "General"
        item.image = NSImage(systemSymbolName: "gearshape", accessibilityDescription: nil)
        let tabs = NSTabViewController()
        tabs.tabStyle = .toolbar
        tabs.addTabViewItem(item)
        let window = NSWindow(contentViewController: tabs)
        window.styleMask = [.titled, .closable, .miniaturizable]
        window.toolbarStyle = .preference
        window.title = "General"
        window.setContentSize(pane.view.fittingSize)
        window.center()
        return window
    }
}
