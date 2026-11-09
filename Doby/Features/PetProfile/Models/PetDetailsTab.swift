enum PetDetailsTab: CaseIterable {
    case about, feedback

    var title: String {
        switch self {
        case .about: "Обо мне"
        case .feedback: "Отзывы"
        }
    }
}
