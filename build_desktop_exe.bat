@echo off
setlocal
echo ============================================================
echo  [SIM-SMK SAAS] BUILD NATIVE DESKTOP EXECUTABLE (.EXE)
echo ============================================================

powershell.exe -ExecutionPolicy Bypass -File "%~dp0build_desktop_exe.ps1" %*

echo.
pause
