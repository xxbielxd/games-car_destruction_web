@echo off
setlocal
title Arena - Rojo local
powershell.exe -NoProfile -File "%~dp0roblox\dev.ps1"
if errorlevel 1 pause
