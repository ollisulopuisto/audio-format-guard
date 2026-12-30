// Selkeä — generated from tokens.json. Do not edit: change tokens.json and generate again.
// SwiftUI, macOS 13+. Colours follow the system's light/dark appearance.

import AppKit
import SwiftUI

public enum Selkea {}

extension Selkea {
    struct RGBA { let r, g, b, a: Double; init(_ r: Double, _ g: Double, _ b: Double, _ a: Double) { self.r = r; self.g = g; self.b = b; self.a = a } }

    static func dynamic(_ light: RGBA, _ dark: RGBA) -> Color {
        Color(nsColor: NSColor(name: nil) { appearance in
            let c = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua ? dark : light
            return NSColor(srgbRed: c.r, green: c.g, blue: c.b, alpha: c.a)
        })
    }

    /// Black or white, whichever has more contrast on the system accent; one of the two
    /// always reaches 4.5:1, so a filled button keeps the accent unchanged.
    static let textOnAccentFill = Color(nsColor: NSColor(name: nil) { _ in
        guard let a = NSColor.controlAccentColor.usingColorSpace(.sRGB) else { return .white }
        func lin(_ v: CGFloat) -> CGFloat { v <= 0.04045 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4) }
        let l = 0.2126 * lin(a.redComponent) + 0.7152 * lin(a.greenComponent) + 0.0722 * lin(a.blueComponent)
        return 1.05 / (l + 0.05) >= (l + 0.05) / 0.05 ? .white : .black
    })

    /// The system accent at the lightness of a teal token: the OKLCH lightness stays, the
    /// hue and chroma follow the accent, shifted and scaled as the teal's are (README,
    /// "Follow the system's accent, at the tokens' lightness"; the same sums as Kuulas's
    /// ui/system-accent.js). Teal in gives the teal back, so every contrast pair holds
    /// whichever accent the person picked. A raw accent does not: as text on a light
    /// surface none of the eight reaches 4.5:1.
    static func accentAt(_ light: RGBA, _ dark: RGBA) -> Color {
        Color(nsColor: NSColor(name: nil) { appearance in
            let teal = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua ? dark : light
            var c = teal
            appearance.performAsCurrentDrawingAppearance {
                if let a = NSColor.controlAccentColor.usingColorSpace(.sRGB) {
                    c = shaded(teal, by: RGBA(a.redComponent, a.greenComponent, a.blueComponent, 1))
                }
            }
            return NSColor(srgbRed: c.r, green: c.g, blue: c.b, alpha: c.a)
        })
    }

    /// The teal whose hue and chroma stand for "the accent": `accent` in the light theme.
    static let accentBase = RGBA(0.027, 0.439, 0.373, 1)

    static func shaded(_ teal: RGBA, by accent: RGBA) -> RGBA {
        let (_, accentC, accentH) = oklch(accent)
        let (_, baseC, baseH) = oklch(accentBase)
        let (l, c, h) = oklch(teal)
        let hue = h + accentH - baseH
        var (low, high) = (0.0, c * accentC / baseC)
        var rgb = linearRGB(l, high, hue)
        // Out of sRGB: lower the chroma until it fits. The lightness never moves.
        if !inGamut(rgb) {
            for _ in 0..<24 {
                let mid = (low + high) / 2
                if inGamut(linearRGB(l, mid, hue)) { low = mid } else { high = mid }
            }
            rgb = linearRGB(l, low, hue)
        }
        func gamma(_ v: Double) -> Double {
            let v = min(1, max(0, v))
            return v <= 0.0031308 ? 12.92 * v : 1.055 * pow(v, 1 / 2.4) - 0.055
        }
        return RGBA(gamma(rgb.0), gamma(rgb.1), gamma(rgb.2), teal.a)
    }

    private static func inGamut(_ c: (Double, Double, Double)) -> Bool {
        [c.0, c.1, c.2].allSatisfy { $0 >= -1e-6 && $0 <= 1 + 1e-6 }
    }

    /// sRGB to OKLCH: lightness, chroma, hue in radians (Björn Ottosson's OKLab).
    private static func oklch(_ c: RGBA) -> (Double, Double, Double) {
        func lin(_ v: Double) -> Double { v <= 0.04045 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4) }
        let (r, g, b) = (lin(c.r), lin(c.g), lin(c.b))
        let l = cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b)
        let m = cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b)
        let s = cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b)
        let lightness = 0.2104542553 * l + 0.793617785 * m - 0.0040720468 * s
        let x = 1.9779984951 * l - 2.428592205 * m + 0.4505937099 * s
        let y = 0.0259040371 * l + 0.7827717662 * m - 0.808675766 * s
        return (lightness, hypot(x, y), atan2(y, x))
    }

    private static func linearRGB(_ lightness: Double, _ chroma: Double, _ hue: Double) -> (Double, Double, Double) {
        let (x, y) = (chroma * cos(hue), chroma * sin(hue))
        let l = pow(lightness + 0.3963377774 * x + 0.2158037573 * y, 3)
        let m = pow(lightness - 0.1055613458 * x - 0.0638541728 * y, 3)
        let s = pow(lightness - 0.0894841775 * x - 1.291485548 * y, 3)
        return (
            4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
            -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
            -0.0041960863 * l - 0.7034186147 * m + 1.707614701 * s
        )
    }
}

// MARK: Colour: semantic tokens, light and dark

