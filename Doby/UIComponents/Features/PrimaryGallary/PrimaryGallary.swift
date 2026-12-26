import SwiftUI
import Kingfisher

struct PrimaryGallary: View {
    
    let fullName: String
    let photos: [Photo]
    let hidePhotoGallary: () -> Void
    
    @State private var currentPage: Int?
    
    private let baseURL = APIConstants.getImageBaseURL()

    private func getPhotoURL(imageURL: String) -> URL? {
        guard !imageURL.isEmpty else { return nil }
        return baseURL.appendingPathComponent(imageURL)
    }
    
    init(
        fullName: String,
        photos: [Photo],
        hidePhotoGallary: @escaping () -> Void
    ) {
        self.fullName = fullName
        self.photos = photos
        self.hidePhotoGallary = hidePhotoGallary
    }
    
    var body: some View {
        VStack {
            if photos.isEmpty {
                ContentUnavailableView(
                    "Нет фотографий",
                    systemImage: "photo.on.rectangle.angled"
                )
                .foregroundStyle(.white)
            } else {
                VStack(alignment: .leading) {
                    ScrollView(.horizontal) {
                        LazyHStack(spacing: 0) {
                            ForEach(Array(photos.enumerated()), id: \.offset) { index, photo in
                                KFImage(getPhotoURL(imageURL: photo.imageURL))
                                    .placeholder {
                                        ProgressView()
                                            .tint(.white)
                                    }
                                    .resizable()
                                    .scaledToFit()
                                    .zoomable()
                                    .frame(maxWidth: .infinity, maxHeight: 420)
                                    .id(index)
                                    .containerRelativeFrame(.horizontal)
                            }
                        }
                        .scrollTargetLayout()
                    }
                    .scrollIndicators(.hidden)
                    .scrollTargetBehavior(.paging)
                    .scrollBounceBehavior(.basedOnSize)
                    .scrollPosition(id: $currentPage)
                    
                    PrimaryGalleryPagination(
                        currentPage: currentPage ?? 0,
                        itemsCount: photos.count
                    )
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.black)
        .overlay(alignment: .topLeading) {
            Button {
                hidePhotoGallary()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 36, height: 36)
                    .background(.white.opacity(0.18), in: Circle())
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel("Закрыть галерею")
            .padding(.top, 8)
            .padding(.leading, 12)
        }
    }
}

#Preview {
    PrimaryGallary(
        fullName: "UserName",
        photos: [
            Photo(
                id: 1,
                imageURL: "MockUserIcon",
                orderNumber: 1,
                isMain: true
            ),
            Photo(
                id: 2,
                imageURL: "MockUserIcon",
                orderNumber: 2,
                isMain: false
            ),
            Photo(
                id: 3,
                imageURL: "MockUserIcon",
                orderNumber: 3,
                isMain: false
            ),
        ],
        hidePhotoGallary: {}
    )
    .PreviewAppEnvironment()
}
