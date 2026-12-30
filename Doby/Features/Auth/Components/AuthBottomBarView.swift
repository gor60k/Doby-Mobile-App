import SwiftUI

struct AuthBottomBarView: View {
    @Environment(\.dsPalette) private var palette

    let openSignUp: () -> Void

    var body: some View {
        HStack(spacing: DSSpacing.xxs) {
            Text("Нет аккаунта?")
                .dsTextStyle(.footnote, color: DSColors.textSecondary)

            Button {
                openSignUp()
            } label: {
                Text("Зарегистрироваться")
                    .dsTextStyle(.footnote, color: palette.ink)
//                    .frame(minHeight: DSSpacing.minTouchTarget)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }
}

#Preview {
    AuthBottomBarView(openSignUp: {})
}