public extension Selkea {
    enum Colors {
        /// Behind everything; the 1 px gaps between docks.
        public static let surfaceApp = dynamic(.init(0.706, 0.733, 0.757, 1), .init(0.059, 0.071, 0.078, 1))
        /// Timeline background.
        public static let surfaceLane = dynamic(.init(0.847, 0.863, 0.875, 1), .init(0.075, 0.09, 0.102, 1))
        /// The current track's lane and header (↑/↓ cursor)
        public static let surfaceLaneCurrent = dynamic(.init(0.737, 0.863, 0.835, 1), .init(0.09, 0.133, 0.145, 1))
        /// Headers, panels, top and status bars.
        public static let surfacePanel = dynamic(.init(0.812, 0.831, 0.847, 1), .init(0.09, 0.106, 0.118, 1))
        /// Popovers, palette, toasts (with --shadow-raised)
        public static let surfaceRaised = dynamic(.init(0.914, 0.925, 0.933, 1), .init(0.118, 0.137, 0.153, 1))
        /// Inputs, wells, key chips.
        public static let surfaceSunken = dynamic(.init(0.89, 0.906, 0.918, 1), .init(0.063, 0.075, 0.086, 1))
        /// kuulas semantic token --surface-hover (ui/tokens.css).
        public static let surfaceHover = dynamic(.init(0.757, 0.78, 0.8, 1), .init(0.129, 0.153, 0.161, 1))
        /// Pressed controls, count pills.
        public static let surfaceActive = dynamic(.init(0.71, 0.737, 0.761, 1), .init(0.157, 0.188, 0.204, 1))
        /// Behind modal dialogs.
        public static let surfaceScrim = dynamic(.init(0.063, 0.094, 0.11, 0.32), .init(0, 0, 0, 0.5))
        /// Lane separators, list dividers.
        public static let borderSubtle = dynamic(.init(0.702, 0.729, 0.753, 1), .init(0.133, 0.157, 0.173, 1))
        /// Panel edges, controls at rest.
        public static let border = dynamic(.init(0.518, 0.557, 0.588, 1), .init(0.176, 0.208, 0.224, 1))
        /// Input outlines: >= 3:1 on panels.
        public static let borderStrong = dynamic(.init(0.333, 0.38, 0.416, 1), .init(0.4, 0.447, 0.478, 1))
        /// kuulas semantic token --text (ui/tokens.css).
        public static let text = dynamic(.init(0.055, 0.075, 0.086, 1), .init(0.906, 0.925, 0.933, 1))
        /// kuulas semantic token --text-secondary (ui/tokens.css).
        public static let textSecondary = dynamic(.init(0.149, 0.188, 0.212, 1), .init(0.667, 0.706, 0.725, 1))
        /// Still >= 4.5:1: body text, never decoration.
        public static let textTertiary = dynamic(.init(0.208, 0.255, 0.29, 1), .init(0.561, 0.604, 0.627, 1))
        /// Disabled only (exempt from contrast)
        public static let textDisabled = dynamic(.init(0.49, 0.529, 0.553, 1), .init(0.337, 0.376, 0.4, 1))
        /// Text on an accent fill: black or white, whichever reads better on the system accent (teal fallback: white in light, near-black in dark).
        /// Follows the system accent colour; the teal value is in `Fallback`.
        public static let textOnAccentFill = Selkea.textOnAccentFill
        /// Focus, range edges, selection edges: the system accent at the tokens' lightness.
        /// Follows the system accent colour; the teal value is in `Fallback`.
        public static let accent = accentAt(.init(0.027, 0.439, 0.373, 1), .init(0.239, 0.788, 0.702, 1))
        /// Filled buttons (the one primary action, Play): the system accent itself, unchanged.
        /// Follows the system accent colour; the teal value is in `Fallback`.
        public static let accentFill = Color(nsColor: .controlAccentColor)
        /// Hover on an accent fill: one step lighter or darker, away from its text.
        /// Follows the system accent colour; the teal value is in `Fallback`.
        public static let accentFillHover = Color(nsColor: .controlAccentColor.withSystemEffect(.rollover))
        /// Accent-coloured text on panels.
        /// Follows the system accent colour; the teal value is in `Fallback`.
        public static let accentText = accentAt(.init(0.016, 0.314, 0.247, 1), .init(0.353, 0.839, 0.761, 1))
        /// Selected rows, selected words.
        /// Follows the system accent colour; the teal value is in `Fallback`.
        public static let accentSubtle = accentAt(.init(0.596, 0.804, 0.761, 1), .init(0.075, 0.227, 0.208, 1))
        /// Gain only, independent of track identity.
        public static let controlGain = dynamic(.init(0.067, 0.341, 0.643, 1), .init(0.725, 0.855, 1, 1))
        /// Level blocks: downward gain change, not quality.
        public static let blockLevelCut = dynamic(.init(0.349, 0.439, 0.643, 1), .init(0.545, 0.643, 0.859, 1))
        /// Pan only; also marked with a dashed ring and dot.
        public static let controlPan = dynamic(.init(0.353, 0.204, 0.451, 1), .init(0.749, 0.576, 0.945, 1))
        /// kuulas semantic token --focus-ring (ui/tokens.css).
        /// Follows the system accent colour; the teal value is in `Fallback`.
        public static let focusRing = accentAt(.init(0.02, 0.369, 0.318, 1), .init(0.353, 0.839, 0.761, 1))
        /// Fills and strokes: solo, speed chip.
        public static let warn = dynamic(.init(0.612, 0.384, 0, 1), .init(0.941, 0.71, 0.29, 1))
        /// kuulas semantic token --warn-text (ui/tokens.css).
        public static let warnText = dynamic(.init(0.388, 0.227, 0, 1), .init(0.953, 0.757, 0.396, 1))
        /// kuulas semantic token --warn-subtle (ui/tokens.css).
        public static let warnSubtle = dynamic(.init(0.937, 0.851, 0.678, 1), .init(0.227, 0.173, 0.071, 1))
        /// kuulas semantic token --danger (ui/tokens.css).
        public static let danger = dynamic(.init(0.722, 0.173, 0.102, 1), .init(1, 0.467, 0.42, 1))
        /// kuulas semantic token --danger-text (ui/tokens.css).
        public static let dangerText = dynamic(.init(0.541, 0.122, 0.071, 1), .init(1, 0.541, 0.498, 1))
        /// kuulas semantic token --danger-subtle (ui/tokens.css).
        public static let dangerSubtle = dynamic(.init(0.937, 0.788, 0.761, 1), .init(0.239, 0.114, 0.106, 1))
        /// Text and icons on a danger fill (a destructive button, the record button). 6.2:1 light, 7.1:1 dark.
        public static let textOnDanger = dynamic(.init(1, 1, 1, 1), .init(0.165, 0.039, 0.024, 1))
        /// kuulas semantic token --ok (ui/tokens.css).
        public static let ok = dynamic(.init(0.086, 0.478, 0.251, 1), .init(0.435, 0.827, 0.604, 1))
        /// kuulas semantic token --ok-text (ui/tokens.css).
        public static let okText = dynamic(.init(0.043, 0.333, 0.188, 1), .init(0.498, 0.863, 0.651, 1))
        /// kuulas semantic token --playhead (ui/tokens.css).
        public static let playhead = dynamic(.init(0.788, 0.184, 0.106, 1), .init(1, 0.42, 0.341, 1))
        /// Where the last play started (hollow mark)
        public static let playStart = dynamic(.init(0.208, 0.255, 0.29, 1), .init(0.561, 0.604, 0.627, 1))
        /// In/out band on the scoped lanes.
        public static let selectionRange = dynamic(.init(0.027, 0.439, 0.373, 0.28), .init(0.239, 0.788, 0.702, 0.3))
        /// kuulas semantic token --gain-line (ui/tokens.css).
        public static let gainLine = dynamic(.init(0.055, 0.075, 0.086, 1), .init(0.906, 0.925, 0.933, 1))
        /// kuulas semantic token --automation-line (ui/tokens.css).
        public static let automationLine = dynamic(.init(0.149, 0.188, 0.212, 1), .init(0.667, 0.706, 0.725, 1))
        /// kuulas semantic token --ruler-text (ui/tokens.css).
        public static let rulerText = dynamic(.init(0.149, 0.188, 0.212, 1), .init(0.667, 0.706, 0.725, 1))
        /// kuulas semantic token --ruler-tick (ui/tokens.css).
        public static let rulerTick = dynamic(.init(0.4, 0.443, 0.478, 1), .init(0.29, 0.333, 0.357, 1))
        /// 2 px outline: neutral, works on every hue.
        public static let signalSelected = dynamic(.init(0.043, 0.067, 0.078, 1), .init(1, 1, 1, 1))
        /// Neutral; >= 1.6:1 apart from every waveform.
        public static let signalClipEdge = dynamic(.init(0.118, 0.137, 0.153, 1), .init(0.337, 0.376, 0.4, 1))
        /// Dashed: what a move takes along.
        public static let signalPartner = dynamic(.init(0.149, 0.188, 0.212, 1), .init(0.667, 0.706, 0.725, 1))
        /// kuulas semantic token --signal-muted-hatch (ui/tokens.css).
        public static let signalMutedHatch = dynamic(.init(0.055, 0.075, 0.086, 0.38), .init(0.906, 0.925, 0.933, 0.22))
        /// Dashed outline of narration placeholders.
        public static let signalPlaceholder = dynamic(.init(0.149, 0.188, 0.212, 1), .init(0.667, 0.706, 0.725, 1))
        /// kuulas semantic token --signal-provisional (ui/tokens.css).
        public static let signalProvisional = dynamic(.init(0.208, 0.255, 0.29, 1), .init(0.561, 0.604, 0.627, 1))
        /// Stripes and edges of cut candidates.
        public static let signalCandidate = dynamic(.init(0.722, 0.173, 0.102, 1), .init(1, 0.467, 0.42, 1))
        /// kuulas semantic token --signal-candidate-fill (ui/tokens.css).
        public static let signalCandidateFill = dynamic(.init(0.722, 0.173, 0.102, 0.14), .init(1, 0.467, 0.42, 0.13))
        /// A cut that kept its gap: edges and hatch.
        public static let signalSoftCut = dynamic(.init(0.722, 0.173, 0.102, 1), .init(1, 0.467, 0.42, 1))
        /// kuulas semantic token --signal-soft-cut-fill (ui/tokens.css).
        public static let signalSoftCutFill = dynamic(.init(0.722, 0.173, 0.102, 0.1), .init(1, 0.467, 0.42, 0.09))
        /// Corner brackets: same recording as the selection.
        public static let signalSibling = dynamic(.init(0.027, 0.439, 0.373, 1), .init(0.239, 0.788, 0.702, 1))
        /// What a transcript cut also removes.
        public static let signalCollateral = dynamic(.init(0.722, 0.173, 0.102, 1), .init(1, 0.467, 0.42, 1))
        /// kuulas semantic token --signal-collateral-fill (ui/tokens.css).
        public static let signalCollateralFill = dynamic(.init(0.722, 0.173, 0.102, 0.2), .init(1, 0.467, 0.42, 0.2))
        /// A preview is playing or shown (not committed)
        public static let signalPreview = dynamic(.init(0.027, 0.439, 0.373, 1), .init(0.239, 0.788, 0.702, 1))
        /// The Auto-Silence preview's veil.
        public static let signalPreviewFill = dynamic(.init(0.027, 0.439, 0.373, 0.22), .init(0.239, 0.788, 0.702, 0.16))
        /// The veil over a closed gate (lane colour)
        public static let signalGate = dynamic(.init(0.847, 0.863, 0.875, 1), .init(0.075, 0.09, 0.102, 1))
        /// Much darker: owner, 2026-11-20.
        public static let signalSilentBody = dynamic(.init(0.063, 0.094, 0.11, 0.35), .init(0, 0, 0, 0.75))
        /// Stripes over a silent body (paint.js): colour-independent.
        public static let signalSilentHatch = dynamic(.init(0.055, 0.075, 0.086, 0.38), .init(0.906, 0.925, 0.933, 0.22))
        /// kuulas semantic token --signal-gate-lock (ui/tokens.css).
        public static let signalGateLock = dynamic(.init(0.412, 0.235, 0, 1), .init(0.953, 0.757, 0.396, 1))
        /// kuulas semantic token --signal-gate-open (ui/tokens.css).
        public static let signalGateOpen = dynamic(.init(0.122, 0.255, 0.024, 1), .init(0.588, 0.757, 0.4, 1))
        /// The outline round a clip group.
        public static let signalGroup = dynamic(.init(0.149, 0.188, 0.212, 1), .init(0.667, 0.706, 0.725, 1))
        /// kuulas semantic token --signal-damaged (ui/tokens.css).
        public static let signalDamaged = dynamic(.init(0.722, 0.173, 0.102, 1), .init(1, 0.467, 0.42, 1))
        /// kuulas semantic token --signal-damaged-fill (ui/tokens.css).
        public static let signalDamagedFill = dynamic(.init(0.937, 0.788, 0.761, 1), .init(0.239, 0.114, 0.106, 1))
        /// kuulas semantic token --signal-removed (ui/tokens.css).
        public static let signalRemoved = dynamic(.init(0.722, 0.173, 0.102, 1), .init(1, 0.467, 0.42, 1))
        /// kuulas semantic token --signal-removed-fill (ui/tokens.css).
        public static let signalRemovedFill = dynamic(.init(0.722, 0.173, 0.102, 0.14), .init(1, 0.467, 0.42, 0.13))
        /// kuulas semantic token --signal-added (ui/tokens.css).
        public static let signalAdded = dynamic(.init(0.086, 0.478, 0.251, 1), .init(0.435, 0.827, 0.604, 1))
        /// Solid badge with the offset.
        public static let signalDrift = dynamic(.init(0.722, 0.173, 0.102, 1), .init(1, 0.467, 0.42, 1))
        /// kuulas semantic token --signal-drift-text (ui/tokens.css).
        public static let signalDriftText = dynamic(.init(1, 1, 1, 1), .init(0.102, 0.047, 0.043, 1))
        /// The cap on a clipped column.
        public static let signalClipping = dynamic(.init(0.722, 0.173, 0.102, 1), .init(1, 0.467, 0.42, 1))
        /// File mark chip background.
        public static let signalFileMark = dynamic(.init(0.914, 0.925, 0.933, 1), .init(0.059, 0.071, 0.078, 1))
        /// kuulas semantic token --signal-file-mark-text (ui/tokens.css).
        public static let signalFileMarkText = dynamic(.init(0.055, 0.075, 0.086, 1), .init(0.906, 0.925, 0.933, 1))
        /// kuulas semantic token --signal-free (ui/tokens.css).
        public static let signalFree = dynamic(.init(0.149, 0.188, 0.212, 1), .init(0.667, 0.706, 0.725, 1))
        /// Hairline (split) and notch (jump cut)
        public static let signalSeam = dynamic(.init(0.149, 0.188, 0.212, 1), .init(0.667, 0.706, 0.725, 1))
        /// kuulas semantic token --signal-takes (ui/tokens.css).
        public static let signalTakes = dynamic(.init(0.149, 0.188, 0.212, 1), .init(0.667, 0.706, 0.725, 1))
        /// kuulas semantic token --signal-note (ui/tokens.css).
        public static let signalNote = dynamic(.init(0.612, 0.384, 0, 1), .init(0.941, 0.71, 0.29, 1))
        /// kuulas semantic token --signal-sync (ui/tokens.css).
        public static let signalSync = dynamic(.init(0.149, 0.188, 0.212, 1), .init(0.667, 0.706, 0.725, 1))
        /// kuulas semantic token --signal-tether (ui/tokens.css).
        public static let signalTether = dynamic(.init(0.149, 0.188, 0.212, 1), .init(0.667, 0.706, 0.725, 1))
        /// Strip pattern: solid.
        public static let roleSpeech = dynamic(.init(0.149, 0.188, 0.212, 1), .init(0.667, 0.706, 0.725, 1))
        /// Strip pattern: dotted.
        public static let roleMusic = dynamic(.init(0.478, 0.443, 0.369, 1), .init(0.557, 0.522, 0.447, 1))
        /// kuulas semantic token --track-0-wave (ui/tokens.css).
        public static let track0Wave = dynamic(.init(0.067, 0.341, 0.643, 1), .init(0.369, 0.604, 0.906, 1))
        /// kuulas semantic token --track-1-wave (ui/tokens.css).
        public static let track1Wave = dynamic(.init(0.58, 0.376, 0, 1), .init(0.98, 0.769, 0.388, 1))
        /// kuulas semantic token --track-2-wave (ui/tokens.css).
        public static let track2Wave = dynamic(.init(0.678, 0.271, 0.42, 1), .init(0.875, 0.478, 0.608, 1))
        /// kuulas semantic token --track-3-wave (ui/tokens.css).
        public static let track3Wave = dynamic(.init(0, 0.471, 0.616, 1), .init(0.38, 0.89, 1, 1))
        /// kuulas semantic token --track-4-wave (ui/tokens.css).
        public static let track4Wave = dynamic(.init(0.392, 0.192, 0.522, 1), .init(0.647, 0.498, 0.816, 1))
        /// kuulas semantic token --track-5-wave (ui/tokens.css).
        public static let track5Wave = dynamic(.init(0.306, 0.525, 0.149, 1), .init(0.588, 0.757, 0.4, 1))
        /// kuulas semantic token --track-music-wave (ui/tokens.css).
        public static let trackMusicWave = dynamic(.init(0.463, 0.412, 0.31, 1), .init(0.71, 0.667, 0.573, 1))
        /// kuulas semantic token --track-0-body (ui/tokens.css).
        public static let track0Body = dynamic(.init(0.925, 0.957, 1, 1), .init(0.098, 0.141, 0.192, 1))
        /// kuulas semantic token --track-1-body (ui/tokens.css).
        public static let track1Body = dynamic(.init(0.984, 0.949, 0.902, 1), .init(0.165, 0.129, 0.071, 1))
        /// kuulas semantic token --track-2-body (ui/tokens.css).
        public static let track2Body = dynamic(.init(1, 0.937, 0.953, 1), .init(0.184, 0.114, 0.133, 1))
        /// kuulas semantic token --track-3-body (ui/tokens.css).
        public static let track3Body = dynamic(.init(0.906, 0.969, 0.988, 1), .init(0.071, 0.149, 0.18, 1))
        /// kuulas semantic token --track-4-body (ui/tokens.css).
        public static let track4Body = dynamic(.init(0.969, 0.941, 0.992, 1), .init(0.153, 0.122, 0.18, 1))
        /// kuulas semantic token --track-5-body (ui/tokens.css).
        public static let track5Body = dynamic(.init(0.933, 0.965, 0.918, 1), .init(0.118, 0.149, 0.086, 1))
        /// kuulas semantic token --track-music-body (ui/tokens.css).
        public static let trackMusicBody = dynamic(.init(0.949, 0.941, 0.925, 1), .init(0.141, 0.129, 0.11, 1))
        /// kuulas semantic token --track-0-body-alt (ui/tokens.css).
        public static let track0BodyAlt = dynamic(.init(0.831, 0.898, 0.984, 1), .init(0.141, 0.2, 0.275, 1))
        /// kuulas semantic token --track-1-body-alt (ui/tokens.css).
        public static let track1BodyAlt = dynamic(.init(0.953, 0.886, 0.796, 1), .init(0.235, 0.184, 0.098, 1))
        /// kuulas semantic token --track-2-body-alt (ui/tokens.css).
        public static let track2BodyAlt = dynamic(.init(0.973, 0.855, 0.886, 1), .init(0.263, 0.161, 0.192, 1))
        /// kuulas semantic token --track-3-body-alt (ui/tokens.css).
        public static let track3BodyAlt = dynamic(.init(0.8, 0.922, 0.961, 1), .init(0.098, 0.212, 0.255, 1))
        /// kuulas semantic token --track-4-body-alt (ui/tokens.css).
        public static let track4BodyAlt = dynamic(.init(0.918, 0.867, 0.961, 1), .init(0.22, 0.173, 0.255, 1))
        /// kuulas semantic token --track-5-body-alt (ui/tokens.css).
        public static let track5BodyAlt = dynamic(.init(0.851, 0.914, 0.82, 1), .init(0.169, 0.212, 0.125, 1))
        /// kuulas semantic token --track-music-body-alt (ui/tokens.css).
        public static let trackMusicBodyAlt = dynamic(.init(0.894, 0.882, 0.855, 1), .init(0.2, 0.188, 0.165, 1))
        /// kuulas semantic token --track-0-edge (ui/tokens.css).
        public static let track0Edge = dynamic(.init(0.106, 0.345, 0.62, 1), .init(0.408, 0.608, 0.859, 1))
        /// kuulas semantic token --track-1-edge (ui/tokens.css).
        public static let track1Edge = dynamic(.init(0.627, 0.404, 0, 1), .init(0.812, 0.639, 0.329, 1))
        /// kuulas semantic token --track-2-edge (ui/tokens.css).
        public static let track2Edge = dynamic(.init(0.663, 0.286, 0.42, 1), .init(0.839, 0.502, 0.612, 1))
        /// kuulas semantic token --track-3-edge (ui/tokens.css).
        public static let track3Edge = dynamic(.init(0, 0.518, 0.663, 1), .init(0.314, 0.725, 0.875, 1))
        /// kuulas semantic token --track-4-edge (ui/tokens.css).
        public static let track4Edge = dynamic(.init(0.388, 0.204, 0.506, 1), .init(0.612, 0.471, 0.769, 1))
        /// kuulas semantic token --track-5-edge (ui/tokens.css).
        public static let track5Edge = dynamic(.init(0.318, 0.522, 0.184, 1), .init(0.58, 0.725, 0.427, 1))
        /// kuulas semantic token --track-music-edge (ui/tokens.css).
        public static let trackMusicEdge = dynamic(.init(0.478, 0.443, 0.369, 1), .init(0.557, 0.522, 0.447, 1))
        /// kuulas semantic token --track-0-label (ui/tokens.css).
        public static let track0Label = dynamic(.init(0.086, 0.278, 0.506, 1), .init(0.725, 0.855, 1, 1))
        /// kuulas semantic token --track-1-label (ui/tokens.css).
        public static let track1Label = dynamic(.init(0.412, 0.235, 0, 1), .init(0.941, 0.827, 0.639, 1))
        /// kuulas semantic token --track-2-label (ui/tokens.css).
        public static let track2Label = dynamic(.init(0.455, 0.161, 0.271, 1), .init(1, 0.773, 0.835, 1))
        /// kuulas semantic token --track-3-label (ui/tokens.css).
        public static let track3Label = dynamic(.init(0, 0.247, 0.337, 1), .init(0.651, 0.886, 0.984, 1))
        /// kuulas semantic token --track-4-label (ui/tokens.css).
        public static let track4Label = dynamic(.init(0.353, 0.204, 0.451, 1), .init(0.902, 0.796, 0.984, 1))
        /// kuulas semantic token --track-5-label (ui/tokens.css).
        public static let track5Label = dynamic(.init(0.122, 0.255, 0.024, 1), .init(0.784, 0.882, 0.694, 1))
        /// kuulas semantic token --track-music-label (ui/tokens.css).
        public static let trackMusicLabel = dynamic(.init(0.31, 0.278, 0.208, 1), .init(0.847, 0.816, 0.749, 1))
        /// The bus spine, its group band and its badge text.
        public static let bus1Spine = dynamic(.init(0.349, 0.439, 0.643, 1), .init(0.545, 0.643, 0.859, 1))
        /// kuulas semantic token --bus-1-band (ui/tokens.css).
        public static let bus1Band = dynamic(.init(0.349, 0.439, 0.643, 0.07), .init(0.545, 0.643, 0.859, 0.09))
        /// kuulas semantic token --bus-1-text (ui/tokens.css).
        public static let bus1Text = dynamic(.init(0.216, 0.298, 0.475, 1), .init(0.745, 0.82, 0.976, 1))
        /// kuulas semantic token --bus-2-spine (ui/tokens.css).
        public static let bus2Spine = dynamic(.init(0.475, 0.455, 0.208, 1), .init(0.675, 0.659, 0.408, 1))
        /// kuulas semantic token --bus-2-band (ui/tokens.css).
        public static let bus2Band = dynamic(.init(0.475, 0.455, 0.208, 0.07), .init(0.675, 0.659, 0.408, 0.09))
        /// kuulas semantic token --bus-2-text (ui/tokens.css).
        public static let bus2Text = dynamic(.init(0.329, 0.31, 0.067, 1), .init(0.839, 0.831, 0.655, 1))
        /// kuulas semantic token --bus-3-spine (ui/tokens.css).
        public static let bus3Spine = dynamic(.init(0.557, 0.373, 0.537, 1), .init(0.765, 0.569, 0.745, 1))
        /// kuulas semantic token --bus-3-band (ui/tokens.css).
        public static let bus3Band = dynamic(.init(0.557, 0.373, 0.537, 0.07), .init(0.765, 0.569, 0.745, 0.09))
        /// kuulas semantic token --bus-3-text (ui/tokens.css).
        public static let bus3Text = dynamic(.init(0.396, 0.235, 0.384, 1), .init(0.91, 0.765, 0.894, 1))
        /// kuulas semantic token --bus-4-spine (ui/tokens.css).
        public static let bus4Spine = dynamic(.init(0.608, 0.38, 0.278, 1), .init(0.824, 0.58, 0.471, 1))
        /// kuulas semantic token --bus-4-band (ui/tokens.css).
        public static let bus4Band = dynamic(.init(0.608, 0.38, 0.278, 0.07), .init(0.824, 0.58, 0.471, 0.09))
        /// kuulas semantic token --bus-4-text (ui/tokens.css).
        public static let bus4Text = dynamic(.init(0.443, 0.243, 0.149, 1), .init(0.957, 0.773, 0.694, 1))
        /// kuulas semantic token --bus-5-spine (ui/tokens.css).
        public static let bus5Spine = dynamic(.init(0, 0.361, 0.29, 1), .init(0.569, 0.863, 0.78, 1))
        /// kuulas semantic token --bus-5-band (ui/tokens.css).
        public static let bus5Band = dynamic(.init(0, 0.361, 0.29, 0.07), .init(0.569, 0.863, 0.78, 0.09))
        /// kuulas semantic token --bus-5-text (ui/tokens.css).
        public static let bus5Text = dynamic(.init(0, 0.333, 0.271, 1), .init(0.698, 0.894, 0.835, 1))
        /// kuulas semantic token --bus-6-spine (ui/tokens.css).
        public static let bus6Spine = dynamic(.init(0.318, 0.259, 0.475, 1), .init(0.808, 0.757, 0.98, 1))
        /// kuulas semantic token --bus-6-band (ui/tokens.css).
        public static let bus6Band = dynamic(.init(0.318, 0.259, 0.475, 0.07), .init(0.808, 0.757, 0.98, 0.09))
        /// kuulas semantic token --bus-6-text (ui/tokens.css).
        public static let bus6Text = dynamic(.init(0.294, 0.243, 0.431, 1), .init(0.851, 0.82, 0.976, 1))
        /// kuulas semantic token --bus-7-spine (ui/tokens.css).
        public static let bus7Spine = dynamic(.init(0.4, 0.275, 0, 1), .init(0.902, 0.773, 0.561, 1))
        /// kuulas semantic token --bus-7-band (ui/tokens.css).
        public static let bus7Band = dynamic(.init(0.4, 0.275, 0, 0.07), .init(0.902, 0.773, 0.561, 0.09))
        /// kuulas semantic token --bus-7-text (ui/tokens.css).
        public static let bus7Text = dynamic(.init(0.369, 0.259, 0.02, 1), .init(0.922, 0.831, 0.686, 1))
        /// kuulas semantic token --bus-8-spine (ui/tokens.css).
        public static let bus8Spine = dynamic(.init(0.463, 0.212, 0.239, 1), .init(0.98, 0.714, 0.729, 1))
        /// kuulas semantic token --bus-8-band (ui/tokens.css).
        public static let bus8Band = dynamic(.init(0.463, 0.212, 0.239, 0.07), .init(0.98, 0.714, 0.729, 0.09))
        /// kuulas semantic token --bus-8-text (ui/tokens.css).
        public static let bus8Text = dynamic(.init(0.424, 0.204, 0.227, 1), .init(0.98, 0.788, 0.8, 1))
        /// User clip labels: never set automatically.
        public static let label1 = dynamic(.init(0.765, 0.31, 0.294, 1), .init(0.969, 0.522, 0.49, 1))
        /// kuulas semantic token --label-2 (ui/tokens.css).
        public static let label2 = dynamic(.init(0.722, 0.376, 0, 1), .init(0.918, 0.576, 0.267, 1))
        /// kuulas semantic token --label-3 (ui/tokens.css).
        public static let label3 = dynamic(.init(0.588, 0.467, 0, 1), .init(0.78, 0.663, 0.165, 1))
        /// kuulas semantic token --label-4 (ui/tokens.css).
        public static let label4 = dynamic(.init(0.165, 0.49, 0.196, 1), .init(0.431, 0.761, 0.447, 1))
        /// kuulas semantic token --label-5 (ui/tokens.css).
        public static let label5 = dynamic(.init(0.122, 0.49, 0.812, 1), .init(0.376, 0.69, 1, 1))
        /// kuulas semantic token --label-6 (ui/tokens.css).
        public static let label6 = dynamic(.init(0.561, 0.373, 0.753, 1), .init(0.749, 0.576, 0.945, 1))

