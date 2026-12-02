@echo off
setlocal
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0PackCheck.ps1"
exit /b %errorlevel%
