import SwiftUI
import UIKit

struct AuthPasswordFieldView: View {
    private enum Field {
        case secure
        case plain
    }

    @Environment(\.dsPalette) private var palette

    let title: String
    let placeholder: String
    let isValid: Bool
    let showsError: Bool
    let errorText: String?
    var textContentType: UITextContentType = .password
    @Binding var password: String

    @State private var isPasswordVisible = false
    @FocusState private var focusedField: Field?

    var body: some View {
        PrimaryTextField(
            title: title,
            leadingIcon: "lock",
            isFocused: focusedField != nil,
            isValid: isValid,
            showsError: showsError,
            errorText: errorText
        ) {
            HStack(spacing: DSSpacing.xs) {
                Group {
                    if isPasswordVisible {
                        TextField(placeholder, text: $password)
                            .focused($focusedField, equals: .plain)
                    } else {
                        SecureField(placeholder, text: $password)
                            .focused($focusedField, equals: .secure)
                    }
                }
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .textContentType(textContentType)

                Button {
                    let wasFocused = focusedField != nil
                    isPasswordVisible.toggle()
                    if wasFocused {
                        focusedField = isPasswordVisible ? .plain : .secure
                    }
                } label: {
                    Image(systemName: isPasswordVisible ? "eye.slash" : "eye")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(palette.ink)
                        .frame(width: 36, height: 36)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(isPasswordVisible ? "Скрыть пароль" : "Показать пароль")
            }
        }
    }
}