        /// The teal accent, for anything that cannot read the system accent colour.
        public enum Fallback {
            public static let accent = dynamic(.init(0.027, 0.439, 0.373, 1), .init(0.239, 0.788, 0.702, 1))
            public static let accentFill = dynamic(.init(0.027, 0.439, 0.373, 1), .init(0.239, 0.788, 0.702, 1))
            public static let accentFillHover = dynamic(.init(0.02, 0.376, 0.31, 1), .init(0.353, 0.839, 0.761, 1))
            public static let accentText = dynamic(.init(0.016, 0.314, 0.247, 1), .init(0.353, 0.839, 0.761, 1))
            public static let accentSubtle = dynamic(.init(0.596, 0.804, 0.761, 1), .init(0.075, 0.227, 0.208, 1))
            public static let textOnAccentFill = dynamic(.init(1, 1, 1, 1), .init(0.016, 0.129, 0.114, 1))
            public static let focusRing = dynamic(.init(0.02, 0.369, 0.318, 1), .init(0.353, 0.839, 0.761, 1))
        }
    }
}

// MARK: Type: the system font at the scale's sizes; mono for numbers

public extension Selkea {
    enum Fonts {
        /// Ruler labels, badges, key chips. Line height 1.25.
        public static func textXs(_ density: Density = .comfortable) -> Font { .system(size: density.size(12, compact: 11, monitor: 10), weight: .regular, design: .default) }
        /// Controls, panel headers, meta. Line height 1.25.
        public static func textSm(_ density: Density = .comfortable) -> Font { .system(size: density.size(13, compact: 12, monitor: 11), weight: .medium, design: .default) }
        /// Body: the default. Line height 1.5.
        public static func textMd(_ density: Density = .comfortable) -> Font { .system(size: density.size(14, compact: 12, monitor: 12), weight: .regular, design: .default) }
        /// Dialog titles. Line height 1.25.
        public static func textLg(_ density: Density = .comfortable) -> Font { .system(size: density.size(17, compact: 14, monitor: 13), weight: .semibold, design: .default) }
        /// Transcript reading text, at most 62ch a line. Line height 1.85.
        public static func transcript(_ density: Density = .comfortable) -> Font { .system(size: density.size(17, compact: 14, monitor: 13), weight: .regular, design: .default) }
        /// The timecode in the transport corner. Line height 1.25.
        public static func timecode(_ density: Density = .comfortable) -> Font { .system(size: density.size(24, compact: 18, monitor: 16), weight: .medium, design: .monospaced) }
    }
}

