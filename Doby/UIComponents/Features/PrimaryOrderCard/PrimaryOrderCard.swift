import SwiftUI

struct PrimaryOrderCard: View {
    @Environment(\.dsPalette) private var palette

    let order: Order

    private var statusForeground: Color {
        switch order.status {
        case .scheduled:
            return DSColors.textSecondary
        case .inProgress:
            return palette.ink
        case .completed:
            return DSColors.verified
        case .canceled:
            return DSColors.danger
        }
    }

    private var statusBackground: Color {
        switch order.status {
        case .scheduled:
            return DSColors.bgGrouped
        case .inProgress:
            return palette.soft
        case .completed:
            return DSColors.verifiedSoft
        case .canceled:
            return DSColors.dangerSoft
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.sm) {
            HStack(alignment: .top, spacing: DSSpacing.sm) {
                VStack(alignment: .leading, spacing: DSSpacing.xxs) {
                    Text(order.serviceText)
                        .dsTextStyle(.headline, color: DSColors.textPrimary)

                    Text("Питомец: \(order.petName)")
                        .dsTextStyle(.footnote, color: DSColors.textSecondary)
                }

                Spacer(minLength: DSSpacing.xs)

                Text(order.status.rawValue)
                    .dsTextStyle(.caption1, color: statusForeground)
                    .padding(.horizontal, DSSpacing.sm)
                    .padding(.vertical, DSSpacing.xxs)
                    .background(
                        RoundedRectangle.ds(DSRadius.xs)
                            .fill(statusBackground)
                    )
            }

            Rectangle()
                .fill(DSColors.borderHairline)
                .frame(height: 1)

            VStack(alignment: .leading, spacing: DSSpacing.xs) {
                OrderHistoryInfoRow(
                    icon: "person",
                    title: "Исполнитель",
                    value: order.executorName
                )

                OrderHistoryInfoRow(
                    icon: "calendar",
                    title: "Дата",
                    value: order.dateText
                )

                OrderHistoryInfoRow(
                    icon: "clock",
                    title: "Время",
                    value: order.timeText
                )
            }
        }
        .padding(DSSpacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .dsCardSurface(radius: DSRadius.lg, hasShadow: true)
    }
}

struct OrderHistoryInfoRow: View {
    let icon: String
    let title: String
    let value: String

    var body: some View {
        HStack(spacing: DSSpacing.xs) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .medium))
                .frame(width: 20)
                .foregroundStyle(DSColors.textSecondary)

            Text(title)
                .dsTextStyle(.footnote, color: DSColors.textMuted)

            Spacer(minLength: DSSpacing.xs)

            Text(value)
                .dsTextStyle(.subheadline, color: DSColors.textPrimary)
                .monospacedDigit()
                .multilineTextAlignment(.trailing)
        }
    }
}
