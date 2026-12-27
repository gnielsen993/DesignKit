import SwiftUI
import DesignKit

struct CustomEditor<Sample: View>: View {
    let source: LabChoice
    let mode: ColorScheme
    let finish: SurfaceFinish
    let save: (LabChoice) -> Void
    @ViewBuilder let preview: (Theme) -> Sample
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var changes = ThemeColorOverrides()
    @State private var pattern: LabChoice.Pattern?

    private var original: Theme { source.resolve(mode, finish) }
    private var draft: LabChoice {
        var choice = source
        var colors = mode == .dark ? source.dark : source.light
        if let value = changes.accentPrimary { colors.accentPrimary = value }
        if let value = changes.background { colors.background = value }
        if let value = changes.surface { colors.surface = value }
        if let value = changes.textPrimary { colors.textPrimary = value }
        if mode == .dark { choice.dark = colors } else { choice.light = colors }
        choice.pattern = pattern ?? source.pattern
        return choice
    }

    var body: some View {
        let theme = draft.resolve(mode, finish)
        let c = original.colors
        let s = original.spacing
        NavigationStack {
            ScrollView {
                VStack(spacing: s.m) {
                    preview(theme)
                        .dynamicTypeSize(.large)
                        .frame(width: 360, height: 480)
                        .foregroundStyle(theme.colors.textPrimary)
                        .background { LabGround(theme: theme, pattern: draft.pattern) }
                        .environment(\.colorScheme, mode)
                        .clipShape(RoundedRectangle(cornerRadius: theme.radii.sheet))
                        .scaleEffect(0.52).frame(width: 188, height: 250)
                        .allowsHitTesting(false).accessibilityHidden(true)
                    TextField("Theme name", text: $name).textFieldStyle(.roundedBorder)
                    Picker("Pattern", selection: Binding(get: { draft.pattern }, set: { pattern = $0 })) {
                        ForEach(LabChoice.Pattern.allCases, id: \.self) { style in
                            Text(style.rawValue).tag(style)
                        }
                    }.pickerStyle(.menu).frame(minHeight: 44)
                    .accessibilityLabel("Pattern")
                    VStack(alignment: .leading, spacing: 0) {
                        Text(mode == .dark ? "Dark colors" : "Light colors").font(.headline)
                        row("Accent", $changes.accentPrimary, c.accentPrimary)
                        DKRule(theme: original)
                        row("Background", $changes.background, c.background)
                        DKRule(theme: original)
                        row("Card", $changes.surface, c.surfaceFocus)
                        DKRule(theme: original)
                        row("Text", $changes.textPrimary, c.textPrimary)
                    }
                    Button("Reset to " + source.displayName) {
                        changes = ThemeColorOverrides()
                        pattern = nil
                    }.frame(minHeight: 44)
                }.padding(s.l)
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("Custom").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save and apply") {
                        var choice = draft
                        let title = name.trimmingCharacters(in: .whitespacesAndNewlines)
                        choice.name = String((title.isEmpty ? "My " + source.displayName : title).prefix(32))
                        choice.customID = UUID()
                        save(choice)
                    }
                }
            }
        }
        .tint(Theme.resolve(preset: .forest, scheme: mode).colors.textPrimary)
        .preferredColorScheme(mode)
    }

    private func row(_ title: String, _ value: Binding<Color?>, _ fallback: Color) -> some View {
        HStack {
            ColorPicker(title, selection: Binding(get: { value.wrappedValue ?? fallback },
                                                  set: { value.wrappedValue = $0 }), supportsOpacity: false)
            if value.wrappedValue != nil {
                Button { value.wrappedValue = nil } label: {
                    Image(systemName: "arrow.uturn.backward").frame(width: 44, height: 44)
                }.accessibilityLabel("Reset " + title)
            }
        }.frame(minHeight: 48)
    }
}
