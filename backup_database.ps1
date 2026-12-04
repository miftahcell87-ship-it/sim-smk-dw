# ============================================================
# SIM-SMK SAS - SKRIP BACKUP DATABASE MANUAL & TERJADWAL
# SMKS Dharma Wanita Kromengan
# ============================================================

$ErrorActionPreference = "Stop"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$BackupDir = Join-Path $ScriptDir "backups"

if (-not (Test-Path $BackupDir)) {
    New-Item -ItemType Directory -Path $BackupDir | Out-Null
    Write-Host "[OK] Membuat direktori backup: $BackupDir" -ForegroundColor Green
}

$Timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$BackupFileName = "sim_smk_sas_manual_$Timestamp.sql"
$BackupFilePath = Join-Path $BackupDir $BackupFileName

Write-Host "=================================================" -ForegroundColor Cyan
Write-Host "  SIM-SMK SAS - BACKUP DATABASE POSTGRESQL 16" -ForegroundColor Cyan
Write-Host "=================================================" -ForegroundColor Cyan
Write-Host "Waktu Backup: $(Get-Date -Format 'dd-MM-yyyy HH:mm:ss')"
Write-Host "Database    : sim_smk_sas"
Write-Host "Target File : $BackupFileName"

try {
    # Eksekusi pg_dump langsung dari container smksas_postgres
    docker exec -i smksas_postgres pg_dump -U postgres sim_smk_sas > "$BackupFilePath"

    if (Test-Path "$BackupFilePath") {
        $FileSize = (Get-Item "$BackupFilePath").Length
        $FileSizeKB = [math]::Round($FileSize / 1KB, 2)
        Write-Host "[SUKSES] Backup database berhasil dibuat!" -ForegroundColor Green
        Write-Host "Lokasi  : $BackupFilePath" -ForegroundColor Green
        Write-Host "Ukuran  : $FileSizeKB KB" -ForegroundColor Green
    } else {
        Write-Host "[GAGAL] File backup tidak ditemukan setelah dump." -ForegroundColor Red
        exit 1
    }
} catch {
    Write-Host "[ERROR] Terjadi kesalahan saat melakukan backup: $_" -ForegroundColor Red
    exit 1
}

Write-Host "=================================================" -ForegroundColor Cyan
