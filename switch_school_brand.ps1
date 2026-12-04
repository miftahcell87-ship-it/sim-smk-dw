<#
.SYNOPSIS
    Skrip Otomasi Penggantian Branding & Ikon Sekolah (Multi-Tenant Launcher Icon Switcher)
.DESCRIPTION
    Mengganti logo aplikasi, nama aplikasi, ikon Android, Web, dan Windows secara otomatis
    berdasarkan pilihan sekolah yang terdaftar.
.EXAMPLE
    .\switch_school_brand.ps1 -School "dw" -RebuildApk
    .\switch_school_brand.ps1 -School "sas" -RebuildApk
#>

param (
    [Parameter(Mandatory=$false)]
    [ValidateSet("dw", "SMK_DHARMA_WANITA_KROMENGAN", "sas", "SMK_SAS_1_JAKARTA")]
    [string]$School = "dw",

    [switch]$RebuildApk,
    [switch]$RebuildWeb
)

$ErrorActionPreference = "Stop"
$RootDir = "f:\PROJEK APLIKASI\APLIKASI SEKOLAH SMK SAS"
$MobileAppDir = Join-Path $RootDir "mobile_app"

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host " 🏫 SIM-SMK SAS AUTOMATED SCHOOL BRANDING & ICON SWITCHER " -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan

$SchoolKey = $School.ToLower()
$SchoolName = ""
$SchoolDir = ""
$AppLabel = ""

if ($SchoolKey -eq "dw" -or $SchoolKey -eq "smk_dharma_wanita_kromengan") {
    $SchoolName = "SMKS Dharma Wanita Kromengan"
    $SchoolDir = "smk_dw_kromengan"
    $AppLabel = "SMK Dharma Wanita Kromengan"
} else {
    $SchoolName = "SMK SAS 1 Jakarta"
    $SchoolDir = "smk_sas_default"
    $AppLabel = "SIM-SMK SAS Super App"
}

Write-Host "Target Sekolah  : $SchoolName" -ForegroundColor Yellow
Write-Host "App Label       : $AppLabel" -ForegroundColor Yellow
Write-Host "Folder Aset     : mobile_app/assets/icons/$SchoolDir" -ForegroundColor Yellow
Write-Host ""

# 1. Salin Ikon Sekolah ke Root Asset
$SourceIcon = Join-Path $MobileAppDir "assets\icons\$SchoolDir\icon.png"
$SourceAdaptive = Join-Path $MobileAppDir "assets\icons\$SchoolDir\adaptive-icon.png"

$TargetIcon = Join-Path $MobileAppDir "assets\icons\icon.png"
$TargetAdaptive = Join-Path $MobileAppDir "assets\icons\adaptive-icon.png"

if (Test-Path $SourceIcon) {
    Copy-Item $SourceIcon $TargetIcon -Force
    Write-Host "[OK] Menyalin icon.png -> mobile_app/assets/icons/icon.png" -ForegroundColor Green
} else {
    Write-Warning "File $SourceIcon tidak ditemukan!"
}

if (Test-Path $SourceAdaptive) {
    Copy-Item $SourceAdaptive $TargetAdaptive -Force
    Write-Host "[OK] Menyalin adaptive-icon.png -> mobile_app/assets/icons/adaptive-icon.png" -ForegroundColor Green
}

# 2. Update AndroidManifest.xml (Nama Aplikasi pada Layar HP)
$ManifestPath = Join-Path $MobileAppDir "android\app\src\main\AndroidManifest.xml"
if (Test-Path $ManifestPath) {
    $manifestContent = Get-Content $ManifestPath -Raw
    $newManifest = $manifestContent -replace 'android:label="[^"]*"', "android:label=`"$AppLabel`""
    Set-Content -Path $ManifestPath -Value $newManifest -Encoding UTF8
    Write-Host "[OK] Memperbarui nama aplikasi di AndroidManifest.xml -> $AppLabel" -ForegroundColor Green
}

# 3. Generate Ulang Seluruh Ikon Android (Mipmap mdpi, hdpi, xhdpi, xxhdpi, xxxhdpi)
Write-Host "`n>> Menjalankan flutter_launcher_icons..." -ForegroundColor Cyan
Push-Location $MobileAppDir
try {
    & dart run flutter_launcher_icons
    Write-Host "[OK] Seluruh ikon Android, Web, dan Windows berhasil di-generate!" -ForegroundColor Green
} finally {
    Pop-Location
}

# 4. Opsi Rebuild APK
if ($RebuildApk) {
    Write-Host "`n>> Memulai kompilasi Release APK Android..." -ForegroundColor Cyan
    Push-Location $MobileAppDir
    try {
        & flutter build apk --release
        $ApkSource = Join-Path $MobileAppDir "build\app\outputs\flutter-apk\app-release.apk"
        $ApkWebTarget = Join-Path $MobileAppDir "build\web\sim-smk-sas.apk"
        if (Test-Path $ApkSource) {
            Copy-Item $ApkSource $ApkWebTarget -Force
            Write-Host "[SUKSES] APK Release berhasil diperbarui dan dipublikasikan ke:" -ForegroundColor Green
            Write-Host "         $ApkSource" -ForegroundColor Yellow
            Write-Host "         https://smk.wifiku.site/sim-smk-sas.apk" -ForegroundColor Yellow
        }
    } finally {
        Pop-Location
    }
}

# 5. Opsi Rebuild Web
if ($RebuildWeb) {
    Write-Host "`n>> Memulai kompilasi Flutter Web Release..." -ForegroundColor Cyan
    Push-Location $MobileAppDir
    try {
        & flutter build web --release
        Write-Host "[SUKSES] Web Portal berhasil di-build ulang!" -ForegroundColor Green
    } finally {
        Pop-Location
    }
}

Write-Host "`n==========================================================" -ForegroundColor Green
Write-Host " [SELESAI] Konfigurasi Sekolah $SchoolName Siap Digunakan! " -ForegroundColor Green
Write-Host "==========================================================" -ForegroundColor Green
