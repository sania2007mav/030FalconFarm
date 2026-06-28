@echo off
chcp 65001 >nul
cd /d "d:\Projects\030FalconFarm"

set ONEC_EXE=C:\Program Files\1cv8\8.3.27.2130\bin\1cv8.exe
set LOG=build\load-extension-Integration.log
set XML=src\cfe\Integration

del /q "%LOG%" 2>nul

echo [1/2] LoadConfigFromFiles...
"%ONEC_EXE%" DESIGNER /S "localhost\test9" /DisableStartupDialogs /DisableStartupMessages /Out "%LOG%" /LoadConfigFromFiles "%XML%" -Extension "Integration" -updateConfigDumpInfo
set ERR1=%ERRORLEVEL%
echo Load errorlevel: %ERR1%
if exist "%LOG%" type "%LOG%"
if not %ERR1%==0 exit /b %ERR1%

del /q "%LOG%" 2>nul
echo [2/2] UpdateDBCfg...
"%ONEC_EXE%" DESIGNER /S "localhost\test9" /DisableStartupDialogs /DisableStartupMessages /Out "%LOG%" /UpdateDBCfg -Extension "Integration"
set ERR2=%ERRORLEVEL%
echo Update errorlevel: %ERR2%
if exist "%LOG%" type "%LOG%"
exit /b %ERR2%
