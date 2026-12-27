import SwiftUI

struct PetToolbarModifier: ViewModifier {
    @Environment(\.dsPalette) private var palette

    @Binding var isEditing: Bool
    let onAddTap: () -> Void

    func body(content: Content) -> some View {
        content
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(isEditing ? "Готово" : "Править") {
                        withAnimation(DSMotion.standard) {
                            isEditing.toggle()
                        }
                    }
                    .tint(palette.ink)
                }

                ToolbarItem(placement: .topBarLeading) {
                    if !isEditing {
                        Button("Добавить", systemImage: "plus", action: onAddTap)
                            .tint(palette.ink)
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
