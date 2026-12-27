enum PetDetailsTab: CaseIterable {
    case about, feedback

    var title: String {
        switch self {
        case .about: "Описание"
        case .feedback: "Отзывы"
        }
    }
}
