import SwiftUI

struct PetToolbarModifier: ViewModifier {
    @Binding var isEditing: Bool
    let onAddTap: () -> Void

    func body(content: Content) -> some View {
        content
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        withAnimation(DSMotion.standard) {
                            isEditing.toggle()
                        }
                    } label: {
                        if isEditing {
                            Image(systemName: "checkmark")
                        } else {
                            DSIconView(.actionEdit, size: 24)
                        }
                    }
                    .foregroundStyle(DSColors.textPrimary)
                    .tint(DSColors.textPrimary)
                    .accessibilityLabel(isEditing ? "Готово" : "Править")
                }

                ToolbarItem(placement: .topBarLeading) {
                    if !isEditing {
                        Button("Добавить", systemImage: "plus", action: onAddTap)
                            .foregroundStyle(DSColors.textPrimary)
                            .tint(DSColors.textPrimary)
                    }
                }
            }
    }
}

extension View {
    func petToolbar(
        isEditing: Binding<Bool>,
        onAddTap: @escaping () -> Void
    ) -> some View {
        modifier(
            PetToolbarModifier(
                isEditing: isEditing,
                onAddTap: onAddTap
            )
        )
    }
}
