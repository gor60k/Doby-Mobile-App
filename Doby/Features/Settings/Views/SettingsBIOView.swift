import SwiftUI

struct SettingsBIOView: View {
    @Binding var bio: String
    
    var body: some View {
        Section(
            header: PrimaryFormSectionHeader(title: "О себе")
        ) {
            TextField(
                "Расскажите о себе",
                text: $bio,
                axis: .vertical
            )
            .lineLimit(4...8)
        }
    }
}
