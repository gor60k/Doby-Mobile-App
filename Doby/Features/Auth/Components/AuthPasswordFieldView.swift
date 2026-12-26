import SwiftUI
import UIKit

struct AuthPasswordFieldView: View {
    private enum Field {
        case secure
        case plain
    }

    @Environment(PrimaryColorService.self) private var primaryColorService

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
            isValid: isValid,
            showsError: showsError,
            errorText: errorText
        ) {
            HStack(spacing: 8) {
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
                        .foregroundStyle(primaryColorService.primaryColor.color)
                        .frame(width: 32, height: 32)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel(isPasswordVisible ? "Скрыть пароль" : "Показать пароль")
            }
        }
    }
}
