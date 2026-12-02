@echo off
setlocal
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0CopyCheck.ps1"
exit /b %errorlevel%
