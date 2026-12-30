import SwiftUI

struct AuthEmailFieldView: View {
    let title: String
    let isValid: Bool
    let showsError: Bool
    let errorText: String
    @Binding var email: String

    @FocusState private var isFocused: Bool

    var body: some View {
        PrimaryTextField(
            title: title,
            leadingIcon: "envelope",
            isFocused: isFocused,
            isValid: isValid,
            showsError: showsError,
            errorText: errorText.isEmpty ? nil : errorText
        ) {
            TextField("Email", text: $email)
                .focused($isFocused)
                .keyboardType(.emailAddress)
                .textContentType(.emailAddress)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
        }
    }
}
