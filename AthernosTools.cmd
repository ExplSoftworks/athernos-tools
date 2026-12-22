@echo off
setlocal
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0AthernosTools-GUI.ps1" %*
endlocal
