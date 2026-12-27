/// A deliberate horizontal flick wins. A slow release at halfway keeps the starting side.
enum ThemeSnapRule {
    static func selectsLight(share: Double, velocity: Double, travel: Double, startedLight: Bool) -> Bool {
        if abs(velocity) >= 560 && abs(travel) >= 16 { return velocity > 0 }
        if share == 0.5 { return startedLight }
        return share > 0.5
    }
}
