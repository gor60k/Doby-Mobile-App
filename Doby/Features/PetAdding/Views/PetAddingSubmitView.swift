import SwiftUI

struct PetAddingSubmitView: View {
    let addPet: () -> Void
    let isLoading: Bool

    var body: some View {
        Section {
            PrimaryButton(
                title: isLoading ? "Добавляем…" : "Добавить питомца",
                isEnabled: !isLoading,
                action: addPet
            )
            .listRowInsets(EdgeInsets())
            .listRowBackground(Color.clear)
        }
    }
}