// MARK: Space

public extension Selkea {
    enum Space {
        /// Spacing step on the 4 px grid (two half steps for dense rows).
        public static let s1: CGFloat = 2
        /// Spacing step on the 4 px grid (two half steps for dense rows).
        public static let s2: CGFloat = 4
        /// Spacing step on the 4 px grid (two half steps for dense rows).
        public static let s3: CGFloat = 6
        /// Spacing step on the 4 px grid (two half steps for dense rows).
        public static let s4: CGFloat = 8
        /// Spacing step on the 4 px grid (two half steps for dense rows).
        public static let s5: CGFloat = 12
        /// Spacing step on the 4 px grid (two half steps for dense rows).
        public static let s6: CGFloat = 16
        /// Spacing step on the 4 px grid (two half steps for dense rows).
        public static let s7: CGFloat = 24
        /// Spacing step on the 4 px grid (two half steps for dense rows).
        public static let s8: CGFloat = 32
    }
}

// MARK: Radius

public extension Selkea {
    enum Radius {
        /// Badges on clips, key chips.
        public static let xs: CGFloat = 2
        /// Buttons, inputs, chips in toolbars.
        public static let sm: CGFloat = 4
        /// Popovers, cards, list rows.
        public static let md: CGFloat = 6
        /// Dialogs, the command palette.
        public static let lg: CGFloat = 10
        /// State chips.
        public static let pill: CGFloat = 999
    }
}

