import SwiftUI

/// Selkeä's form row: right-aligned labels in one column, every field on the same edge.
private struct PaneRow<Field: View>: View {
    let label: String
    @ViewBuilder let field: Field

    var body: some View {
        GridRow {
            Text(label)
                .font(Selkea.Fonts.textMd())
                .foregroundStyle(Selkea.Colors.text)
                .multilineTextAlignment(.trailing)
                .frame(width: Selkea.Metrics.comfortable.formLabelW, alignment: .trailing)
            VStack(alignment: .leading, spacing: Selkea.Space.s2) { field }
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

struct GeneralPane: View {
    @ObservedObject var updater: AppUpdater
    @AppStorage(UpdateChannel.defaultsKey) private var offerTestVersions = false

    var body: some View {
        Grid(alignment: .leadingFirstTextBaseline, horizontalSpacing: Selkea.Space.s5,
             verticalSpacing: Selkea.Metrics.comfortable.rowGap) {
            PaneRow(label: "Version") {
                HStack(spacing: Selkea.Space.s5) {
                    Text(AppVersion.current)
                        .font(Selkea.Fonts.textMd())
                        .monospacedDigit()
                        .foregroundStyle(Selkea.Colors.text)
                        .textSelection(.enabled)
                    Button("Check for Updates…") { updater.checkForUpdates() }
                        .disabled(!updater.canCheckForUpdates)
                }
                HelpText(updateHelp)
            }
            PaneRow(label: "Test versions") {
                Toggle("Offer test versions too", isOn: $offerTestVersions)
                    .toggleStyle(.checkbox)
                    .font(Selkea.Fonts.textMd())
                    .disabled(!updater.isEnabled)
                HelpText("Try new things early. If you turn this off, a test version stays "
                         + "until the next release replaces it.")
            }
        }
        .padding(Selkea.Metrics.comfortable.padPanel)
        .frame(width: 640, alignment: .leading)
        .fixedSize(horizontal: false, vertical: true)
    }

    private var updateHelp: String {
        guard updater.isEnabled else {
            return "This copy does not update itself. Install new versions by hand."
        }
        if let version = updater.pendingVersion { return "Version \(version) is available." }
        return "New versions are looked for once a day."
    }
}
