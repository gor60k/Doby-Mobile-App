import SwiftUI
import Kingfisher

struct PetProfileGallaryView: View {
    @Environment(\.dsPalette) private var palette

    @Binding var currentPage: Int
    let items: [Photo]

    private let baseURL = APIConstants.getImageBaseURL()

    private func getFullImageURL(imageURL: String) -> URL? {
        guard !imageURL.isEmpty else { return nil }
        return baseURL.appendingPathComponent(imageURL)
    }

    private var isPreview: Bool {
        ProcessInfo.processInfo.environment["XCODE_RUNNING_FOR_PREVIEWS"] == "1"
    }

    var body: some View {
        ZStack {
            palette.studio

            if items.isEmpty {
                Image("PetAvatarPlaceholder")
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity)
                    .frame(height: 380)
                    .clipped()
            } else {
                PrimarySlider(
                    currentPage: $currentPage,
                    items: items
                ) { slide in
                    Group {
                        if isPreview {
                            Image("PetAvatarPlaceholder")
                                .resizable()
                                .scaledToFill()
                        } else if let url = getFullImageURL(imageURL: slide.imageURL) {
                            KFImage(url)
                                .placeholder { ProgressView() }
                                .resizable()
                                .scaledToFill()
                        } else {
                            Image("PetAvatarPlaceholder")
                                .resizable()
                                .scaledToFill()
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 380)
                    .clipped()
                }
            }
        }
        .frame(height: 380)
        .clipped()
        .overlay(alignment: .bottomTrailing) {
            if items.count > 1 {
                PrimaryGalleryPagination(
                    currentPage: min(currentPage, items.count - 1),
                    itemsCount: items.count
                )
                .padding(.trailing, DSSpacing.screenHorizontal)
                .padding(.bottom, 40)
            }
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
