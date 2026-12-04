@echo off
setlocal
echo ==========================================================
echo  PILIH BRANDING SEKOLAH & IKON APLIKASI
echo ==========================================================
echo 1. SMKS Dharma Wanita Kromengan (dw)
echo 2. SMK SAS 1 Jakarta (sas)
echo ==========================================================
set /p CHOICE="Pilih nomor (1 atau 2): "

if "%CHOICE%"=="1" (
    powershell -ExecutionPolicy Bypass -File "%~dp0switch_school_brand.ps1" -School "dw" -RebuildApk
) else if "%CHOICE%"=="2" (
    powershell -ExecutionPolicy Bypass -File "%~dp0switch_school_brand.ps1" -School "sas" -RebuildApk
) else (
    echo Pilihan tidak valid.
)
pause
