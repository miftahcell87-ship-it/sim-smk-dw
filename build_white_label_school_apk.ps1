param(
    [string]$SchoolName = "SMK DHARMA WANITA KROMENGAN",
    [string]$SchoolShortName = "SMK DW Kromengan",
    [string]$TenantId = "SMK-DW-KROMENGAN",
    [string]$Tagline = "Unggul, Berkarakter & Terpercaya",
    [string]$Npsn = "20517715",
    [string]$Address = "Kromengan, Kab. Malang, Jawa Timur",
    [string]$LogoPath = "f:\PROJEK APLIKASI\APLIKASI SEKOLAH SMK SAS\icon.png",
    [string]$AdaptiveIconPath = "f:\PROJEK APLIKASI\APLIKASI SEKOLAH SMK SAS\adaptive-icon.png",
    [string]$PrimaryColor = "#1E3A8A",
    [string]$AccentColor = "#2563EB",
    [string]$ApiBaseUrl = "https://smk.wifiku.site/api",
    [switch]$SkipBuildApk,
    [switch]$SkipBuildWeb
)

Write-Host "============================================================" -ForegroundColor Cyan
Write-Host " [SIM-SMK SAAS] GENERATOR WHITE-LABEL APK MULTI-TENANT      " -ForegroundColor Yellow
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "Target Sekolah    : $SchoolName" -ForegroundColor Green
Write-Host "Nama Singkat      : $SchoolShortName" -ForegroundColor Green
Write-Host "Tenant ID         : $TenantId" -ForegroundColor Green
Write-Host "NPSN              : $Npsn" -ForegroundColor Green
Write-Host "Alamat            : $Address" -ForegroundColor Green
Write-Host "Logo File         : $LogoPath" -ForegroundColor Green
Write-Host "Primary Color     : $PrimaryColor" -ForegroundColor Green
Write-Host "API Base URL      : $ApiBaseUrl" -ForegroundColor Green
Write-Host "------------------------------------------------------------" -ForegroundColor Cyan

$AppDir = "f:\PROJEK APLIKASI\APLIKASI SEKOLAH SMK SAS\mobile_app"

# 1. Update Logo Asset
if (Test-Path $LogoPath) {
    Write-Host "[1/6] Menyalin logo ke assets/icons..." -ForegroundColor Yellow
    Copy-Item -Path $LogoPath -Destination "$AppDir\assets\icons\icon.png" -Force
    if (Test-Path $AdaptiveIconPath) {
        Copy-Item -Path $AdaptiveIconPath -Destination "$AppDir\assets\icons\adaptive-icon.png" -Force
    } else {
        Copy-Item -Path $LogoPath -Destination "$AppDir\assets\icons\adaptive-icon.png" -Force
    }
    Write-Host "  -> Logo berhasil disalin." -ForegroundColor Green
} else {
    Write-Host "  -> Warning: LogoPath tidak ditemukan di $LogoPath, menggunakan logo yang ada." -ForegroundColor DarkYellow
}

# 2. Update assets/config/school_config.json
Write-Host "[2/6] Memperbarui assets/config/school_config.json..." -ForegroundColor Yellow
$ConfigJson = @{
    tenant_id = $TenantId
    school_name = $SchoolName
    school_short_name = $SchoolShortName
    tagline = $Tagline
    npsn = $Npsn
    address = $Address
    logo_asset = "assets/icons/icon.png"
    hero_badge = "SMK Bisa! SMK Hebat!"
    primary_color = $PrimaryColor
    accent_color = $AccentColor
    api_base_url = $ApiBaseUrl
} | ConvertTo-Json -Depth 5

$ConfigDir = "$AppDir\assets\config"
if (!(Test-Path $ConfigDir)) { New-Item -ItemType Directory -Path $ConfigDir -Force | Out-Null }
Set-Content -Path "$ConfigDir\school_config.json" -Value $ConfigJson -Encoding UTF8
Write-Host "  -> school_config.json berhasil disimpan." -ForegroundColor Green