// MARK: Shadows: a blur plus a 1 px ring, per theme. Apply with .selkeaShadow(Selkea.Shadows.raised).

public extension Selkea {
    struct Shadow { public let color: Color; public let radius: CGFloat; public let x: CGFloat; public let y: CGFloat; public let ring: Color }
    enum Shadows {
        /// Popovers, the palette, toasts (on surface-raised).
        public static let raised = Shadow(color: dynamic(.init(0.063, 0.094, 0.11, 0.14), .init(0, 0, 0, 0.45)), radius: 10, x: 0, y: 6, ring: dynamic(.init(0.063, 0.094, 0.11, 0.08), .init(0.176, 0.208, 0.224, 1)))
        // dark theme blur 24px, y 8px; the light geometry is used for both
        /// Modal dialogs.
        public static let dialog = Shadow(color: dynamic(.init(0.063, 0.094, 0.11, 0.22), .init(0, 0, 0, 0.6)), radius: 24, x: 0, y: 18, ring: dynamic(.init(0.063, 0.094, 0.11, 0.08), .init(0.176, 0.208, 0.224, 1)))
        // dark theme blur 56px, y 20px; the light geometry is used for both
    }
}

public extension View {
    /// A raised or dialog surface: the 1 px ring, then the blur.
    func selkeaShadow(_ s: Selkea.Shadow, cornerRadius: CGFloat) -> some View {
        overlay(RoundedRectangle(cornerRadius: cornerRadius).stroke(s.ring, lineWidth: 1))
            .shadow(color: s.color, radius: s.radius, x: s.x, y: s.y)
    }
}

