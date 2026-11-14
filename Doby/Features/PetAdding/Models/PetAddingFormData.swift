struct PetAddingFormData: Equatable {
    var petType: PetType = .dog
    var petGender: PetGender = .male
    var name: String = ""
    var breedName: String = ""
    var age: Int = 1
    var height: Int = 1
    var weight: Int = 1
    var description: String = ""
    var dietType: String = ""
    var dietPattern: String = ""
    var dietAdditionalInfo: String = ""
}

extension PetAddingFormData {
    init(pet: Pet) {
        self.init(
            petType: pet.petType,
            petGender: pet.gender,
            name: pet.name,
            breedName: pet.breedName,
            age: pet.age,
            height: pet.height,
            weight: pet.weight,
            description: pet.additionalInfo,
            dietType: pet.dietType,
            dietPattern: pet.dietPatterns,
            dietAdditionalInfo: pet.dietAdditionalInfo
        )
    }
}
