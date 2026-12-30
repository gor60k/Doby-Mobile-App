import SwiftUI

struct PetSettingsTagsView: View {
    @Binding var viewModel: PrimaryTagsViewModel
    
    let title: String
    
    var body: some View {
        Section(
            header: PrimaryFormSectionHeader(title: title)
        ) {
            PrimaryTagsView(viewModel: viewModel)
        }
    }
}
