@echo off
powershell.exe -NoProfile -ExecutionPolicy Bypass -STA -File "%~dp0LocalMixtape.ps1"
if errorlevel 1 pause
