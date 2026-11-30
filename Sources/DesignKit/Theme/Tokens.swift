import SwiftUI

public struct ThemeColors {
    public let background: Color
    public let surface: Color
    public let surfaceElevated: Color
    public let border: Color
    public let textPrimary: Color
    public let textSecondary: Color
    public let textTertiary: Color
    public let accentPrimary: Color
    public let accentSecondary: Color
    public let highlight: Color
    public let success: Color
    public let warning: Color
    public let danger: Color
    public let fillPressed: Color
    public let fillSelected: Color
    public let fillDisabled: Color
    /// Fill for keys, fields, steppers and other controls that need a
    /// visible body to be usable. Equals `surface` unless a
    /// `SurfaceFinish` separates them.
    public let surfaceControl: Color
    /// The one dominant surface on a screen (the next decision, the thing
    /// being acted on). Equals `surface` unless a `SurfaceFinish` lifts it.
    public let surfaceFocus: Color

    /// Per-preset 8-color palette for Minesweeper adjacency numbers 1–8 (THEME-02).
    /// Length MUST be 8 once resolved through the production resolver path.
    /// Read via the `Theme.gameNumber(_:)` extension (see `Theme.swift`).
    public let gameNumberPalette: [Color]

    /// Optional override used when `gameNumberPalette` fails the Wong-palette
    /// audit on a given preset (D-15). Loud presets that ship a tuned default
    /// palette but cannot satisfy ΔE thresholds use this to surface a
    /// CVD-friendly fallback transparently. nil = use `gameNumberPalette`.
    public let gameNumberPaletteWongSafe: [Color]?

    public init(
        background: Color,
        surface: Color,
        surfaceElevated: Color,
        border: Color,
        textPrimary: Color,
        textSecondary: Color,
        textTertiary: Color,
        accentPrimary: Color,
        accentSecondary: Color,
        highlight: Color,
        success: Color,
        warning: Color,
        danger: Color,
        fillPressed: Color,
        fillSelected: Color,
        fillDisabled: Color,
        gameNumberPalette: [Color] = [],
        gameNumberPaletteWongSafe: [Color]? = nil,
        surfaceControl: Color? = nil,
        surfaceFocus: Color? = nil
    ) {
        self.surfaceControl = surfaceControl ?? surface
        self.surfaceFocus = surfaceFocus ?? surface
        self.background = background
        self.surface = surface
        self.surfaceElevated = surfaceElevated
        self.border = border
        self.textPrimary = textPrimary
        self.textSecondary = textSecondary
        self.textTertiary = textTertiary
        self.accentPrimary = accentPrimary
        self.accentSecondary = accentSecondary
        self.highlight = highlight
        self.success = success
        self.warning = warning
        self.danger = danger
        self.fillPressed = fillPressed
        self.fillSelected = fillSelected
        self.fillDisabled = fillDisabled
        self.gameNumberPalette = gameNumberPalette
        self.gameNumberPaletteWongSafe = gameNumberPaletteWongSafe
    }

    /// A copy with the surface roles replaced; everything else kept.
    func replacingSurfaces(
        background: Color,
        surface: Color,
        surfaceElevated: Color,
        surfaceControl: Color,
        surfaceFocus: Color,
        border: Color
    ) -> ThemeColors {
        ThemeColors(
            background: background, surface: surface, surfaceElevated: surfaceElevated,
            border: border, textPrimary: textPrimary, textSecondary: textSecondary,
            textTertiary: textTertiary, accentPrimary: accentPrimary,
            accentSecondary: accentSecondary, highlight: highlight, success: success,
            warning: warning, danger: danger, fillPressed: fillPressed,
            fillSelected: fillSelected, fillDisabled: fillDisabled,
            gameNumberPalette: gameNumberPalette,
            gameNumberPaletteWongSafe: gameNumberPaletteWongSafe,
            surfaceControl: surfaceControl, surfaceFocus: surfaceFocus
        )
    }
}

public struct ChartTokens {
    public let chart1: Color
    public let chart2: Color
    public let chart3: Color
    public let chart4: Color
    public let chart5: Color
    public let chart6: Color
    public let gridlineOpacity: Double
    public let axisLabelOpacity: Double

    public init(
        chart1: Color,
        chart2: Color,
        chart3: Color,
        chart4: Color,
        chart5: Color,
        chart6: Color,
        gridlineOpacity: Double,
        axisLabelOpacity: Double
    ) {
        self.chart1 = chart1
        self.chart2 = chart2
        self.chart3 = chart3
        self.chart4 = chart4
        self.chart5 = chart5
        self.chart6 = chart6
        self.gridlineOpacity = gridlineOpacity
        self.axisLabelOpacity = axisLabelOpacity
    }
}
