import SwiftUI

struct UtilityButton: View {
    let action: () -> Void
    let title: String
    let icon: String
    let tint: Color?
    
    init(
        action: @escaping () -> Void,
        title: String = "",
        icon: String = "",
        tint: Color? = nil
    ) {
        self.action = action
        self.title = title
        self.icon = icon
        self.tint = tint
    }
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if !title.isEmpty {
                    Text(title)
                        .font(.system(.body, design: .rounded))
                        .foregroundStyle(.primary)
                }
                
                if !icon.isEmpty {
                    Image(systemName: icon)
                        .foregroundStyle(.primary)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .frame(minWidth: 44, minHeight: 44)
            .contentShape(Capsule())
        }
        .glassEffect(
            .regular
                .tint(tint ?? Color.clear)
                .interactive()
        )
    }
}

#Preview {
    UtilityButton(action: {}, icon: "plus")
}
