import SwiftUI

struct PetAddingDetailsView: View {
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
        Section(
            header: PrimaryFormSectionHeader(title: "Параметры и описание")
        ) {
            HStack {
                PrimaryFormSectionHeader(title: "Рост", isRequired: true)
                Spacer()
                TextField("см", text: heightString)
                    .multilineTextAlignment(.trailing)
                    .keyboardType(.numberPad)
            }

            HStack {
                PrimaryFormSectionHeader(title: "Вес", isRequired: true)
                Spacer()
                TextField("кг", text: weightString)
                    .multilineTextAlignment(.trailing)
                    .keyboardType(.numberPad)
            }

            VStack(alignment: .leading, spacing: DSSpacing.xs) {
                Text("Описание")
                TextField(
                    "Характер, привычки и любимые занятия",
                    text: $description,
                    axis: .vertical
                )
                .lineLimit(4...8)
            }
        }
    }
}
