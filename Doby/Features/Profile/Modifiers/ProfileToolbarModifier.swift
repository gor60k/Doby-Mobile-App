import SwiftUI

struct ProfileToolbarModifier: ViewModifier {
    @Environment(\.dsPalette) private var palette

    let isCurrentUser: Bool
    let isQREnabled: Bool
    let onEditTap: () -> Void
    let onQRScanTap: () -> Void

    func body(content: Content) -> some View {
        content
            .toolbar {
                if isCurrentUser {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Настройки", systemImage: "gearshape", action: onEditTap)
                            .tint(palette.ink)
                    }

                    ToolbarItem(placement: .topBarLeading) {
                        Button("Поделиться", systemImage: "qrcode", action: onQRScanTap)
                            .tint(palette.ink)
                            .disabled(!isQREnabled)
                    }
                } else {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("Поделиться", systemImage: "qrcode", action: onQRScanTap)
                            .tint(palette.ink)
                            .disabled(!isQREnabled)
                    }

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
        isQREnabled: Bool = true,
        onEditTap: @escaping () -> Void,
        onQRScanTap: @escaping () -> Void
    ) -> some View {
        modifier(ProfileToolbarModifier(
            isCurrentUser: isCurrentUser,
            isQREnabled: isQREnabled,
            onEditTap: onEditTap,
            onQRScanTap: onQRScanTap
        ))
    }
}
