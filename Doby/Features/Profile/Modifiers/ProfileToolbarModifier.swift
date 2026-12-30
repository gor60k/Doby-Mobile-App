import SwiftUI

struct ProfileToolbarModifier: ViewModifier {
    let isCurrentUser: Bool
    let onEditTap: () -> Void

    func body(content: Content) -> some View {
        content
            .toolbar {
                if isCurrentUser {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button(action: onEditTap) {
                            DSIconView(.settingsGear, size: 24)
                        }
                        .foregroundStyle(DSColors.textPrimary)
                        .tint(DSColors.textPrimary)
                        .accessibilityLabel("Настройки")
                    }
                } else {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button(action: {}) {
                            DSIconView(.tabChat, size: 24)
                        }
                        .foregroundStyle(DSColors.textPrimary)
                        .tint(DSColors.textPrimary)
                        .accessibilityLabel("Написать")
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
                                .foregroundStyle(DSColors.textPrimary)
                        }
                        .tint(DSColors.textPrimary)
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
