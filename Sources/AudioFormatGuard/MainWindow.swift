import SwiftUI

struct MainWindow: View {
    @EnvironmentObject private var manager: AudioDeviceManager
    @EnvironmentObject private var whatsNew: WhatsNewState

    private var formatChoices: [AudioFormatChoice] { manager.selectedDevice?.choices ?? [] }
    private var selectedSampleRate: Int? { manager.selectedFormat?.sampleRate }
    private var selectedBitDepth: Int? { manager.selectedFormat?.bitDepth }
    private var selectedChannels: Int? { manager.selectedFormat?.channels }

    // Optimization: Deduplicate and sort choices directly via a Set into sorted options,
    // avoiding multiple intermediate array allocations from chained map, filter, Set, and sorted.
    private var sampleRates: [SelectionOption] {
        var uniqueRates = Set<Int>()
        for choice in formatChoices {
            uniqueRates.insert(choice.sampleRate)
        }
        return uniqueRates.sorted().map {
            // Optimization: Formats sample rate directly without instantiating dummy AudioFormatChoice structs.
            SelectionOption(value: $0, label: AudioFormatChoice.rateLabel(for: $0))
        }
    }

    private var bitDepths: [SelectionOption] {
        guard let selectedSampleRate else { return [] }
        var uniqueDepths = Set<Int>()
        for choice in formatChoices where choice.sampleRate == selectedSampleRate {
            uniqueDepths.insert(choice.bitDepth)
        }
        return uniqueDepths.sorted().map { SelectionOption(value: $0, label: "\($0)-bit") }
    }

    private var channelCounts: [SelectionOption] {
        guard let selectedSampleRate, let selectedBitDepth else { return [] }
        var uniqueChannels = Set<Int>()
        for choice in formatChoices
            where choice.sampleRate == selectedSampleRate && choice.bitDepth == selectedBitDepth {
            uniqueChannels.insert(choice.channels)
        }
        return uniqueChannels.sorted().map { SelectionOption(value: $0, label: channelLabel($0)) }
    }

    private func chooseSampleRate(_ rate: Int) {
        guard let current = manager.selectedFormat else { return }
        manager.selectedFormat = bestChoice(for: rate, bitDepth: current.bitDepth, channels: current.channels)
    }

    private func chooseBitDepth(_ depth: Int) {
        guard let current = manager.selectedFormat else { return }
        manager.selectedFormat = bestChoice(for: current.sampleRate, bitDepth: depth,
                                            channels: current.channels)
    }

    private func chooseChannels(_ channels: Int) {
        guard let current = manager.selectedFormat else { return }
        manager.selectedFormat = formatChoices.first {
            $0.sampleRate == current.sampleRate && $0.bitDepth == current.bitDepth && $0.channels == channels
        }
    }

    // Optimization: Single-pass search directly over formatChoices avoids allocating an
    // intermediate filtered array and short-circuits immediately upon finding an exact match.
    private func bestChoice(for rate: Int, bitDepth: Int, channels: Int) -> AudioFormatChoice? {
        var depthMatch: AudioFormatChoice?
        var channelMatch: AudioFormatChoice?
        var firstAtRate: AudioFormatChoice?

        for choice in formatChoices where choice.sampleRate == rate {
            if choice.bitDepth == bitDepth && choice.channels == channels {
                return choice
            }
            if depthMatch == nil && choice.bitDepth == bitDepth {
                depthMatch = choice
            }
            if channelMatch == nil && choice.channels == channels {
                channelMatch = choice
            }
            if firstAtRate == nil {
                firstAtRate = choice
            }
        }
        return depthMatch ?? channelMatch ?? firstAtRate
    }

