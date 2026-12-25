import SwiftUI

struct PetSettingsDetailsView: View {
    @Binding var height: Int
    @Binding var weight: Int
    @Binding var description: String

    private var heightString: Binding<String> {
        Binding<String>(
            get: { self.height > 0 ? String(self.height) : "" },
            set: { newValue in
                let digits = newValue.filter(\.isNumber)
                self.height = Int(digits) ?? 0
            }
        )
    }

    private var weightString: Binding<String> {
        Binding<String>(
            get: { self.weight > 0 ? String(self.weight) : "" },
            set: { newValue in
                let digits = newValue.filter(\.isNumber)
                self.weight = Int(digits) ?? 0
            }
        )
    }
    
    var body: some View {
        Section("Параметры и описание") {
            HStack {
                Text("Рост")
                Spacer()
                TextField("см", text: heightString)
                    .multilineTextAlignment(.trailing)
                    .keyboardType(.numberPad)
            }
            HStack {
                Text("Вес")
                Spacer()
                TextField("кг", text: weightString)
                    .multilineTextAlignment(.trailing)
                    .keyboardType(.numberPad)
            }
            VStack(alignment: .leading, spacing: 8) {
                Text("Описание")
                TextField(
                    "Опишите своего питомца, например: характер, любимые и нелюбимые люди, и т.д.",
                    text: $description,
                    axis: .vertical
                )
                .lineLimit(4...8)
            }
        }
    }
}

#Preview {
    Form {
        PetSettingsDetailsView(
            height: .constant(45),
            weight: .constant(12),
            description: .constant("Дружелюбный и активный питомец")
        )
    }
}
