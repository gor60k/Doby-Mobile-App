import SwiftUI

struct SettingsToolbarModifier: ViewModifier {
    @Environment(\.dsPalette) private var palette

    let isSaveDisabled: Bool
    let onSave: () -> Void

    func body(content: Content) -> some View {
        content
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Готово", action: onSave)
                        .fontWeight(.semibold)
                        .tint(palette.ink)
                        .disabled(isSaveDisabled)
                }
            }
    }
}

extension View {
    func settingsToolbar(
        isSaveDisabled: Bool = false,
        onSave: @escaping () -> Void
    ) -> some View {
        modifier(
            SettingsToolbarModifier(
                isSaveDisabled: isSaveDisabled,
                onSave: onSave
            )
        )
    }
}
