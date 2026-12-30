# Архитектура iOS-приложения `Doby`

Живой документ, описывающий фактическую структуру проекта **Doby** (`Doby.xcodeproj`). Обновляйте его при добавлении новых слоёв, ключевых сервисов, фич-модулей или изменении потоков данных.

## 1. Обзор и стек

- **Платформа:** iOS (`IPHONEOS_DEPLOYMENT_TARGET = 26.0`, `SWIFT_VERSION = 5.0`, `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor`).
- **UI и состояние:** SwiftUI + `Observation` (`@Observable`), кастомный `DesignSystem` и библиотека `UIComponents/`.
- **Сеть:** `Alamofire` (`nonisolated APIClient`, `APIEndpointProtocol`, `AuthInterceptor`, `TokenManager`, `NetworkLogService` с `#if DEBUG` и редактированием секретов) + `WebSocketService` для чата.
- **Локальная БД и кэш:** `GRDB.swift` (`DatabasePool` в `Application Support/Database/app.sqlite` + `MigrationsManager` v1–v5 + реактивный `ValueObservation`).
- **Медиа и утилиты:** `Kingfisher`, `QRCode` (`dagronf/QRCode`), `KeychainService`, `LogService` (`os.Logger`).
- **Тесты:** `dobyTests` (**Swift Testing**: `import Testing`, `@Test`, `#expect`), `dobyUITests`.

## 2. Карта слоёв (`Doby/`)

```text
Doby/
├── App/              # Точка входа (dobyApp, AppRootView), AppContainer (DI), Factories/, EnvironmentKeys/ (UserTargetKey)
├── Features/         # Фич-модули (Auth, Welcome, RootTab, Profile, Pet, PetProfile, PetAdding, PetSettings, Orders, Chat, Settings)
├── Navigation/       # Generic Router, Navigation Stacks и структуры действий (Navigation Structure)
├── Domain/           # Чистые доменные модели (Models/, без SwiftUI/GRDB/Alamofire) и протоколы репозиториев (Protocols/)
├── Data/
│   ├── Network/      # nonisolated APIClient, APIEndpointProtocol, AuthInterceptor, APIConstants, API-сервисы, DTO и мапперы
│   ├── Database/     # GRDB *Record, *Snapshot и *RecordMapper (User, Pet, Cities, Chat, Message)
│   └── Repositories/ # Реализации cache-first + network репозиториев (Auth, User, Pet, Chat)
├── Infrastructure/
│   ├── Managers/     # MigrationsManager, TokenManager, DeepLinkManager
│   ├── Services/     # KeychainService, SessionService, LogService, NetworkLogService, WebSocketService, ThemeService, PrimaryColorService
│   └── Storage/      # *StorageActor (GRDB actor) + @MainActor @Observable *Storage фасады
├── Core/             # Базовый ViewModel, LoadableState<Value>, AppError, DesignSystem/, Extensions/
├── UIComponents/     # Переиспользуемые компоненты (Actions, Forms, Layout, Typography, Features)
└── Mocks/            # Моки репозиториев, сервисов и хранилищ для тестов и Previews
```

> Каталог `legacy/` в корне репозитория (`OldContainers`, `OldNetwork`) является архивным. Новый код **не должен** на него ссылаться.

## 3. Граф зависимостей и DI (`AppContainer`)

Единая точка сборки зависимостей — `@MainActor @Observable final class AppContainer` (`Doby/App/Containers/AppContainer.swift`):

1. Инициализирует `DatabasePool` (`app.sqlite`) и применяет миграции через `MigrationsManager.makeMigrator()`.
2. Создаёт акторы БД (`UserStorageActor`, `PetStorageActor`, `CityStorageActor`) и их `@Observable`-фасады (`UserStorage`, `PetStorage`, `CityStorage`).
3. Поднимает `KeychainService`, `SessionService`, `TokenManager` (с `onSessionInvalidated`, который очищает и останавливает пользовательские хранилища) и два экземпляра `APIClient`:
   - `authApiClient` (без `AuthInterceptor` — для обновления токенов и первичной авторизации);
   - `apiClient` (с `AuthInterceptor` — для защищённых запросов, включая `logout` и `deleteMe`).
4. Собирает протокольные репозитории (`AuthRepository`, `UserRepository`, `PetRepository`) и запускает наблюдение GRDB для активной сессии (`start(userUUID:)`).
5. Передаётся в дерево SwiftUI напрямую через `.environment(container)` (в модификаторе `.appEnvironment(...)`); экраны получают контейнер через `@Environment(AppContainer.self)` и собираются фабриками из `App/Factories/`.

## 4. Потоки данных (Cache-first + Reactive GRDB)

1. **Чтение данных на экране (`LoadableState<Value>`):**
   - `ViewModel` вызывает `load(cached:fetch:)`.
   - Сначала читается локальный кэш через репозиторий (`cached*()` → `*Storage` → `*StorageActor` → `dbPool.read`). Если кэш есть, экран сразу переходит в `.loaded`.
   - Параллельно идёт сетевой запрос (`nonisolated APIClient` → декодирование вне `MainActor` → DTO → `*Mapper` → `Domain`), результат сохраняется в GRDB (`dbPool.write`).
   - Если сеть упала при наличии кэша, контент сохраняется, а `LoadableState.isStale` становится `true`.
2. **Реактивные обновления:**
   - `*StorageActor.observe(...)` возвращает `AsyncValueObservation` (`GRDB ValueObservation.values(in: dbPool)`).
   - `*Storage` слушает поток в `Task` на `@MainActor` и обновляет `@Observable`-свойства, автоматически перерисовывая подписанные экраны.
3. **Пользовательские действия (`ViewModel.perform`):**
   - Блокирует повторный запуск пока `isLoading == true`, игнорирует `CancellationError`, маппит любые ошибки в локализованный `AppError`.

## 5. Навигация

Используется паттерн **Generic Router + Navigation Structure** (подробнее в [../Documentation/Documentation.md](../Documentation/Documentation.md)):
- У каждого навигационного стека свой тип `Route`.
- Экраны получают только структуру действий `<Feature>Navigation` (набор колбэков) и не зависят от конкретных роутеров.

## 6. Связанные документы

- [Реестр архитектурных решений (ADR)](decisions/README.md)
- [Спеки фич](specs/README.md)
- [Архитектурные правила для агентов](../.agents/rules/swift-architecture.md)
