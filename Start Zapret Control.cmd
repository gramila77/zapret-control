@echo off
setlocal
set "ZAPRET_CONTROL_SCRIPT=%~dp0Zapret Control.ps1"
set "PSModulePath=%SystemRoot%\System32\WindowsPowerShell\v1.0\Modules"
set "ZAPRET_CONTROL_POWERSHELL=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
start "" /min "%ZAPRET_CONTROL_POWERSHELL%" -NoProfile -STA -WindowStyle Hidden -ExecutionPolicy RemoteSigned -Command "try { $ErrorActionPreference='Stop'; $p=$env:ZAPRET_CONTROL_SCRIPT; $sha=[Security.Cryptography.SHA256]::Create(); if (([BitConverter]::ToString($sha.ComputeHash([IO.File]::ReadAllBytes($p))).Replace('-','')) -ne 'A37A4A360A215C606AE63248667AC2661C0F3758E85586AACACEFCE0EB50B00D') { throw 'Launcher checksum mismatch. Extract the official release ZIP again.' }; Unblock-File -LiteralPath $p; & $p } catch { Add-Type -AssemblyName PresentationFramework; [void][Windows.MessageBox]::Show($_.Exception.Message,'Zapret Control','OK','Error'); exit 1 }"
exit /b