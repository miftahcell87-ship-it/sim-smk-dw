@echo off
setlocal
echo ============================================================
echo  [SIM-SMK SAAS] GENERATOR WHITE-LABEL APK MULTI-TENANT
echo ============================================================

powershell.exe -ExecutionPolicy Bypass -File "%~dp0build_white_label_school_apk.ps1" %*

echo.
pause
