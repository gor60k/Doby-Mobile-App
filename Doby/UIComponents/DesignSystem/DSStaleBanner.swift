import SwiftUI

/// Компактный баннер устаревших данных (cache-first fallback при сетевой ошибке) с кнопкой повтора.
struct DSStaleBanner: View {
    @Environment(\.dsPalette) private var palette
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let message: String
    let isRefreshing: Bool
    let onRetry: (() -> Void)?

    init(
        error: Error? = nil,
        isRefreshing: Bool = false,
        onRetry: (() -> Void)? = nil
    ) {
        let description = error?.localizedDescription.trimmingCharacters(in: .whitespacesAndNewlines)
        if let description, !description.isEmpty {
            self.message = description
        } else {
            self.message = "Не удалось обновить данные"
        }
        self.isRefreshing = isRefreshing
        self.onRetry = onRetry
    }

    var body: some View {
        HStack(spacing: DSSpacing.xs) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(DSColors.textSecondary)
                .accessibilityHidden(true)

            Text(message)
                .dsTextStyle(.caption1, color: DSColors.textSecondary)
                .lineLimit(2)
                .frame(maxWidth: .infinity, alignment: .leading)

            if isRefreshing {
                ProgressView()
                    .controlSize(.small)
                    .tint(palette.ink)
                    .accessibilityLabel("Обновление данных")
            } else if let onRetry {
                Button(action: onRetry) {
                    Text("Повторить")
                        .dsTextStyle(.caption1, color: palette.ink, weight: .semibold)
                        .padding(.horizontal, DSSpacing.xs)
                        .frame(minHeight: 32)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.dsPressScale)
            }
        }
        .padding(.horizontal, DSSpacing.sm)
        .padding(.vertical, DSSpacing.xs)
        .background(
            RoundedRectangle.ds(DSRadius.sm)
                .fill(DSColors.bgGrouped)
        )
        .overlay(
            RoundedRectangle.ds(DSRadius.sm)
                .stroke(DSColors.borderHairline, lineWidth: 1)
        )
        .transition(reduceMotion ? .opacity : .move(edge: .top).combined(with: .opacity))
    }
}

#Preview {
    VStack(spacing: DSSpacing.sm) {
        DSStaleBanner(error: AppError.noInternet, onRetry: {})
        DSStaleBanner(error: AppError.timeout, isRefreshing: true, onRetry: {})
    }
    .padding()
    .dsCanvasBackground()
    .PreviewAppEnvironment()
}
