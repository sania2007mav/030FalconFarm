@echo off
chcp 65001 >nul
cd /d "%~dp0.."
call .1c-devbase.bat

set "LOG=build\load-extension-Integration.log"
set "XML=src\cfe\Integration"
set "EXT=Integration"

echo.
echo Загрузка расширения %EXT%...
echo ВАЖНО: закройте конфигуратор и все сеансы 1С для базы %ONEC_SERVER%\%ONEC_BASE%
echo.

"%ONEC_PATH%" DESIGNER /S "%ONEC_SERVER%\%ONEC_BASE%" /DisableStartupDialogs /DisableStartupMessages /Out "%LOG%" /LoadConfigFromFiles "%XML%" -Extension "%EXT%" -updateConfigDumpInfo
if errorlevel 1 (
    echo.
    echo ОШИБКА загрузки. Лог:
    type "%LOG%"
    exit /b 1
)

echo.
echo Обновление БД расширения...
"%ONEC_PATH%" DESIGNER /S "%ONEC_SERVER%\%ONEC_BASE%" /DisableStartupDialogs /DisableStartupMessages /Out "%LOG%" /UpdateDBCfg -Extension "%EXT%"
if errorlevel 1 (
    echo.
    echo ОШИБКА обновления БД. Лог:
    type "%LOG%"
    exit /b 1
)

echo.
echo Готово. Проверьте в конфигураторе: расширение Integration должно содержать
echo   - CommonModule.integration_ЗагрузкаНакладнойУТ
echo   - Document.ПоступлениеТоваров / Form.ФормаДокумента
echo.
exit /b 0
