import Foundation

public protocol ThemeStorage {
    func loadMode() -> ThemeMode
    func saveMode(_ mode: ThemeMode)
    func loadPreset() -> ThemePreset
    func savePreset(_ preset: ThemePreset)
    func loadOverrides() -> ThemeOverrides?
    func saveOverrides(_ overrides: ThemeOverrides?)
    func loadActiveCustomID() -> UUID?
    func saveActiveCustomID(_ id: UUID?)
    func loadCustomThemes() -> [CustomTheme]
    func saveCustomThemes(_ customs: [CustomTheme])
    func loadSurfaceFinish() -> SurfaceFinish
    func saveSurfaceFinish(_ finish: SurfaceFinish)
}

public extension ThemeStorage {
    func loadActiveCustomID() -> UUID? { nil }
    func saveActiveCustomID(_ id: UUID?) {}
    func loadOverrides() -> ThemeOverrides? { nil }
    func saveOverrides(_ overrides: ThemeOverrides?) {}
    func loadCustomThemes() -> [CustomTheme] { [] }
    func saveCustomThemes(_ customs: [CustomTheme]) {}
    func loadSurfaceFinish() -> SurfaceFinish { .standard }
    func saveSurfaceFinish(_ finish: SurfaceFinish) {}
}

public final class UserDefaultsThemeStorage: ThemeStorage {
    private let defaults: UserDefaults
    private let modeKey: String
    private let presetKey: String
    private let overridesKey: String
    private let customsKey: String
    private let finishKey: String

    public init(
        defaults: UserDefaults = .standard,
        modeKey: String = "designkit.theme.mode",
        presetKey: String = "designkit.theme.preset",
        overridesKey: String = "designkit.theme.overrides",
        customsKey: String = "designkit.theme.customs",
        finishKey: String = "designkit.theme.surfaceFinish"
    ) {
        self.finishKey = finishKey
        self.defaults = defaults
        self.modeKey = modeKey
        self.presetKey = presetKey
        self.overridesKey = overridesKey
        self.customsKey = customsKey
    }

    public func loadMode() -> ThemeMode {
        guard let raw = defaults.string(forKey: modeKey), let mode = ThemeMode(rawValue: raw) else {
            return .system
        }
        return mode
    }

    public func saveMode(_ mode: ThemeMode) {
        defaults.set(mode.rawValue, forKey: modeKey)
    }

    public func loadPreset() -> ThemePreset {
        guard let raw = defaults.string(forKey: presetKey), let preset = ThemePreset(rawValue: raw) else {
            return DesignKitConfig.firstLaunchDefaultPreset
        }
        return preset
    }

    public func savePreset(_ preset: ThemePreset) {
        defaults.set(preset.rawValue, forKey: presetKey)
    }

    public func loadSurfaceFinish() -> SurfaceFinish {
        defaults.string(forKey: finishKey).flatMap(SurfaceFinish.init(rawValue:)) ?? .standard
    }

    public func saveSurfaceFinish(_ finish: SurfaceFinish) {
        defaults.set(finish.rawValue, forKey: finishKey)
    }

    public func loadOverrides() -> ThemeOverrides? {
        guard let data = defaults.data(forKey: overridesKey) else { return nil }
        do {
            let payload = try JSONDecoder().decode(ThemeOverridesPayload.self, from: data)
            return try ThemeBackupCodec.overrides(from: payload)
        } catch {
            return nil
        }
    }

    public func saveOverrides(_ overrides: ThemeOverrides?) {
        guard let overrides else {
            defaults.removeObject(forKey: overridesKey)
            return
        }
        do {
            let payload = try ThemeBackupCodec.payload(from: overrides)
            if let payload {
                let data = try JSONEncoder().encode(payload)
                defaults.set(data, forKey: overridesKey)
            } else {
                defaults.removeObject(forKey: overridesKey)
            }
        } catch {
            defaults.removeObject(forKey: overridesKey)
        }
    }

    public func loadActiveCustomID() -> UUID? {
        defaults.string(forKey: customsKey + ".selected").flatMap(UUID.init(uuidString:))
    }

    public func saveActiveCustomID(_ id: UUID?) {
        defaults.set(id?.uuidString, forKey: customsKey + ".selected")
    }

    public func loadCustomThemes() -> [CustomTheme] {
        guard let data = defaults.data(forKey: customsKey) else { return [] }
        do {
            let payloads = try JSONDecoder().decode([CustomThemePayload].self, from: data)
            return try payloads.map { try ThemeBackupCodec.customTheme(from: $0) }
        } catch {
            return []
        }
    }

    public func saveCustomThemes(_ customs: [CustomTheme]) {
        do {
            let payloads = try customs.map { try ThemeBackupCodec.payload(from: $0) }
            let data = try JSONEncoder().encode(payloads)
            defaults.set(data, forKey: customsKey)
        } catch {
            defaults.removeObject(forKey: customsKey)
        }
    }
}
