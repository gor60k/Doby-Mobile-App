# Архитектурные правила Swift / iOS (`swift-architecture`)

Этот модуль фиксирует фактические архитектурные контракты проекта **Doby** (подробная карта — в [../../docs/architecture.md](../../docs/architecture.md)).

## 1. Направление зависимостей и слои
- **`App/`** (`dobyApp`, `AppContainer`, `Factories/`, `EnvironmentKeys/`): сборка графа зависимостей и DI-фабрики экранов.
- **`Features/<Feature>/`** (`Screens/`, `Views/`, `ViewModels/`, `Models/`, `Components/`): UI и презентационная логика конкретной фичи. Фичи зависят от `Domain`, `Core`, `UIComponents` и протоколов репозиториев — не от деталей GRDB или Alamofire.
- **`Domain/`** (`Models/`, `Protocols/`): чистые доменные сущности и контракты. **Запрещено** импортировать `Alamofire`, `GRDB`, `SwiftUI` в `Domain/Models/`.
- **`Data/`** (`Network/`, `Database/`, `Repositories/`): DTO, GRDB-записи (`*Record`), мапперы (`*Mapper`) и реализации репозиториев. Репозитории инкапсулируют политику «кэш + сеть» (`cached*()` без сети и сетевые методы, обновляющие локальное хранилище).
- **`Infrastructure/`** (`Managers/`, `Services/`, `Storage/`): `DatabasePool`, `MigrationsManager`, `*StorageActor`, `@Observable *Storage`, `KeychainService`, `SessionService`, `TokenManager`, `WebSocketService`, `DeepLinkManager`, `LogService`.
- **`Core/`** и **`UIComponents/`**: базовый `ViewModel`, `LoadableState<Value>`, `AppError`, `DesignSystem`, переиспользуемые UI-компоненты.
- **`Mocks/`**: протокольные моки для SwiftUI Previews и unit-тестов (`dobyTests`).
- **`legacy/`**: архив старых контейнеров (`OldContainers`) и сетевого слоя (`OldNetwork`). **Строго запрещено** использовать, расширять или подключать код из `legacy/` в новых задачах.

## 2. Навигация (Generic Router + Navigation Structure)
Соблюдайте принцип из [../../Documentation/Documentation.md](../../Documentation/Documentation.md):
- Роутер отвечает только за выполнение переходов; у каждого стека свой тип `Route`.
- Экраны (`*Screen`) **не должны** принимать конкретные роутеры (`AppRouter`, `AuthRouter` и т.д.) и знать, в каком навигационном стеке они находятся.
- Передавайте в экран структуру действий **`<Feature>Navigation`** (набор замыканий вроде `openSettings: () -> Void`, `openDetails: (UUID) -> Void`), создаваемую на уровне навигационного стека / фабрики.

## 3. Состояние экранов, ошибки и Concurrency
- В проекте включён `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor`. Все ViewModel и `*Storage`-фасады работают на `@MainActor` с `@Observable` (`Observation`).
- Для пользовательских действий наследуйте базовый `ViewModel` (`Doby/Core/ViewModels/ViewModel.swift`) и оборачивайте async-действия в `perform { ... }` — он защищает от повторных нажатий (`isLoading`), корректно игнорирует `CancellationError` и нормализует ошибки через `AppError.from(error)`.
- Для экранов с кэшируемой загрузкой данных используйте `LoadableState<Value>` (`load(cached:fetch:)`): сначала мгновенно показывается кэш из GRDB, затем подгружаются актуальные данные с бэкенда; при сетевой ошибке поверх кэша выставляется `isStale = true` вместо потери контента.
- Тяжёлые операции БД выполняются внутри `actor` (`*StorageActor` поверх `DatabasePool`), а подписки на изменения (`ValueObservation.values(in: dbPool)`) — в `Task` с `[weak self]`, проверкой `Task.isCancelled` и обязательной отменой в `stop()`.

## 4. Локальная БД (GRDB) и миграции
- Все изменения схемы SQLite оформляются **новой** версией миграции в `MigrationsManager` (`Doby/Infrastructure/Managers/MigrationsManager.swift`). Не редактируйте уже выпущенные миграции — добавляйте следующую.
- Разделяйте DB-записи (`*Record`) и доменные модели через явные мапперы (`*RecordMapper`).
- При разлогине или инвалидации сессии (`TokenManager.onSessionInvalidated` / logout) все пользовательские таблицы и активные наблюдения (`start`/`stop`) обязаны очищаться, чтобы данные одного пользователя не просочились в сессию другого.

## 5. Сеть и авторизация
- Обычные защищённые запросы выполняются через авторизованный `apiClient` (`AuthInterceptor` + `TokenManager`); запросы без токена/рефреш — через `authApiClient`.
- Все сетевые DTO преобразуются в доменные модели на границе `Data/Network` через мапперы; View и ViewModel не работают напрямую с сетевыми DTO.
