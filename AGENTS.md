# Инструкции проекта `Doby` для ИИ-агентов

Этот файл — корневая точка входа для всех ИИ-агентов (Antigravity, Claude Code, Codex и др.), работающих с iOS-приложением **Doby** (`Doby.xcodeproj`). Детальные правила разнесены по коротким модулям в `.agents/rules/`.

> **Правило загрузки:** агенты, которые не подгружают `.agents/rules/*.md` автоматически, обязаны прочитать нужный модуль по ссылке из таблицы ниже **до начала работы** в соответствующей области.

## Карта документов

- [CONTRIBUTING.md](CONTRIBUTING.md) — регламент Git (GitFlow-лайт: `develop` + `main`), коммитов, PR, код-ревью и DoD.
- [docs/architecture.md](docs/architecture.md) — живое описание архитектуры `Doby` (слои, DI, GRDB-кэш, сеть, навигация).
- [Documentation/Documentation.md](Documentation/Documentation.md) — исходная проектная документация по навигации (Generic Router + Navigation Structure).
- [docs/decisions/README.md](docs/decisions/README.md) — реестр и шаблон архитектурных решений (ADR).
- [docs/specs/README.md](docs/specs/README.md) — порядок и шаблон коротких спек до реализации фич.
- [.agents/README.md](.agents/README.md) — структура каталога `.agents/` (`rules/`, `skills/`, `tasks/`).

## Модули правил (`.agents/rules/`)

| Модуль | Когда читать | Зона ответственности |
| :--- | :--- | :--- |
| [git.md](.agents/rules/git.md) | Перед любыми действиями с Git | Ветки (`develop`/`main`), формат коммитов, обязательное подтверждение `commit`/`push`/`merge`, авторство |
| [workflow.md](.agents/rules/workflow.md) | В начале каждой задачи | Исследование и согласование до кода, спеки, `docs/architecture.md`, ADR, `.agents/tasks/` |
| [code-style.md](.agents/rules/code-style.md) | Перед правкой кода, конфигов и запуском проверок | Форматирование (`.editorconfig`), секреты/`API_BASE_URL`, Swift/SwiftUI стиль, команды `xcodebuild` |
| [swift-architecture.md](.agents/rules/swift-architecture.md) | Перед любыми изменениями в `Doby/` | Слои `App`/`Features`/`Domain`/`Data`/`Infrastructure`, Generic Router, `ViewModel` + `LoadableState`, GRDB-миграции, запрет `legacy/` |
| [production-readiness.md](.agents/rules/production-readiness.md) | При проектировании и реализации фич | Production-ready iOS-инженерия: SPM, `MainActor`/Concurrency, память, безопасность Keychain, отказоустойчивость |

## Базовые инварианты

1. **Анализ и согласование до правок:** сначала изучите код на чтение, отделите факты от предположений, уточните неоднозначности и дождитесь подтверждения плана от человека перед редактированием файлов.
2. **Прозрачность и проверка:** опирайтесь только на фактически прочитанные файлы и вывод команд; не подменяйте реализацию заглушками или `TODO`.
3. **Человек владеет Git-историей:** не выполняйте `git commit`, `git push`, `git merge`, `git pull`, `git rebase` и разрушающие операции без явного подтверждения человека; `Co-Authored-By` и подписи ИИ запрещены (см. [git.md](.agents/rules/git.md)).
4. **Защита секретов:** не коммитьте токены, ключи, сертификаты, локальные `.xcconfig`/`.env` и пользовательские настройки Xcode (`xcuserdata/`).
5. **Чистота архитектуры:** новый код пишется только в актуальных слоях (`App`, `Features`, `Domain`, `Data`, `Infrastructure`, `Core`, `UIComponents`); папка `legacy/` — только справочная, расширять и подключать её запрещено.
6. **Production-ready с этапа проектирования:** учитывайте офлайн-кэш (GRDB), корректную отмену `Task`, безопасность Keychain и отсутствие `force-unwrap` / `fatalError` в пользовательских сценариях.

## Команды проекта (сборка и тесты)

> Проект использует `Doby.xcodeproj`, схему `doby` (`SWIFT_VERSION = 5.0`, `IPHONEOS_DEPLOYMENT_TARGET = 26.0`, `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor`). Тесты в `dobyTests` написаны на **Swift Testing** (`import Testing`, `@Test`, `#expect`).

- **Проверка сборки под симулятор (без подписи):**
  ```bash
  xcodebuild -project Doby.xcodeproj -scheme doby -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build
  ```
- **Запуск unit-тестов (`dobyTests`) на симуляторе iPhone:**
  ```bash
  xcodebuild -project Doby.xcodeproj -scheme doby -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:dobyTests test
  ```
- **Запуск UI-тестов (`dobyUITests`):**
  ```bash
  xcodebuild -project Doby.xcodeproj -scheme doby -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:dobyUITests test
  ```
- **Список доступных симуляторов (если нужно уточнить `name=`):**
  ```bash
  xcrun simctl list devices available
  ```
