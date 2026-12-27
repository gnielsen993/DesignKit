import SwiftUI
import DesignKit

/// Scale chroma around each color's linear luminance. Stop at the first
/// channel boundary so a vivid accent keeps its hue and contrast.
enum PaletteIntensity {
    static func hasColor(_ colors: ThemeColors) -> Bool {
        [colors.background, colors.surfaceFocus, colors.accentPrimary, colors.textPrimary].contains {
            let rgb = $0.resolve(in: EnvironmentValues())
            return max(rgb.red, rgb.green, rgb.blue) - min(rgb.red, rgb.green, rgb.blue) > 0.001
        }
    }

    static func adjust(_ color: Color, amount: Double) -> Color {
        guard amount != 0 else { return color }
        let rgb = color.resolve(in: EnvironmentValues())
        let channels = [Double(rgb.linearRed), Double(rgb.linearGreen), Double(rgb.linearBlue)]
        let y = channels[0] * 0.2126 + channels[1] * 0.7152 + channels[2] * 0.0722
        var factor = max(0, 1 + amount)
        for channel in channels where channel != y {
            let edge: Double = channel > y ? 1 : 0
            factor = min(factor, max(0, (edge - y) / (channel - y)))
        }
        let result = channels.map { y + factor * ($0 - y) }
        return Color(.sRGBLinear, red: result[0], green: result[1], blue: result[2])
    }

    static func tune(_ source: LabChoice, mode: ColorScheme, finish: SurfaceFinish,
                     amount: Double) -> LabChoice {
        guard amount != 0 else { return source }
        let colors = source.resolve(mode, finish).colors
        var overrides = mode == .dark ? source.dark : source.light
        overrides.background = adjust(colors.background, amount: amount)
        overrides.surface = adjust(colors.surfaceFocus, amount: amount)
        overrides.accentPrimary = adjust(colors.accentPrimary, amount: amount)
        overrides.textPrimary = adjust(colors.textPrimary, amount: amount)
        overrides.textSecondary = adjust(colors.textSecondary, amount: amount)
        var result = source
        if mode == .dark { result.dark = overrides } else { result.light = overrides }
        return result
    }
}
