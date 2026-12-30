import SwiftUI

struct SettingsToolbarModifier: ViewModifier {
    let isSaveDisabled: Bool
    let onSave: () -> Void

    func body(content: Content) -> some View {
        content
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Готово", systemImage: "checkmark", action: onSave)
                        .foregroundStyle(isSaveDisabled ? DSColors.textMuted : DSColors.textPrimary)
                        .tint(DSColors.textPrimary)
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