    private func channelLabel(_ count: Int) -> String {
        switch count {
        case 1: return "1 · Mono"
        case 2: return "2 · Stereo"
        case 6: return "6 · 5.1"
        case 8: return "8 · 7.1"
        default: return "\(count) channels"
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Selkea.Space.s6) {
                deviceSection
                formatSection
                activitySection
            }
            .padding(Selkea.Metrics.comfortable.padPanel)
        }
        .frame(minWidth: 640, minHeight: 480)
        .background(Selkea.Colors.surfacePanel)
        .sheet(isPresented: Binding(
            get: { !whatsNew.pendingSections.isEmpty },
            set: { if !$0 { whatsNew.dismissWithoutRecording() } }
        )) {
            WhatsNewSheet(title: "What’s new in \(whatsNew.currentVersion)",
                          sections: whatsNew.pendingSections,
                          onClose: { whatsNew.acknowledge() })
        }
        .sheet(isPresented: $whatsNew.showingHistory) {
            WhatsNewSheet(title: "What’s new",
                          sections: whatsNew.historySections,
                          onClose: { whatsNew.showingHistory = false })
        }
        .onAppear {
            manager.refresh()
            whatsNew.checkForUpgrade()
        }
    }

    private var deviceSection: some View {
        SelkeaSection(title: "Output device") {
            HStack(spacing: Selkea.Space.s4) {
                Picker("Output device", selection: Binding(
                    get: { manager.selectedUID ?? "" },
                    set: { manager.chooseDevice($0.isEmpty ? nil : $0) }
                )) {
                    Text("Choose an output device").tag("")
                    ForEach(manager.devices) { device in
                        Text(device.name + (device.isAlive ? "" : " · Offline")).tag(device.id)
                    }
                    // The chosen device keeps its place in the menu while it is off.
                    if let uid = manager.selectedUID, manager.selectedDevice == nil {
                        Text("Chosen device · Offline").tag(uid)
                    }
                }
                .labelsHidden()
                .pickerStyle(.menu)
                .fixedSize()
                if manager.selectedUID != nil, !manager.isConnected {
                    SelkeaChip(text: "Waiting for device")
                }
                Spacer(minLength: 0)
                Button { manager.refresh() } label: { Image(systemName: "arrow.clockwise") }
                    .help("Refresh devices (⌘R)")
                    .accessibilityLabel("Refresh devices")
            }
        }
    }

    private var formatSection: some View {
        SelkeaSection(title: "Preferred format") {
            HStack(alignment: .top, spacing: Selkea.Space.s8) {
                formatValue("Current", manager.currentFormat?.summary)
                formatValue("Preferred", manager.selectedFormat?.summary)
            }
            if let reason = emptyReason {
                Text(reason.text)
                    .font(Selkea.Fonts.textMd())
                    .foregroundStyle(Selkea.Colors.textSecondary)
            } else {
                // Keep the picker compact without offering unsupported cross-product modes.
                HStack(alignment: .top, spacing: Selkea.Space.s5) {
                    SelectionColumn(title: "Sample rate", options: sampleRates,
                                    selection: selectedSampleRate, onSelect: chooseSampleRate)
                    SelectionColumn(title: "Bit depth", options: bitDepths,
                                    selection: selectedBitDepth, onSelect: chooseBitDepth)
                    SelectionColumn(title: "Channels", options: channelCounts,
                                    selection: selectedChannels, onSelect: chooseChannels)
                }
                HelpText("Each column only offers values that work with the ones before it.")
            }
            if let error = manager.lastError {
                Label(error, systemImage: "exclamationmark.triangle.fill")
                    .font(Selkea.Fonts.textSm())
                    .foregroundStyle(Selkea.Colors.dangerText)
            }
            HStack(alignment: .top, spacing: Selkea.Space.s6) {
                VStack(alignment: .leading, spacing: Selkea.Space.s2) {
                    Toggle("Restore this format automatically", isOn: $manager.automaticallyRestore)
                        .toggleStyle(.checkbox)
                        .font(Selkea.Fonts.textMd())
                        .disabled(manager.selectedUID == nil)
                    HelpText("Sets it again when the device comes back or its formats change.")
                }
                Spacer(minLength: 0)
                Button(manager.applying ? "Applying…" : "Apply Format") { manager.applySelectedFormat() }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(!manager.canApply)
                    .help("Apply format (⌘↩)\nChanges the device’s output format now.")
            }
        }
    }

    private var activitySection: some View {
        SelkeaSection(title: "Recent activity") {
            if manager.activity.isEmpty {
                Text("Format changes appear here.")
                    .font(Selkea.Fonts.textSm())
                    .foregroundStyle(Selkea.Colors.textSecondary)
            } else {
                ForEach(manager.activity.prefix(4), id: \.self) { line in
                    Text(line)
                        .font(Selkea.Fonts.textSm())
                        .monospacedDigit()
                        .foregroundStyle(Selkea.Colors.textSecondary)
                        .lineLimit(1)
                        .help(line)
                }
            }
        }
    }

    private var emptyReason: FormatEmptyReason? {
        FormatEmptyReason(hasDevices: !manager.devices.isEmpty, hasSelection: manager.selectedUID != nil,
                          isConnected: manager.isConnected, hasChoices: !formatChoices.isEmpty)
    }

    private func formatValue(_ label: String, _ value: String?) -> some View {
        VStack(alignment: .leading, spacing: Selkea.Space.s1) {
            Text(label).font(Selkea.Fonts.textXs()).foregroundStyle(Selkea.Colors.textSecondary)
            Text(value ?? "—").font(Selkea.Fonts.textMd()).monospacedDigit()
                .foregroundStyle(Selkea.Colors.text)
        }
        .accessibilityElement(children: .combine)
    }
}

