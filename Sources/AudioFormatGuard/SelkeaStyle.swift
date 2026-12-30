import SwiftUI

// This app's pieces on top of Selkeä, the shared design system. SelkeaTokens.swift is
// generated there and copied as it is, never edited. scripts/tests/test_selkea.py refuses
// colour, font, radius and shadow literals everywhere but in these two files: a value the
// tokens do not have is one to ask Selkeä for, not one to invent here.

/// A titled group of controls: flat, with a 1 px border and no shadow.
struct SelkeaSection<Content: View>: View {
    @Environment(\.colorSchemeContrast) private var contrast
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: Selkea.Space.s5) {
            Text(title)
                .font(Selkea.Fonts.textLg())
                .foregroundStyle(Selkea.Colors.text)
                .accessibilityAddTraits(.isHeader)
            content
        }
        .padding(Selkea.Space.s6)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Selkea.Colors.surfaceRaised, in: RoundedRectangle(cornerRadius: Selkea.Radius.md))
        .overlay(
            RoundedRectangle(cornerRadius: Selkea.Radius.md)
                .strokeBorder(contrast == .increased ? Selkea.Colors.borderStrong : Selkea.Colors.border,
                              lineWidth: 1)
        )
    }
}

/// Help under a control. Increase contrast makes it one step stronger.
struct HelpText: View {
    @Environment(\.colorSchemeContrast) private var contrast
    let text: String

    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text)
            .font(Selkea.Fonts.textXs())
            .foregroundStyle(contrast == .increased ? Selkea.Colors.textSecondary : Selkea.Colors.textTertiary)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// A state in words. A pill is for a state or a count, never for an action.
struct SelkeaChip: View {
    @Environment(\.selkeaDensity) private var density
    let text: String

    var body: some View {
        Text(text)
            .font(Selkea.Fonts.textXs(density))
            .fontWeight(.medium)
            .lineLimit(1)
            .foregroundStyle(Selkea.Colors.textSecondary)
            .padding(.horizontal, Selkea.Space.s4)
            .padding(.vertical, Selkea.Space.s1)
            .overlay(Capsule().strokeBorder(Selkea.Colors.border, lineWidth: 1))
    }
}

/// The one main action of a view: the system accent as it is, with black or white text,
/// whichever reads. `.borderedProminent` paints white, which fails on the light accents.
struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        PrimaryBody(configuration: configuration)
    }

    private struct PrimaryBody: View {
        @Environment(\.isEnabled) private var isEnabled
        @State private var hovering = false
        let configuration: ButtonStyleConfiguration

        private var fill: Color {
            guard isEnabled else { return Selkea.Colors.surfacePanel }
            return hovering || configuration.isPressed ? Selkea.Colors.accentFillHover : Selkea.Colors.accentFill
        }

        var body: some View {
            configuration.label
                .font(Selkea.Fonts.textSm())
                .fontWeight(.semibold)
                .foregroundStyle(isEnabled ? Selkea.Colors.textOnAccentFill : Selkea.Colors.textDisabled)
                .padding(.horizontal, Selkea.Space.s6)
                .frame(minHeight: Selkea.Metrics.comfortable.controlH)
                .background(fill, in: RoundedRectangle(cornerRadius: Selkea.Radius.sm))
                .contentShape(RoundedRectangle(cornerRadius: Selkea.Radius.sm))
                .onHover { hovering = $0 }
        }
    }
}

/// A row in the menu-bar panel: nothing at rest, the hit area on hover. The type is small
/// there, the click target is not.
struct PanelRowButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        RowBody(configuration: configuration)
    }

    private struct RowBody: View {
        @Environment(\.selkeaDensity) private var density
        @State private var hovering = false
        let configuration: ButtonStyleConfiguration

        var body: some View {
            configuration.label
                .font(Selkea.Fonts.textMd(density))
                .foregroundStyle(Selkea.Colors.text)
                .padding(.horizontal, Selkea.Space.s4)
                .frame(maxWidth: .infinity, minHeight: Selkea.Metrics.compact.targetMin, alignment: .leading)
                .background(configuration.isPressed ? Selkea.Colors.surfaceActive
                            : hovering ? Selkea.Colors.surfaceHover : Color.clear,
                            in: RoundedRectangle(cornerRadius: Selkea.Radius.sm))
                .contentShape(Rectangle())
                .onHover { hovering = $0 }
        }
    }
}

/// One value of a "one of these" column. Selected shows in fill, outline and a tick, so it
/// survives a greyscale picture.
struct OptionButtonStyle: ButtonStyle {
    let isSelected: Bool

    func makeBody(configuration: Configuration) -> some View {
        OptionBody(configuration: configuration, isSelected: isSelected)
    }

    private struct OptionBody: View {
        @State private var hovering = false
        let configuration: ButtonStyleConfiguration
        let isSelected: Bool

        private var fill: Color {
            if isSelected { return Selkea.Colors.accentSubtle }
            if configuration.isPressed { return Selkea.Colors.surfaceActive }
            return hovering ? Selkea.Colors.surfaceHover : .clear
        }

        var body: some View {
            HStack(spacing: Selkea.Space.s3) {
                configuration.label.lineLimit(1)
                Spacer(minLength: 0)
                if isSelected { Image(systemName: "checkmark").accessibilityHidden(true) }
            }
            .font(Selkea.Fonts.textSm())
            .monospacedDigit()
            .foregroundStyle(Selkea.Colors.text)
            .padding(.horizontal, Selkea.Space.s4)
            .frame(maxWidth: .infinity, minHeight: Selkea.Metrics.comfortable.controlHSm)
            .background(fill, in: RoundedRectangle(cornerRadius: Selkea.Radius.sm))
            .overlay(
                RoundedRectangle(cornerRadius: Selkea.Radius.sm)
                    .strokeBorder(isSelected ? Selkea.Colors.accent.opacity(0.55) : .clear, lineWidth: 1)
            )
            .contentShape(Rectangle())
            .onHover { hovering = $0 }
        }
    }
}
