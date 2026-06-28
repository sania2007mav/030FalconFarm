@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

REM ============================================================
REM Загрузка расширения конфигурации из XML в базу с обновлением БД
REM
REM Параметры:
REM   %1 - каталог с XML-файлами расширения
REM   %2 - имя расширения
REM   %3 - (опционально) "skipdbupdate" для пропуска обновления БД
REM
REM По умолчанию после загрузки выполняется обновление расширения в БД.
REM
REM Требует: .1c-devbase.bat в корне репозитория (см. resolve-1c-repo.bat)
REM ============================================================

call "%~dp0resolve-1c-repo.bat"
if errorlevel 1 exit /b 1
call .\.1c-devbase.bat

if "%~2"=="" (
    echo Использование: load-extension.bat ^<XML_DIR^> ^<EXT_NAME^> [skipdbupdate]
    echo.
    echo Примеры:
    echo   Загрузка + обновление БД:      load-extension.bat "src\cfe\МоёРасширение" "МоёРасширение"
    echo   Загрузка БЕЗ обновления БД:    load-extension.bat "src\cfe\МоёРасширение" "МоёРасширение" skipdbupdate
    exit /b 1
)

set "XML_DIR=%~1"
set "EXT_NAME=%~2"
set "SKIP_UPDATE=0"

if /i "%~3"=="skipdbupdate" (
    set "SKIP_UPDATE=1"
)

REM Определяем тип подключения: сервер или файловая база
if not "%ONEC_SERVER%"=="" (
    set "IB_PARAMS=/S "%ONEC_SERVER%\%ONEC_BASE%""
) else if not "%ONEC_FILEBASE_PATH%"=="" (
    set "IB_PARAMS=/F "%ONEC_FILEBASE_PATH%""
) else (
    echo Ошибка: не указан ни сервер ^(ONEC_SERVER^), ни путь к файловой базе ^(ONEC_FILEBASE_PATH^)
    exit /b 1
)

REM Формируем параметры авторизации
set "AUTH_PARAMS="
if not "%ONEC_USER%"=="" set AUTH_PARAMS=/N"%ONEC_USER%"
if not "%ONEC_PASSWORD%"=="" set AUTH_PARAMS=!AUTH_PARAMS! /P"%ONEC_PASSWORD%"

echo Загрузка расширения...
echo   Источник: %XML_DIR%
echo   Расширение: %EXT_NAME%
echo.
echo   ВАЖНО: закройте все сеансы 1С (конфигуратор и предприятие) для этой базы.
echo   Иначе загрузка может зависнуть на 100%% из-за блокировки ИБ.

set "LOG_DIR=%CD%\build"
if not exist "%LOG_DIR%" mkdir "%LOG_DIR%" 2>nul
set "LOG_FILE=%LOG_DIR%\load-extension-%EXT_NAME%.log"

REM Шаг 1: загрузка XML в конфигурацию расширения (без обновления БД)
echo.
echo [1/2] Загрузка файлов расширения...
"%ONEC_PATH%" DESIGNER !IB_PARAMS! !AUTH_PARAMS! /DisableStartupDialogs /DisableStartupMessages /Out "%LOG_FILE%" /LoadConfigFromFiles "%XML_DIR%" -Extension "%EXT_NAME%" -updateConfigDumpInfo

if %ERRORLEVEL% neq 0 (
    echo.
    echo Ошибка загрузки файлов. Проверьте лог: %LOG_FILE%
    echo Частая причина: конфигуратор или 1С:Предприятие уже подключены к базе.
    exit /b 1
)

if "%SKIP_UPDATE%"=="1" (
    echo.
    echo Файлы загружены. Обновление БД пропущено (skipdbupdate).
    echo Для применения изменений выполните обновление конфигурации БД вручную.
    exit /b 0
)

REM Шаг 2: обновление БД — отдельным вызовом (LoadConfigFromFiles + UpdateDBCfg в одной команде для расширений ненадёжны)
echo.
echo [2/2] Обновление конфигурации БД расширения...
"%ONEC_PATH%" DESIGNER !IB_PARAMS! !AUTH_PARAMS! /DisableStartupDialogs /DisableStartupMessages /Out "%LOG_FILE%" /UpdateDBCfg -Extension "%EXT_NAME%"

if %ERRORLEVEL% equ 0 (
    echo.
    echo Загрузка и обновление БД завершены успешно.
    echo Лог: %LOG_FILE%
) else (
    echo.
    echo Ошибка обновления БД. Проверьте лог: %LOG_FILE%
    echo Файлы расширения загружены, но БД не обновлена.
    exit /b 1
)

exit /b 0
