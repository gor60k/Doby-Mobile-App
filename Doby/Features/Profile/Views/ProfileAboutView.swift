import SwiftUI

struct ProfileAboutView: View {
    @Environment(\.userTarget) private var target

    let bio: String
    let action: () -> Void

    private var emptyViewTitle: String {
        if target.isCurrentUser {
            return "Расскажите о себе"
        } else {
            return "Пользователь не заполнил описание"
        }
    }

    var body: some View {
        Group {
            if bio.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                PrimaryEmptyView(
                    icon: "person.text.rectangle",
                    title: emptyViewTitle,
                    description: "Добавьте пару слов о себе, интересах или опыте — это поможет другим узнать вас лучше",
                    buttonTitle: "Заполнить профиль",
                    buttonIcon: "pencil",
                    action: action
                )
            } else {
                Text(bio)
                    .dsTextStyle(.body, color: DSColors.textPrimary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(DSSpacing.md)
                    .dsCardSurface(radius: DSRadius.lg, hasShadow: false)
            }
        }
    }
}