// MARK: Density: comfortable (default), compact, and monitor for a monitoring surface. Read it from the environment.

public extension Selkea {
    /// `monitor` is for a small surface that is read, not edited (Small surfaces, Monitoring surfaces):
    /// its own type scale (10 · 11 · 12 · 13 · 16) and compact's layout sizes.
    enum Density: Sendable { case comfortable, compact, monitor }

    struct Metrics: Sendable {
        public let topbarH: CGFloat
        public let statusbarH: CGFloat
        public let cornerH: CGFloat
        public let rulerH: CGFloat
        public let headsW: CGFloat
        public let sidebarW: CGFloat
        public let controlH: CGFloat
        public let controlHLg: CGFloat
        public let controlHSm: CGFloat
        public let targetMin: CGFloat
        public let laneH: CGFloat
        public let checkSize: CGFloat
        public let padPanel: CGFloat
        public let padInline: CGFloat
        public let rowGap: CGFloat
        public let formLabelW: CGFloat
        public let formLabelWPanel: CGFloat
        public let listGap: CGFloat
        public let listPadY: CGFloat

        public static let comfortable = Metrics(topbarH: 52, statusbarH: 32, cornerH: 72, rulerH: 24, headsW: 160, sidebarW: 360, controlH: 32, controlHLg: 40, controlHSm: 28, targetMin: 44, laneH: 80, checkSize: 16, padPanel: 20, padInline: 16, rowGap: 10, formLabelW: 200, formLabelWPanel: 128, listGap: 6, listPadY: 10)
        public static let compact = Metrics(topbarH: 38, statusbarH: 22, cornerH: 72, rulerH: 24, headsW: 160, sidebarW: 280, controlH: 22, controlHLg: 26, controlHSm: 18, targetMin: 24, laneH: 40, checkSize: 16, padPanel: 12, padInline: 12, rowGap: 4, formLabelW: 168, formLabelWPanel: 112, listGap: 4, listPadY: 6)

