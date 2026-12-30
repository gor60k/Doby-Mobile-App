import SwiftUI

struct PetAddingInfoView: View {
    @Binding var petType: PetType
    @Binding var petGender: PetGender
    @Binding var name: String
    @Binding var breedName: String
    @Binding var age: Int
    
    var body: some View {
        Section(
            header: PrimaryFormSectionHeader(title: "Основная информация", isRequired: true)
        ) {
            Picker("Тип питомца", selection: $petType) {
                Text("Собака").tag(PetType.dog)
                Text("Кошка").tag(PetType.cat)
            }
            .pickerStyle(.segmented)
            
            Picker("Пол питомца", selection: $petGender) {
                Text("Мальчик").tag(PetGender.male)
                Text("Девочка").tag(PetGender.female)
            }
            .pickerStyle(.segmented)

            TextField("Имя питомца", text: $name)
                .textInputAutocapitalization(.words)

            TextField("Порода", text: $breedName)
                .textInputAutocapitalization(.words)

            Stepper("Возраст: \(age.yearsString)", value: $age, in: 0...30)
                .monospacedDigit()
        }
    }
}

#Preview {
    Form {
        PetAddingInfoView(
            petType: .constant(.dog),
            petGender: .constant(PetGender.male),
            name: .constant(""),
            breedName: .constant(""),
            age: .constant(10)
        )
        .PreviewAppEnvironment()
    }
}
