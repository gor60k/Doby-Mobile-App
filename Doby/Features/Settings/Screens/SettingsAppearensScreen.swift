import SwiftUI

struct SettingsAppearensScreen: View {
    @Environment(ThemeService.self) private var themeService
    @Environment(PrimaryColorService.self) private var primaryColorService
    @Environment(\.dsPalette) private var palette

    private let themeOptions: [AppTheme] = [.system, .light, .dark]
    private let primaryOptions: [AppPrimaryColor] = [.yellow, .blue, .green]

    private var themeBinding: Binding<AppTheme> {
        Binding(
            get: { themeService.theme },
            set: { themeService.theme = $0 }
        )
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DSSpacing.lg) {
                // MARK: - Тема оформления (Светлая / Тёмная / Системная)
                VStack(alignment: .leading, spacing: DSSpacing.sm) {
                    DSSectionHeader(title: "Тема оформления", icon: "circle.lefthalf.filled")

                    DSSegmentedControl(
                        selection: themeBinding,
                        options: themeOptions,
                        title: { $0.displayTitle }
                    )
                }

                // MARK: - 3 палитры дизайн-системы
                VStack(alignment: .leading, spacing: DSSpacing.sm) {
                    DSSectionHeader(title: "Акцентная палитра", icon: "paintpalette")

                    DSInsetGroupedCard {
                        ForEach(Array(primaryOptions.enumerated()), id: \.element) { index, option in
                            presetRow(for: option)

                            if index < primaryOptions.count - 1 {
                                DSListDivider(insetLeading: 72)
                            }
                        }
                    }
                }

                // MARK: - Живой предпросмотр
                VStack(alignment: .leading, spacing: DSSpacing.sm) {
                    DSSectionHeader(title: "Предпросмотр", icon: "eye")

                    VStack(alignment: .leading, spacing: DSSpacing.sm) {
                        HStack(spacing: DSSpacing.xs) {
                            DSStatTile(label: "Вес", value: "12 кг")
                            DSStatTile(label: "Рост", value: "38 см")
                            DSStatTile(label: "Возраст", value: "2 года")
                        }

                        HStack(spacing: DSSpacing.xs) {
                            DSBehaviorChip(title: "Дружелюбный")
                            DSBehaviorChip(title: "Проверен", icon: "checkmark.seal.fill", style: .verified)
                        }

                        PrimaryButton(
                            title: "Основная кнопка",
                            action: {},
                            size: .medium
                        )
                        .allowsHitTesting(false)
                    }
                    .padding(DSSpacing.md)
                    .dsCardSurface(radius: DSRadius.lg, hasShadow: true)
                }
            }
            .padding(.horizontal, DSSpacing.screenHorizontal)
            .padding(.vertical, DSSpacing.md)
        }
        .dsCanvasBackground()
        .navigationTitle("Оформление")
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private func presetRow(for option: AppPrimaryColor) -> some View {
        let optionPalette = option.palette
        let isSelected = primaryColorService.primaryColor == option

        Button {
            withAnimation(DSMotion.fast) {
                primaryColorService.setPrimaryColor(option)
            }
        } label: {
            HStack(spacing: DSSpacing.sm) {
                // Мини-свотч из 3 ключевых цветов палитры (44×40 на сетке 4 pt)
                HStack(spacing: DSSpacing.xxs) {
                    RoundedRectangle.ds(DSRadius.xxs)
                        .fill(optionPalette.primary)
                        .frame(width: 20, height: 32)

                    VStack(spacing: DSSpacing.xxs) {
                        RoundedRectangle.ds(DSRadius.xxs)
                            .fill(optionPalette.soft)
                            .frame(width: 12, height: 14)

                        RoundedRectangle.ds(DSRadius.xxs)
                            .fill(optionPalette.ink)
                            .frame(width: 12, height: 14)
                    }
                }
                .padding(DSSpacing.xxs)
                .background(
                    RoundedRectangle.ds(DSRadius.xs)
                        .fill(DSColors.bgGrouped)
                )

                VStack(alignment: .leading, spacing: 2) {
                    Text(option.displayTitle)
                        .dsTextStyle(.headline, color: DSColors.textPrimary)

                    Text(option.presetTitle)
                        .dsTextStyle(.caption1, color: DSColors.textSecondary)
                }

                Spacer(minLength: DSSpacing.xs)

                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(isSelected ? palette.ink : DSColors.indicatorInactive)
            }
            .padding(.horizontal, DSSpacing.md)
            .padding(.vertical, DSSpacing.sm)
            .frame(minHeight: DSSpacing.insetRowHeight)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    NavigationStack {
        SettingsAppearensScreen()
    }
    .PreviewAppEnvironment()
}
