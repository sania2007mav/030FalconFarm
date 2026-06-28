# Falcon Pharmacy — интеграции 1С

Разработка интеграций для **1С:Аптека для Казахстана** (Falcon Pharmacy).

## Структура

| Каталог | Содержимое |
|---------|------------|
| `src/cfe/Integration` | Расширение Integration (Pharmcenter, загрузка накладных) |
| `src/cfe/phCenter` | Расширение phCenter (Pharmcenter, контроль сроков) |
| `src/epf` | Внешние обработки |
| `src/erf` | Внешние отчёты |
| `build/` | Скрипты сборки и загрузки |
| `docs/` | Документация и схемы |

## Документация

- [Схема интеграций](docs/integration-roadmap/index.html) — статус: Pharmcenter (архив), прямые интеграции с поставщиками, roadmap

## Сборка

Настройки devbase: `.1c-devbase.bat`. Скрипты сборки — в `build/`.
