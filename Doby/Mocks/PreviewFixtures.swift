import Foundation

enum PreviewFixtures {
    // MARK: - Cities

    static let moscow = City(id: 1, name: "Москва", translit: "moscow")
    static let saintPetersburg = City(id: 2, name: "Санкт-Петербург", translit: "saint-petersburg")
    static let kazan = City(id: 3, name: "Казань", translit: "kazan")

    static let cities: [City] = [
        moscow,
        saintPetersburg,
        kazan
    ]

    // MARK: - Users

    static let currentUserUUID = "preview-user-current"
    static let otherUserUUID = "preview-user-sitter"

    static let currentUser = User(
        uuid: currentUserUUID,
        username: "anna.smirnova@doby.app",
        firstName: "Анна",
        lastName: "Смирнова",
        patronymic: "Алексеевна",
        phone: "+7 999 420-18-35",
        city: moscow,
        bio: "Люблю долгие прогулки в парках с собаками. Всегда на связи и бережно отношусь к режиму питания и привычкам питомцев.",
        pets: pets,
        photos: []
    )

    static let otherUser = User(
        uuid: otherUserUUID,
        username: "dmitry.volkov@doby.app",
        firstName: "Дмитрий",
        lastName: "Волков",
        patronymic: nil,
        phone: "+7 916 512-90-14",
        city: saintPetersburg,
        bio: "Сертифицированный догситтер с опытом 4 года. Присылаю фотоотчёты с каждой прогулки, работаю с тревожными и активными породами.",
        pets: [otherUserPet],
        photos: []
    )

    // MARK: - Pets

    static let petVarya = Pet(
        id: 1,
        petType: .dog,
        ownerUUID: currentUserUUID,
        name: "Варя",
        age: 4,
        gender: .female,
        height: 28,
        weight: 7,
        breedName: "Вест-хайленд-уайт-терьер",
        dietType: "Натуральное питание и сухой корм супер-премиум",
        dietPatterns: "2 раза в день: утром в 8:00 и вечером в 19:30 по 90 г",
        warningTags: [
            "Аллергия на курицу",
            "Боится салютов",
            "Чувствительное пищеварение"
        ],
        specificTags: [
            "Любит детей",
            "Знает базовые команды",
            "Обожает мячик",
            "Спит с игрушкой"
        ],
        additionalInfo: "Спокойная и ласковая дома, на улице любит активно бегать на длинном поводке. Дружелюбна к другим собакам.",
        dietAdditionalInfo: "Нельзя курицу, сладкое и трубчатые кости. В качестве лакомства подходят сушёная индейка и яблоко.",
        photos: []
    )

    static let petArchie = Pet(
        id: 2,
        petType: .dog,
        ownerUUID: currentUserUUID,
        name: "Арчи",
        age: 2,
        gender: .male,
        height: 30,
        weight: 12,
        breedName: "Вельш-корги пемброк",
        dietType: "Сухой корм холистик с ягнёнком",
        dietPatterns: "2 раза в день после прогулки, свежая вода постоянно",
        warningTags: [
            "Тянет поводок при виде белок",
            "Склонность к перееданию"
        ],
        specificTags: [
            "Очень контактный",
            "Любит воду",
            "Быстро учит трюки"
        ],
        additionalInfo: "Жизнерадостный и энергичный корги. Обожает долгие прогулки и игры в перетяжки.",
        dietAdditionalInfo: "Корм строго по мерному стакану — 110 г за приём.",
        photos: []
    )

    static let petMila = Pet(
        id: 3,
        petType: .cat,
        ownerUUID: currentUserUUID,
        name: "Мила",
        age: 3,
        gender: .female,
        height: 24,
        weight: 4,
        breedName: "Британская короткошёрстная",
        dietType: "Влажный и сухой корм для стерилизованных кошек",
        dietPatterns: "Небольшими порциями 3 раза в день",
        warningTags: [
            "Не любит резкие движения",
            "Осторожна с незнакомцами"
        ],
        specificTags: [
            "Спокойный характер",
            "Чистоплотная",
            "Любит подоконник"
        ],
        additionalInfo: "Домашняя кошка, быстро привыкает к спокойному голосу. Игрушка-удочка помогает наладить контакт.",
        dietAdditionalInfo: "Воду предпочитает из питьевого фонтанчика.",
        photos: []
    )

    static let otherUserPet = Pet(
        id: 101,
        petType: .dog,
        ownerUUID: otherUserUUID,
        name: "Бруно",
        age: 5,
        gender: .male,
        height: 58,
        weight: 31,
        breedName: "Золотистый ретривер",
        dietType: "Сухой корм с лососем и рисом",
        dietPatterns: "2 раза в день по 180 г",
        warningTags: [
            "Подбирает на улице без контроля"
        ],
        specificTags: [
            "Добрый и терпеливый",
            "Отлично плавает",
            "Приучен к городу"
        ],
        additionalInfo: "Идеальный компаньон для прогулок. Спокойно ездит в машине и общественном транспорте.",
        dietAdditionalInfo: "Без ограничений, кроме запрещённых для собак продуктов.",
        photos: []
    )

    static let pets: [Pet] = [
        petVarya,
        petArchie,
        petMila
    ]
}
