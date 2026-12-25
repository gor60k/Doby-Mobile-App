import SwiftUI

struct SettingsAppearensScreen: View {
    @Environment(ThemeService.self) private var themeService
    @Environment(PrimaryColorService.self) private var primaryColorService
    
    let themeOptions: [AppTheme] = [.system, .dark, .light]
    let primaryOptions: [AppPrimaryColor] = [.yellow, .blue, .green]

    private var themeBinding: Binding<AppTheme> {
        Binding(
            get: { themeService.theme },
            set: { themeService.theme = $0 }
        )
    }

    private var primaryColorBinding: Binding<AppPrimaryColor> {
        Binding(
            get: { primaryColorService.primaryColor },
            set: { primaryColorService.setPrimaryColor($0) }
        )
    }
    
    var body: some View {
        Form {
            Section(header: Text("Тема")) {
                Picker("Выберите", selection: themeBinding) {
                    ForEach(themeOptions, id: \.self) { option in
                        Text(option.rawValue)
                            .tag(option)
                    }
                }
                
                Picker("Акцентный цвет", selection: primaryColorBinding) {
                    ForEach(primaryOptions, id: \.self) { option in
                        Text(option.rawValue)
                            .tag(option)
                    }
                }
                
                RoundedRectangle(cornerRadius: 12)
                    .fill(primaryColorService.primaryColor.color)
                    .frame(maxWidth: .infinity)
                    .frame(height: 40)
            }
        }
        .navigationTitle("Внешний вид")
        .navigationBarTitleDisplayMode(.inline)
    }
}
