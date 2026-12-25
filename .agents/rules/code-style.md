# Стиль кода, конфиги и проверки (`code-style`)

## 1. Базовая гигиена файлов
- Соблюдайте [../../.editorconfig](../../.editorconfig):
  - кодировка `UTF-8` (без BOM), переводы строк `LF`, финальная пустая строка в конце файла;
  - отступ **4 пробела** для `*.swift` (и 2 пробела для `*.md`, `*.yml`, `*.json`);
  - не редактируйте `Doby.xcodeproj/project.pbxproj` вручную без крайней необходимости (при добавлении новых файлов следите за корректной регистрацией в таргете и отсутствием лишнего шума в diff).
- Сохраняйте существующие комментарии и документацию, не относящиеся к вашей задаче.

## 2. Стиль Swift и SwiftUI
- Предпочитайте `struct` (value types) для моделей, DTO, мапперов, валидаторов и `Navigation Structure`; `final class` — для `@Observable` ViewModel, сервисов, репозиториев и контейнеров; `actor` — для потокобезопасного доступа к ресурсам (`*StorageActor`, `TokenManager`).
- Группируйте разделы файла через `// MARK: - ...` (как принято в `Doby`: `State`, `Init`, `Actions`, `Private` и т.д.).
- Не используйте `print(...)` для диагностики — логируйте через `LogService.shared` (`os.Logger`) с корректными категориями и без вывода персональных данных и токенов.
- Избегайте force-unwrap (`!`), `try!` и `fatalError` в бизнес-логике и UI; используйте `guard let`, `throws` и маппинг в `AppError`.
- Выделяйте переиспользуемые элементы интерфейса в `Doby/UIComponents/`, а цвета/типографику/отступы — через `Doby/Core/DesignSystem/` и `Assets.xcassets`.
- Не дублируйте уже существующие компоненты (`PrimaryButton`, `PrimaryTextField`, `PrimaryEmptyView`, `PrimaryPhotoPicker` и др.).

## 3. Секреты и конфигурация окружения
- Никогда не коммитьте токены, ключи, сертификаты (`*.p12`, `*.mobileprovision`), приватные URL с учётными данными и локальные `.xcconfig`/`.env`.
- Конфигурация `API_BASE_URL` читается через `APIConstants` (переменная окружения схемы в `DEBUG` или `Info.plist` в `Release`); не хардкодьте адреса окружений в бизнес-коде и не оставляйте временные ngrok-URL в production-путях.
- Токены и чувствительные данные сессии хранятся только в `KeychainService` (не в `UserDefaults` и не в SQLite).

## 4. Тестирование и проверки перед PR
- Для новых unit-тестов в `dobyTests` используйте **Swift Testing** (`import Testing`, `@Test`, `#expect`), опираясь на протоколы и `Doby/Mocks/`.
- Минимальные проверки перед коммитом / PR:
  1. Сборка под симулятор:
     `xcodebuild -project Doby.xcodeproj -scheme doby -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build`
  2. Unit-тесты (если доступен iOS Simulator):
     `xcodebuild -project Doby.xcodeproj -scheme doby -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:dobyTests test`
- При добавлении нового модуля правил `.agents/rules/<topic>.md` зарегистрируйте его в [../../AGENTS.md](../../AGENTS.md) и [../../CLAUDE.md](../../CLAUDE.md).
