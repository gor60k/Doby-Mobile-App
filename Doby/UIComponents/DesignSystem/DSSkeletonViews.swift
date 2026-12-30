import SwiftUI

/// Скелетон-заглушка для экранов профиля (`ProfileScreen`, `PetProfileScreen`).
struct DSProfileSkeletonView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: DSSpacing.lg) {
                ZStack(alignment: .bottom) {
                    Rectangle()
                        .fill(DSColors.bgGrouped)
                        .frame(height: 360)
                        .loadingPlaceholder(isLoading: true, cornerRadius: 0)

                    RoundedRectangle.ds(DSRadius.xl)
                        .fill(DSColors.bgSurface)
                        .frame(height: 84)
                        .loadingPlaceholder(isLoading: true, cornerRadius: DSRadius.xl)
                        .padding(.horizontal, DSSpacing.screenHorizontal)
                        .offset(y: 42)
                }
                .padding(.bottom, 42)

                HStack(spacing: DSSpacing.xs) {
                    ForEach(0..<3, id: \.self) { _ in
                        RoundedRectangle.ds(DSRadius.md)
                            .fill(DSColors.bgGrouped)
                            .frame(height: 68)
                            .loadingPlaceholder(isLoading: true, cornerRadius: DSRadius.md)
                    }
                }
                .padding(.horizontal, DSSpacing.screenHorizontal)

                VStack(alignment: .leading, spacing: DSSpacing.sm) {
                    RoundedRectangle.ds(DSRadius.xs)
                        .fill(DSColors.bgGrouped)
                        .frame(width: 140, height: 22)
                        .loadingPlaceholder(isLoading: true, cornerRadius: DSRadius.xs)

                    RoundedRectangle.ds(DSRadius.xl)
                        .fill(DSColors.bgGrouped)
                        .frame(height: 156)
                        .loadingPlaceholder(isLoading: true, cornerRadius: DSRadius.xl)
                }
                .padding(.horizontal, DSSpacing.screenHorizontal)

                VStack(alignment: .leading, spacing: DSSpacing.sm) {
                    RoundedRectangle.ds(DSRadius.xs)
                        .fill(DSColors.bgGrouped)
                        .frame(width: 120, height: 22)
                        .loadingPlaceholder(isLoading: true, cornerRadius: DSRadius.xs)

                    RoundedRectangle.ds(DSRadius.md)
                        .fill(DSColors.bgGrouped)
                        .frame(height: 92)
                        .loadingPlaceholder(isLoading: true, cornerRadius: DSRadius.md)
                }
                .padding(.horizontal, DSSpacing.screenHorizontal)
            }
            .padding(.bottom, DSSpacing.xxl)
        }
        .scrollDisabled(true)
        .ignoresSafeArea(edges: .top)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Загрузка профиля")
    }
}

/// Скелетон-заглушка для списка питомцев (`PetScreen`).
struct DSPetListSkeletonView: View {
    var body: some View {
        VStack(spacing: DSSpacing.sm) {
            ForEach(0..<3, id: \.self) { _ in
                HStack(spacing: DSSpacing.sm) {
                    Circle()
                        .fill(DSColors.bgGrouped)
                        .frame(width: 68, height: 68)
                        .loadingPlaceholder(isLoading: true, cornerRadius: 34)

                    VStack(alignment: .leading, spacing: DSSpacing.xs) {
                        RoundedRectangle.ds(DSRadius.xs)
                            .fill(DSColors.bgGrouped)
                            .frame(width: 140, height: 18)
                            .loadingPlaceholder(isLoading: true, cornerRadius: DSRadius.xs)

                        RoundedRectangle.ds(DSRadius.xs)
                            .fill(DSColors.bgGrouped)
                            .frame(width: 190, height: 14)
                            .loadingPlaceholder(isLoading: true, cornerRadius: DSRadius.xs)
                    }

                    Spacer()
                }
                .padding(DSSpacing.md)
                .dsCardSurface(radius: DSRadius.lg, hasShadow: true)
            }
        }
        .padding(.horizontal, DSSpacing.screenHorizontal)
        .padding(.vertical, DSSpacing.md)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Загрузка списка питомцев")
    }
}

/// Скелетон-заглушка для экрана настроек (`SettingsScreen`).
struct DSSettingsSkeletonView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: DSSpacing.lg) {
                VStack(spacing: DSSpacing.sm) {
                    Circle()
                        .fill(DSColors.bgGrouped)
                        .frame(width: 100, height: 100)
                        .loadingPlaceholder(isLoading: true, cornerRadius: 50)

                    RoundedRectangle.ds(DSRadius.xs)
                        .fill(DSColors.bgGrouped)
                        .frame(width: 130, height: 16)
                        .loadingPlaceholder(isLoading: true, cornerRadius: DSRadius.xs)
                }
                .padding(.top, DSSpacing.md)

                ForEach(0..<2, id: \.self) { _ in
                    VStack(spacing: DSSpacing.xs) {
                        ForEach(0..<3, id: \.self) { _ in
                            RoundedRectangle.ds(DSRadius.sm)
                                .fill(DSColors.bgGrouped)
                                .frame(height: 44)
                                .loadingPlaceholder(isLoading: true, cornerRadius: DSRadius.sm)
                        }
                    }
                    .padding(DSSpacing.md)
                    .dsCardSurface(radius: DSRadius.lg, hasShadow: true)
                }
            }
            .padding(.horizontal, DSSpacing.screenHorizontal)
            .padding(.bottom, DSSpacing.xl)
        }
        .scrollDisabled(true)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Загрузка настроек")
    }
}

#Preview("Профиль") {
    DSProfileSkeletonView()
        .dsSurfaceBackground()
        .PreviewAppEnvironment()
}

#Preview("Питомцы") {
    DSPetListSkeletonView()
        .dsCanvasBackground()
        .PreviewAppEnvironment()
}

#Preview("Настройки") {
    DSSettingsSkeletonView()
        .dsCanvasBackground()
        .PreviewAppEnvironment()
}
