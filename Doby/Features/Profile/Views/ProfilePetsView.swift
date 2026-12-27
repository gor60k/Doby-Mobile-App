import SwiftUI

struct ProfilePetsView: View {
    @Environment(\.userTarget) private var target
    @Environment(\.dsPalette) private var palette

    @Binding var currentPage: Int
    @State private var scrolledPage: Int?

    let pets: [Pet]

    let openPetAdding: () -> Void
    let openPetProfile: (Int) -> Void

    private var emptyViewTitle: String {
        if target.isCurrentUser {
            return "Вы пока не добавили ни одного питомца"
        } else {
            return "Пользователь пока не добавил ни одного питомца"
        }
    }

    var body: some View {
        if pets.isEmpty {
            PrimaryEmptyView(
                icon: "pawprint.fill",
                title: emptyViewTitle,
                description: "Добавьте своего первого питомца, чтобы начать",
                buttonTitle: "Добавить питомца",
                buttonIcon: "plus",
                action: { openPetAdding() }
            )
        } else {
            VStack(spacing: DSSpacing.sm) {
                ScrollView(.horizontal) {
                    LazyHStack(spacing: DSSpacing.sm) {
                        ForEach(Array(pets.enumerated()), id: \.element.id) { index, pet in
                            ProfilePetCardView(
                                id: pet.id,
                                imageURL: pet.photos.first(where: \.isMain)?.imageURL ?? pet.photos.first?.imageURL,
                                name: pet.name,
                                breedName: pet.breedName,
                                age: pet.age,
                                gender: pet.gender,
                                description: pet.additionalInfo,
                                openPetProfile: { id in
                                    openPetProfile(id)
                                }
                            )
                            .containerRelativeFrame(.horizontal)
                            .id(index)
                        }
                    }
                    .scrollTargetLayout()
                }
                .scrollIndicators(.hidden)
                .scrollTargetBehavior(.viewAligned)
                .scrollPosition(id: $scrolledPage)
                .scrollClipDisabled()

                if pets.count > 1 || target.isCurrentUser {
                    HStack(alignment: .center) {
                        if pets.count > 1 {
                            PrimaryPagination(
                                numberOfPages: pets.count,
                                currentPage: min(currentPage, max(pets.count - 1, 0))
                            )
                        }

                        Spacer(minLength: DSSpacing.xs)

                        if target.isCurrentUser {
                            Button {
                                openPetAdding()
                            } label: {
                                Label("Добавить питомца", systemImage: "plus")
                                    .dsTextStyle(.footnote, color: palette.ink)
                                    .padding(.vertical, DSSpacing.xs)
                                    .padding(.horizontal, DSSpacing.sm)
                                    .background(
                                        RoundedRectangle.ds(DSRadius.xs)
                                            .fill(palette.soft)
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .onAppear {
                scrolledPage = min(currentPage, max(pets.count - 1, 0))
            }
            .onChange(of: scrolledPage) { _, newValue in
                if let newValue, newValue != currentPage {
                    currentPage = newValue
                }
            }
            .onChange(of: currentPage) { _, newValue in
                if scrolledPage != newValue {
                    scrolledPage = newValue
                }
            }
            .onChange(of: pets.count) { _, newCount in
                if newCount > 0 && currentPage >= newCount {
                    currentPage = newCount - 1
                    scrolledPage = newCount - 1
                } else if newCount == 0 {
                    currentPage = 0
                    scrolledPage = 0
                }
            }
        }
    }
}
