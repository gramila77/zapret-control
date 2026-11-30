# Zapret Control

**[Скачать готовый ZIP для Windows с Flowseal внутри](https://github.com/gramila77/zapret-control/releases/latest/download/Zapret-Control-Windows.zip)**

Windows-интерфейс для [Zapret от Flowseal](https://github.com/Flowseal/zapret-discord-youtube). Автор интерфейса — **@gramila77**.

Скачай `Zapret-Control-Windows.zip` со страницы релиза, распакуй и открой `Start Zapret Control.cmd`. После подтверждения UAC выбери BAT-профиль на главной.

В «Настройках» можно включить автообновление сборки и BAT-профилей. Пока приложение открыто, оно проверяет стабильные релизы Flowseal. Новая сборка скачивается после проверки метаданных и SHA-256 и размещается отдельно. Работающий профиль продолжает работать до остановки. Для автозапуска через Планировщик Windows используется сборка в Program Files.

Интерфейс хранит настройки локально. Запросы обновлений идут к официальному репозиторию Flowseal на GitHub. GitHub-аккаунт для использования приложения не нужен.

Интерфейс собирается командой `./build-portable.ps1`. Лицензия оригинальной сборки вложена в релиз и приведена в [Flowseal-LICENSE.txt](Flowseal-LICENSE.txt).
