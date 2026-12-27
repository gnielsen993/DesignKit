import SwiftUI
import DesignKit

@main
struct IntensityChecks {
    static func components(_ color: Color) -> [Float] {
        let rgb = color.resolve(in: EnvironmentValues())
        return [rgb.linearRed, rgb.linearGreen, rgb.linearBlue]
    }

    static func luminance(_ channels: [Float]) -> Float {
        channels[0] * 0.2126 + channels[1] * 0.7152 + channels[2] * 0.0722
    }

    static func palette(_ choice: LabChoice, _ mode: ColorScheme) -> [[Float]] {
        let c = choice.resolve(mode, .ruled).colors
        return [c.background, c.surfaceFocus, c.accentPrimary, c.textPrimary, c.textSecondary].map(components)
    }

    static func main() {
        let choices = LabChoice.spectrum(includeClassic: false) + LabChoice.greenReview
        for item in choices.flatMap(\.choices) {
            for mode in [ColorScheme.light, .dark] {
                let other: ColorScheme = mode == .light ? .dark : .light
                let original = palette(item, mode)
                for amount in [-1.0, -0.5, 0, 0.5, 1] {
                    let result = PaletteIntensity.tune(item, mode: mode, finish: .ruled, amount: amount)
                    precondition(palette(result, other) == palette(item, other))
                    let updated = palette(result, mode)
                    if amount == 0 { precondition(original == updated) }
                    for (before, after) in zip(original, updated) {
                        precondition(abs(luminance(before) - luminance(after)) < 0.0001, item.displayName)
                        if amount == -1 { precondition(after.max()! - after.min()! < 0.0001) }
                    }
                }
            }
        }
        let paper = LabChoice(base: .paper).resolve(.light, .ruled)
        precondition(!PaletteIntensity.hasColor(paper.colors))
        let sage = LabChoice(base: .sage).resolve(.light, .ruled)
        precondition(PaletteIntensity.hasColor(sage.colors))
        precondition(components(PaletteIntensity.adjust(sage.colors.accentPrimary, amount: 1))
                     != components(sage.colors.accentPrimary))
    }
}