        /// Monitor density uses compact's layout sizes; only its type is smaller.
        public static func of(_ density: Density) -> Metrics { density == .comfortable ? comfortable : compact }
    }
}

extension Selkea.Density {
    /// The type size for this density.
    func size(_ comfortable: CGFloat, compact: CGFloat, monitor: CGFloat) -> CGFloat {
        switch self {
        case .comfortable: return comfortable
        case .compact: return compact
        case .monitor: return monitor
        }
    }
}

private struct SelkeaDensityKey: EnvironmentKey { static let defaultValue: Selkea.Density = .comfortable }

public extension EnvironmentValues {
    var selkeaDensity: Selkea.Density {
        get { self[SelkeaDensityKey.self] }
        set { self[SelkeaDensityKey.self] = newValue }
    }
}

// MARK: Motion. With Reduce motion (or the app's Animation: off) use no animation at all.

public extension Selkea {
    enum Duration {
        /// Hover, press.
        public static let fast: Double = 0.09
        /// Chips appearing, tabs, toasts in and out.
        public static let base: Double = 0.14
        /// A panel or row changing height.
        public static let layout: Double = 0.12
        /// A gap closing, new rows arriving, a far jump.
        public static let slow: Double = 0.24
        /// The "this changed" flash after undo or redo.
        public static let flash: Double = 0.6
    }

    enum Easing {
        /// Everything that enters or moves.
        public static func standard(_ duration: Double) -> Animation { .timingCurve(0.2, 0, 0, 1, duration: duration) }
        /// What leaves.
        public static func exit(_ duration: Double) -> Animation { .timingCurve(0.4, 0, 1, 1, duration: duration) }
    }

    /// The animation to use, or nil when the system asks for reduced motion.
    static func animation(_ duration: Double, reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : Easing.standard(duration)
    }
}
