import SwiftUI

struct AuthBottomBarView: View {
    @Environment(PrimaryColorService.self) var primaryColorService
    
    let openSignUp: () -> Void
    
    var body: some View {
        HStack {
            Text("Нет аккаунта?")
                .font(.system(.caption, design: .rounded))
                .foregroundStyle(.secondary)
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    openSignUp()
                }
            } label: {
                Text("Зарегистрироваться")
                    .font(.system(.caption, design: .rounded))
                    .foregroundStyle(primaryColorService.primaryColor.color)
                    .underline()
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
            }
        }
    }
}
