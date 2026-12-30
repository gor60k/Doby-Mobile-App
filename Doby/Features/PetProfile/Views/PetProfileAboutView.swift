import SwiftUI

struct PetProfileAboutView: View {
    let description: String
    let action: () -> Void

    var body: some View {
        Group {
            if description.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                PrimaryEmptyView(
                    title: "Расскажите о своём питомце",
                    description: "Добавьте пару слов о характере и привычках, чтобы ситтер знал, чего ожидать",
                    buttonTitle: "Заполнить профиль",
                    action: action
                )
            } else {
                Text(description)
                    .dsTextStyle(.body, color: DSColors.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
}