# 3. Update AndroidManifest.xml (Label Nama Aplikasi di Layar HP)
Write-Host "[3/6] Mengubah label nama aplikasi di AndroidManifest.xml..." -ForegroundColor Yellow
$ManifestPath = "$AppDir\android\app\src\main\AndroidManifest.xml"
$ManifestContent = Get-Content -Path $ManifestPath -Raw -Encoding UTF8
$ManifestContent = [System.Text.RegularExpressions.Regex]::Replace($ManifestContent, 'android:label="[^"]*"', "android:label=`"$SchoolName`"")
Set-Content -Path $ManifestPath -Value $ManifestContent -Encoding UTF8
Write-Host "  -> android:label diset menjadi: '$SchoolName'" -ForegroundColor Green

# 4. Generate Launcher Icons
Write-Host "[4/6] Mengenerate Launcher Icons (Android, Web, Windows)..." -ForegroundColor Yellow
Push-Location $AppDir
try {
    & dart run flutter_launcher_icons
    Write-Host "  -> Launcher Icons berhasil dibuat." -ForegroundColor Green
} catch {
    Write-Host "  -> Gagal generate icon: $_" -ForegroundColor Red
}

# 5. Build Flutter Web (Jika tidak diskip)
if (-not $SkipBuildWeb) {
    Write-Host "[5/6] Mengompilasi Flutter Web Release..." -ForegroundColor Yellow
    & flutter build web --release --no-tree-shake-icons
    Write-Host "  -> Flutter Web berhasil dibuild!" -ForegroundColor Green
}

# 6. Build APK Release (Jika tidak diskip)
$SanitizedName = $SchoolName -replace '[^a-zA-Z0-9_\-]', '_'
$TargetApkName = "$SanitizedName.apk"

if (-not $SkipBuildApk) {
    Write-Host "[6/6] Mengompilasi APK Release untuk $SchoolName..." -ForegroundColor Yellow
    & flutter build apk --release
    
    $SourceApk = "$AppDir\build\app\outputs\flutter-apk\app-release.apk"
    if (Test-Path $SourceApk) {
        $DestApk = "$AppDir\build\app\outputs\flutter-apk\$TargetApkName"
        Copy-Item -Path $SourceApk -Destination $DestApk -Force
        
        # Buat folder download di web
        $DownloadDir = "$AppDir\build\web\download"
        if (!(Test-Path $DownloadDir)) { New-Item -ItemType Directory -Path $DownloadDir -Force | Out-Null }
        Copy-Item -Path $SourceApk -Destination "$DownloadDir\$TargetApkName" -Force
        Copy-Item -Path $SourceApk -Destination "$AppDir\build\web\$TargetApkName" -Force
        Copy-Item -Path $SourceApk -Destination "$AppDir\build\web\smk-dw-kromengan.apk" -Force
        Copy-Item -Path $SourceApk -Destination "$AppDir\build\web\app-release.apk" -Force

        $ApkSizeMB = [math]::Round(((Get-Item $DestApk).Length / 1MB), 2)
        Write-Host "============================================================" -ForegroundColor Cyan
        Write-Host " SUKSES! APK KHUSUS SEKOLAH BERHASIL DICETAK!               " -ForegroundColor Green
        Write-Host "============================================================" -ForegroundColor Cyan
        Write-Host "Lokasi File APK : $DestApk ($ApkSizeMB MB)" -ForegroundColor Yellow
        Write-Host "Link Unduh Web  : https://smk.wifiku.site/$TargetApkName" -ForegroundColor Cyan
        Write-Host "Link Standar    : https://smk.wifiku.site/smk-dw-kromengan.apk" -ForegroundColor Cyan
    } else {
        Write-Host "  -> Warning: File app-release.apk tidak ditemukan di build output." -ForegroundColor Red
    }
}
Pop-Location

Write-Host "============================================================" -ForegroundColor Cyan
Write-Host " PROSES SELESAI DENGAN SUKSES!                              " -ForegroundColor Green
Write-Host "============================================================" -ForegroundColor Cyan
