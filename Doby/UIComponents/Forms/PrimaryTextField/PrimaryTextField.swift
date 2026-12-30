import SwiftUI

struct PrimaryTextField<Content: View>: View {
    @Environment(\.dsPalette) private var palette

    private let title: String
    private let leadingIcon: String?
    private let isFocused: Bool
    private let isValid: Bool
    private let showsError: Bool
    private let errorText: String?
    private let content: Content

    init(
        title: String,
        leadingIcon: String? = nil,
        isFocused: Bool = false,
        isValid: Bool = true,
        showsError: Bool = false,
        errorText: String? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.leadingIcon = leadingIcon
        self.isFocused = isFocused
        self.isValid = isValid
        self.showsError = showsError
        self.errorText = errorText
        self.content = content()
    }

    private var hasError: Bool {
        showsError && !isValid
    }

    private var borderColor: Color {
        if hasError {
            return DSColors.danger
        }
        if isFocused {
            return palette.border
        }
        return DSColors.borderHairline
    }

    var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.xs) {
            Text(title)
                .dsTextStyle(.footnote, color: DSColors.textSecondary)

            HStack(spacing: DSSpacing.sm) {
                if let leadingIcon, !leadingIcon.isEmpty {
                    Image(systemName: leadingIcon)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(hasError ? DSColors.danger : DSColors.textMuted)
                        .frame(width: 20, alignment: .center)
                }

                content
                    .dsTextStyle(.body, color: DSColors.textPrimary)
            }
            .padding(.horizontal, DSSpacing.md)
            .frame(minHeight: DSSpacing.inputHeight)
            .background(
                RoundedRectangle.ds(DSRadius.md)
                    .fill(DSColors.bgSurface)
            )
            .overlay(
                RoundedRectangle.ds(DSRadius.md)
                    .stroke(borderColor, lineWidth: isFocused || hasError ? 1.5 : 1)
            )

            if let errorText, hasError {
                Text(errorText)
                    .dsTextStyle(.caption1, color: DSColors.danger)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    VStack(spacing: DSSpacing.md) {
        PrimaryTextField(title: "Почта", leadingIcon: "envelope") {
            TextField("name@example.com", text: .constant(""))
        }
        PrimaryTextField(title: "Имя питомца", isFocused: true) {
            TextField("Бобик", text: .constant("Бобик"))
        }
        PrimaryTextField(
            title: "Пароль",
            isValid: false,
            showsError: true,
            errorText: "Минимум 8 символов"
        ) {
            SecureField("Пароль", text: .constant("123"))
        }
    }
    .padding()
    .dsCanvasBackground()
    .PreviewAppEnvironment()
}
