import SwiftUI

/// The menu-bar panel: a monitoring surface. What is as it should be says nothing extra; a
/// device that is off is said in words and in the icon.
struct MenuBarView: View {
    let model: AppModel
    @ObservedObject var updater: AppUpdater
    @EnvironmentObject private var manager: AudioDeviceManager
    @Environment(\.selkeaDensity) private var density

    var body: some View {
        VStack(alignment: .leading, spacing: Selkea.Space.s4) {
            VStack(alignment: .leading, spacing: Selkea.Space.s3) {
                HStack(spacing: Selkea.Space.s3) {
                    Text(deviceTitle)
                        .font(Selkea.Fonts.textLg(density))
                        .foregroundStyle(Selkea.Colors.text)
                        .lineLimit(1)
                        .help(deviceTitle)
                    Spacer(minLength: 0)
                    if manager.selectedUID != nil, !manager.isConnected {
                        SelkeaChip(text: "Waiting for device")
                    }
                }
                value("Current", manager.currentFormat?.summary)
                value("Preferred", manager.selectedFormat?.summary)
                if manager.automaticallyRestore {
                    Text("Restores the preferred format automatically")
                        .font(Selkea.Fonts.textSm(density))
                        .foregroundStyle(Selkea.Colors.textSecondary)
                }
            }
            .padding(.horizontal, Selkea.Space.s4)
            Divider()
            VStack(spacing: 0) {
                if let version = updater.pendingVersion {
                    Button { MenuBarPanel.close(); updater.checkForUpdates() } label: {
                        Label("Update to \(version)", systemImage: "arrow.up.circle.fill")
                            .fontWeight(.semibold)
                            .foregroundStyle(Selkea.Colors.accentText)
                    }
                }
                Button("Open Audio Format Guard") { MenuBarPanel.close(); model.mainWindow.show() }
                Button("What’s New") { MenuBarPanel.close(); model.showWhatsNew() }
                Button("Settings…") { MenuBarPanel.close(); model.settingsWindow.show() }
                    .keyboardShortcut(",", modifiers: .command)
                    .help("Settings (⌘,)")
                Button("Quit Audio Format Guard") { NSApplication.shared.terminate(nil) }
                    .keyboardShortcut("q", modifiers: .command)
                    .help("Quit (⌘Q)")
            }
            .buttonStyle(PanelRowButtonStyle())
        }
        .padding(Selkea.Space.s4)
        .frame(width: 290)
        .onAppear { manager.refresh() }
    }

    private var deviceTitle: String {
        manager.selectedDevice?.name ?? (manager.selectedUID == nil ? "No device chosen" : "Chosen device")
    }

    private func value(_ label: String, _ value: String?) -> some View {
        HStack {
            Text(label).foregroundStyle(Selkea.Colors.textSecondary)
            Spacer()
            Text(value ?? "—").monospacedDigit().foregroundStyle(Selkea.Colors.text)
        }
        .font(Selkea.Fonts.textSm(density))
        .accessibilityElement(children: .combine)
    }
}