/// Why there are no formats to choose from. Each reason has its own way out, so each has
/// its own words.
enum FormatEmptyReason: CaseIterable {
    case noDevices, nothingChosen, waiting, noFormats

    init?(hasDevices: Bool, hasSelection: Bool, isConnected: Bool, hasChoices: Bool) {
        if hasChoices { return nil }
        if hasSelection {
            self = isConnected ? .noFormats : .waiting
        } else {
            self = hasDevices ? .nothingChosen : .noDevices
        }
    }

    var text: String {
        switch self {
        case .noDevices: return "No output devices found. Turn one on, then refresh."
        case .nothingChosen: return "Choose an output device to see its formats."
        case .waiting: return "The device is off or disconnected. Its formats appear when it comes back."
        case .noFormats: return "This device offers no formats that can be set here."
        }
    }
}

private struct SelectionOption: Identifiable {
    let value: Int
    let label: String
    var id: Int { value }
}

private struct SelectionColumn: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let title: String
    let options: [SelectionOption]
    let selection: Int?
    let onSelect: (Int) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Selkea.Space.s3) {
            Text(title)
                .font(Selkea.Fonts.textSm())
                .foregroundStyle(Selkea.Colors.textSecondary)
                .accessibilityAddTraits(.isHeader)
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(spacing: Selkea.Space.s1) {
                        ForEach(options) { option in
                            Button(option.label) { onSelect(option.value) }
                                .buttonStyle(OptionButtonStyle(isSelected: selection == option.value))
                                .accessibilityAddTraits(selection == option.value ? .isSelected : [])
                                .id(option.value)
                        }
                    }
                    .padding(Selkea.Space.s2)
                }
                .frame(height: 160)
                .background(Selkea.Colors.surfaceSunken, in: RoundedRectangle(cornerRadius: Selkea.Radius.md))
                .accessibilityLabel(title)
                .onAppear { scrollToSelection(proxy: proxy, animated: false) }
                .onSelectionChange(of: selection) { scrollToSelection(proxy: proxy, animated: true) }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func scrollToSelection(proxy: ScrollViewProxy, animated: Bool) {
        guard let selection else { return }
        DispatchQueue.main.async {
            withAnimation(animated ? Selkea.animation(Selkea.Duration.slow, reduceMotion: reduceMotion) : nil) {
                proxy.scrollTo(selection, anchor: .center)
            }
        }
    }
}

private extension View {
    @ViewBuilder
    func onSelectionChange<V: Equatable>(of value: V, action: @escaping () -> Void) -> some View {
        if #available(macOS 14.0, *) {
            self.onChange(of: value) { _, _ in action() }
        } else {
            self.onChange(of: value) { _ in action() }
        }
    }
}
