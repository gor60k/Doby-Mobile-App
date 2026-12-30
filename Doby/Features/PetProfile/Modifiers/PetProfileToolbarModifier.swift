import SwiftUI

struct PetProfileToolbarModifier: ViewModifier {
    let onEdit: () -> Void

    func body(content: Content) -> some View {
        content
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: onEdit) {
                        DSIconView(.actionEdit, size: 24)
                    }
                    .foregroundStyle(DSColors.textPrimary)
                    .tint(DSColors.textPrimary)
                    .accessibilityLabel("Править")
                }
            }
    }
}

extension View {
    func petProfileToolbar(onEdit: @escaping () -> Void) -> some View {
        modifier(PetProfileToolbarModifier(onEdit: onEdit))
    }
}
