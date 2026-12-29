import SwiftUI

struct PetProfileGallaryView: View {
    @Binding var currentPage: Int
    let items: [Photo]
    let onOpenGallery: (Int) -> Void

    init(
        currentPage: Binding<Int>,
        items: [Photo],
        onOpenGallery: @escaping (Int) -> Void = { _ in }
    ) {
        _currentPage = currentPage
        self.items = items
        self.onOpenGallery = onOpenGallery
    }

    var body: some View {
        ProfileHeroGalleryView(
            currentPage: $currentPage,
            photos: items,
            height: 380,
            onOpenGallery: onOpenGallery
        ) {
            Image("PetAvatarPlaceholder")
                .resizable()
                .scaledToFill()
        }
    }
}

#Preview {
    PetProfileGallaryView(
        currentPage: .constant(0),
        items: []
    )
    .PreviewAppEnvironment()
}
