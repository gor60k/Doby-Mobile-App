import SwiftUI

struct PetProfileToolbarModifier: ViewModifier {
    @Environment(\.dsPalette) private var palette

    let onEdit: () -> Void

    func body(content: Content) -> some View {
        content
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Править", systemImage: "pencil", action: onEdit)
                        .tint(palette.ink)
                }
            }
    }
}

extension View {
    func petProfileToolbar(onEdit: @escaping () -> Void) -> some View {
        modifier(PetProfileToolbarModifier(onEdit: onEdit))
    }
}
