@echo off
setlocal
set "SCRIPT=%~dp0folder-report.ps1"

if not exist "%SCRIPT%" (
    echo ERROR: Could not find "%SCRIPT%".
    pause
    exit /b 1
)

if "%~1"=="" (
    powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT%"
) else (
    powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT%" -FolderPath "%~1"
)

if errorlevel 1 pause
endlocal
