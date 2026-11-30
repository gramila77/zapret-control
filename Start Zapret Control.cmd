@echo off
setlocal
set "shell=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
"%shell%" -NoProfile -STA -WindowStyle Hidden -ExecutionPolicy RemoteSigned -File "%~dp0Zapret Control.ps1"
if errorlevel 1 (
    echo.
    echo Windows could not start Zapret Control. See Readme.txt in this folder.
    pause
)
