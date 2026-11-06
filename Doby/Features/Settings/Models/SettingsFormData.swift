struct SettingsFormData: Equatable {
    var firstName: String = ""
    var lastName: String = ""
    var phone: String = ""
    var selectedCityId: Int?
    var bio: String = ""
    var email: String = ""
}

extension SettingsFormData {
    init(user: User) {
        self.init(
            firstName: user.firstName ?? "",
            lastName: user.lastName ?? "",
            phone: user.phone ?? "",
            selectedCityId: user.city?.id ?? 0,
            bio: user.bio ?? "",
            email: user.username
        )
    }
}
