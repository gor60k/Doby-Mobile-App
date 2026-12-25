import SwiftUI

struct SettingsBIOView: View {
    @Binding var bio: String
    
    var body: some View {
        Section("О себе") {
            TextField(
                "Расскажите о себе",
                text: $bio,
                axis: .vertical
            )
            .lineLimit(4...8)
        }
    }
}
