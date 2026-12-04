param(
    [string]$School = "dw"
)

$ErrorActionPreference = "Stop"
$RootDir = "f:\PROJEK APLIKASI\APLIKASI SEKOLAH SMK SAS"
$DesktopDir = Join-Path $RootDir "desktop_app"
$WebBuildDir = Join-Path $RootDir "mobile_app\build\web"
$IconPath = Join-Path $RootDir "mobile_app\windows\runner\resources\app_icon.ico"
$CscPath = "C:\Windows\Microsoft.NET\Framework64\v4.0.30319\csc.exe"

if (-not (Test-Path $CscPath)) {
    $CscPath = "C:\Windows\Microsoft.NET\Framework\v4.0.30319\csc.exe"
}

if (-not (Test-Path $CscPath)) {
    Write-Error "Kompilator C# (csc.exe) tidak ditemukan di sistem Windows ini."
    exit 1
}

Write-Host "============================================================" -ForegroundColor Cyan
Write-Host " [SIM-SMK SAAS] BUILD NATIVE DESKTOP EXECUTABLE (.EXE)      " -ForegroundColor Yellow
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "Kompilator  : $CscPath" -ForegroundColor Gray
Write-Host "Icon Asset  : $IconPath" -ForegroundColor Gray
Write-Host ""

# 1. Build SMK Dharma Wanita Kromengan Desktop.exe
$SourceDW = Join-Path $DesktopDir "desktop_runner_dw.cs"
$TargetDW = Join-Path $DesktopDir "SMK-Dharma-Wanita-Kromengan-Desktop.exe"

Write-Host "[1/2] Mengompilasi SMK-Dharma-Wanita-Kromengan-Desktop.exe..." -ForegroundColor Yellow
if (Test-Path $IconPath) {
    & $CscPath /nologo /target:winexe /win32icon:"$IconPath" /out:"$TargetDW" "$SourceDW"
} else {
    & $CscPath /nologo /target:winexe /out:"$TargetDW" "$SourceDW"
}
Write-Host "  -> Berhasil dibuat: $TargetDW" -ForegroundColor Green

# 2. Build SIM-SMK-SAS-Desktop.exe
$SourceSAS = Join-Path $DesktopDir "desktop_runner.cs"
$TargetSAS = Join-Path $DesktopDir "SIM-SMK-SAS-Desktop.exe"

Write-Host "[2/2] Mengompilasi SIM-SMK-SAS-Desktop.exe..." -ForegroundColor Yellow
if (Test-Path $IconPath) {
    & $CscPath /nologo /target:winexe /win32icon:"$IconPath" /out:"$TargetSAS" "$SourceSAS"
} else {
    & $CscPath /nologo /target:winexe /out:"$TargetSAS" "$SourceSAS"
}
Write-Host "  -> Berhasil dibuat: $TargetSAS" -ForegroundColor Green

# 3. Distribusikan ke Root Folder & Web Portal
Write-Host ""
Write-Host ">> Menyalin file EXE ke Root Folder & Web Portal..." -ForegroundColor Cyan

# Ke Root Folder untuk kemudahan klik pengguna
Copy-Item $TargetDW (Join-Path $RootDir "SMK-Dharma-Wanita-Kromengan-Desktop.exe") -Force
Copy-Item $TargetSAS (Join-Path $RootDir "SIM-SMK-SAS-Desktop.exe") -Force

# Ke Web Portal (mobile_app/build/web) agar bisa diunduh via https://smk.wifiku.site
if (Test-Path $WebBuildDir) {
    Copy-Item $TargetDW (Join-Path $WebBuildDir "SMK-Dharma-Wanita-Kromengan-Desktop.exe") -Force
    Copy-Item $TargetDW (Join-Path $WebBuildDir "smk-dw-kromengan.exe") -Force
    Copy-Item $TargetSAS (Join-Path $WebBuildDir "SIM-SMK-SAS-Desktop.exe") -Force
    Write-Host "  -> Berhasil disalin ke portal web (tersedia untuk diunduh online)." -ForegroundColor Green
}

$DWSizeKB = [math]::Round(((Get-Item $TargetDW).Length / 1KB), 1)
$SASSizeKB = [math]::Round(((Get-Item $TargetSAS).Length / 1KB), 1)

Write-Host ""
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host " SUKSES! APLIKASI DESKTOP WINDOWS BERHASIL DICETAK!         " -ForegroundColor Green
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "1. $TargetDW ($DWSizeKB KB)" -ForegroundColor Yellow
Write-Host "   Link Web : https://smk.wifiku.site/SMK-Dharma-Wanita-Kromengan-Desktop.exe" -ForegroundColor Cyan
Write-Host "   Link Alt : https://smk.wifiku.site/smk-dw-kromengan.exe" -ForegroundColor Cyan
Write-Host ""
Write-Host "2. $TargetSAS ($SASSizeKB KB)" -ForegroundColor Yellow
Write-Host "   Link Web : https://smk.wifiku.site/SIM-SMK-SAS-Desktop.exe" -ForegroundColor Cyan
Write-Host ""
Write-Host "File EXE di root folder siap dijalankan (double-click)." -ForegroundColor Green
Write-Host "============================================================" -ForegroundColor Cyan
