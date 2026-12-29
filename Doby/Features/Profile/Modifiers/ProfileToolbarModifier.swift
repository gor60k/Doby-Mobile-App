import SwiftUI

struct ProfileToolbarModifier: ViewModifier {
    @Environment(\.dsPalette) private var palette

    let isCurrentUser: Bool
    let onEditTap: () -> Void

    func body(content: Content) -> some View {
        content
            .toolbar {
                if isCurrentUser {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Настройки", systemImage: "gearshape", action: onEditTap)
                            .tint(palette.ink)
                    }
                } else {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Написать", systemImage: "message", action: {})
                            .tint(palette.ink)
                    }

                    ToolbarItem(placement: .topBarTrailing) {
                        Menu {
                            Button("Пожаловаться", systemImage: "flag") {
                                // report
                            }

                            Button("Скрыть пользователя", systemImage: "eye.slash") {
                                // hide
                            }

                            Button("Заблокировать", systemImage: "hand.raised") {
                                // block
                            }

                            Divider()

                            Button("Поделиться профилем", systemImage: "square.and.arrow.up") {
                                // share
                            }
                        } label: {
                            Image(systemName: "ellipsis")
                                .foregroundStyle(palette.ink)
                        }
                    }
                }
            }
    }
}

extension View {
    func profileToolbar(
        isCurrentUser: Bool,
        onEditTap: @escaping () -> Void
    ) -> some View {
        modifier(ProfileToolbarModifier(
            isCurrentUser: isCurrentUser,
            onEditTap: onEditTap
        ))
    }
}
