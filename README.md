<div align="center">
  <img src="assets/icon.png" width="96" height="96" alt="Иконка ЕСКДЕШЕР" />
  <h1>ЕСКДЕШЕР · Blood</h1>
  <p>Офлайн-приложение на <a href="https://github.com/anomalyco/blood">Blood</a> для оформления документов Word (<code>.docx</code>) по правилам ЕСКД в Windows x64.</p>
  <p>
    <a href="https://github.com/kirillsql1kaa11/eskdesher-blood/releases/latest/download/Eskdesher.exe"><img src="https://img.shields.io/badge/Скачать-.exe_(1_МБ)-2563EB?style=for-the-badge" alt="Скачать EXE для Windows x64 (1 МБ)" /></a>
    <a href="https://github.com/kirillsql1kaa11/eskdesher-blood/releases/latest"><img src="https://img.shields.io/badge/Версия-v0.1.0-0F172A?style=for-the-badge" alt="Версия 0.1.0" /></a>
    <img src="https://img.shields.io/badge/Офлайн-100%25_локально-059669?style=for-the-badge" alt="100% локально" />
    <img src="https://img.shields.io/badge/Лицензия-MIT-64748B?style=for-the-badge" alt="Лицензия MIT" />
  </p>
</div>

Перенос [ЕСКДЕШЕРА на Rust](https://github.com/kirillsql1kaa11/eskdesher). Интерфейс, обработка документов и правила оформления реализованы на Blood. Для работы не нужны Word, .NET и подключение к интернету.

## Интерфейс v0.1.0

ЕСКДЕШЕР подхватывает тему Windows при запуске. Переключить тему вручную можно кнопкой в правом верхнем углу.

<p align="center">
  <a href="docs/images/dark.jpg"><img src="docs/images/dark.jpg" width="48%" alt="ЕСКДЕШЕР в тёмной теме" /></a>
  <a href="docs/images/light.jpg"><img src="docs/images/light.jpg" width="48%" alt="ЕСКДЕШЕР в светлой теме" /></a>
</p>

## Как пользоваться

1. Запустите `Eskdesher.exe`. Перетащите в окно файл DOCX или нажмите **Ctrl+O**.
2. Выберите правила и нажмите **Enter**.
3. Проверьте статистику и сохраните копию через **Ctrl+S**. Выберите свободное имя, чтобы сохранить оригинал.

## Возможности

- Times New Roman, 14 пт, чёрный цвет, одинарный интервал, отступ первой строки 1,5 см.
- А4 с сохранением ориентации. Поля 20 мм сверху, снизу и слева, 15 мм справа.
- Распознавание заголовков, полужирное начертание и удаление завершающей точки.
- Нумерация рисунков и таблиц, оформление подписей, вставка заготовок для недостающих названий.
- Светлая и тёмная темы, фоновая обработка и статистика.

После обработки проверьте названия рисунков и таблиц. Программа распознаёт структуру по стилям и тексту. Она не проверяет соответствие всем стандартам ЕСКД. Поддерживаются обычные незашифрованные DOCX с префиксом `w:`. Основные изменения затрагивают `word/document.xml` и `word/styles.xml`. Ограничение для каждой из этих частей составляет 128 МиБ.

## Командная строка

```powershell
Start-Process .\out\Eskdesher.exe -ArgumentList '"Отчёт.docx" "Отчёт_ЕСКД.docx"' -Wait -PassThru
```

Код выхода 0 означает успех, 2 — ошибку чтения или обработки, 3 — невозможность сохранить файл. При передаче одного пути документ откроется в интерфейсе.

## Сборка

Windows x64, PowerShell 7, Git, [Blood 0.0.25](https://github.com/anomalyco/blood/releases/tag/v0.0.25) и LLVM-MinGW с clang, llvm-ar и windres в PATH.

```powershell
pwsh -File build.ps1
```

Скрипт загружает исходники зависимостей при первой сборке. Компилятор Blood генерирует LLVM IR, затем clang собирает `out/Eskdesher.exe`. Окно использует Win32 и ресурсы Windows. ZIP и XML обрабатываются через статически подключаемые библиотеки на C — [miniz 3.0.2](https://github.com/richgel999/miniz) и [Mini-XML 3.3.1](https://github.com/michaelrsweet/mxml). Собственного кода на C или C# в проекте нет.

## Лицензия

[MIT](LICENSE). Зависимости распространяются по своим лицензиям.
