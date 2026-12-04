# 🏫 PANDUAN LENGKAP PENERAPAN RIIL & GO-LIVE
# SIM-SMK SAS (SISTEM INFORMASI MANAJEMEN SEKOLAH MENENGAH KEJURUAN)

Selamat! Seluruh sistem aplikasi sekolah terpadu **SIM-SMK SAS Super App** telah siap digunakan secara riil dan operasional di sekolah. Dokumen ini adalah panduan teknis dan operasional resmi bagi Tim IT, Tenaga Administrasi (TU), Pimpinan Sekolah, Guru, Siswa, dan Wali Murid.

> [!TIP]
> 🗺️ **Peta Sistem Lengkap (System Map)**: Untuk visualisasi arsitektur menyeluruh, diagram alur data, daftar 30+ modul, dan matriks hak akses 32 peran, silakan buka: [**`SISTEM_MAP_LENGKAP_SMK_SAS.md`**](file:///f:/PROJEK%20APLIKASI/APLIKASI%20SEKOLAH%20SMK%20SAS/SISTEM_MAP_LENGKAP_SMK_SAS.md).

---

## 📑 DAFTAR ISI
1. [Arsitektur & Spesifikasi Sistem](#1-arsitektur--spesifikasi-sistem)
2. [Layanan Backend & Database Server (Docker)](#2-layanan-backend--database-server-docker)
3. [Daftar Akun & Hak Akses Peran Sekolah (32 Roles)](#3-daftar-akun--hak-akses-peran-sekolah-32-roles)
4. [Petunjuk WhatsApp Gateway & Notifikasi Otomatis](#4-petunjuk-whatsapp-gateway--notifikasi-otomatis)
5. [Integrasi Hardware Hub: Scanner RFID & Printer Kasir](#5-integrasi-hardware-hub-scanner-rfid--printer-kasir)
6. [Modul Backup & Pemulihan Data (Disaster Recovery)](#6-modul-backup--pemulihan-data-disaster-recovery)
7. [Distribusi Aplikasi Multiplatform (Android APK, Windows, Web)](#7-distribusi-aplikasi-multiplatform-android-apk-windows-web)
8. [Standar Operasional Prosedur (SOP) Harian](#8-standar-operasional-prosedur-sop-harian)

---

## 1. ARSITEKTUR & SPESIFIKASI SISTEM

```mermaid
graph TD
    Client1[📱 Android APK Siswa / Guru] --> Gateway[API Gateway / Router]
    Client2[💻 Windows Desktop App TU / Kepsek] --> Gateway
    Client3[🌐 Web Portal PWA] --> Gateway

    Gateway --> Backend[⚡ Backend Engine Next.js 16 - Port 3001]
    Backend --> DB[(🐘 PostgreSQL 16 Multi-Tenant - Port 5435)]
    Backend --> WA[📲 WhatsApp Gateway Service]
    Backend --> Dapodik[🏛️ Dapodik Web Service Connector]

    Hardware1[🏷️ Scanner RFID USB / NFC] --> Client1
    Hardware2[🖨️ Printer Thermal Kasir Bluetooth / USB] --> Client2
```

- **Frontend Framework**: Flutter 3.x Universal Multiplatform (Material 3 Adaptive UI).
- **Backend API**: Next.js 16 (App Router), TypeScript, Prisma ORM 6.x.
- **Database Engine**: PostgreSQL 16 Alpine Multi-Tenant dengan Row-Level / Tenant Isolation.
- **Containerization**: Docker Compose (`smksas_backend` & `smksas_postgres`).

---

## 2. LAYANAN BACKEND & DATABASE SERVER (DOCKER)

Server backend dan database telah dikonfigurasi dan berjalan pada Docker:

### Cara Menjalankan Server:
Buka PowerShell atau Terminal di direktori root aplikasi:
```bash
# Menjalankan seluruh container di background
docker-compose up -d

# Memeriksa status kesehatan container
docker ps

# Melihat log aktivitas backend real-time
docker-compose logs -f smksas_backend
```

### Port Jaringan yang Digunakan:
- **Web Portal & API Gateway (Nginx)**: `http://localhost:3300` (Terhubung ke Cloudflare Tunnel `smk.wifiku.site`)
- **Backend API Engine (Next.js 16)**: `http://localhost:3001` (Mapping dari internal container port 3000)
- **Database PostgreSQL**: `localhost:5435` (User: `postgres`, Database: `sim_smk_sas`)

### Uji Kesehatan API (Health Check):
Buka browser atau jalankan perintah:
```bash
# Uji langsung melalui gateway Nginx lokal:
curl http://localhost:3300/api/health

# Uji melalui domain Cloudflare publik:
curl https://smk.wifiku.site/api/health
```
**Respon Normal:**
```json
{
  "status": "ONLINE",
  "app": "SIM-SMK SAS Backend API Engine",
  "version": "1.0.0-PROD",
  "database": {
    "status": "CONNECTED",
    "engine": "PostgreSQL 16 Multi-Tenant"
  },
  "latencyMs": 0
}
```

---

## 3. DAFTAR AKUN & HAK AKSES PERAN SEKOLAH (32 ROLES)

Sistem telah diinisialisasi (*seeded*) dengan akun default untuk seluruh peran operasional. Semua akun menggunakan password default: **`password123`**.

| No | Peran / Jabatan | Username | Akses Utama |
|---|---|---|---|
| 1 | **Super Admin (Yayasan / Pusat)** | `superadmin` | Manajemen Tenant Sekolah, Lisensi, Master Database |
| 2 | **Admin Sekolah (IT Admin)** | `admin.sas` | Pengaturan Sekolah, Kelola Pengguna & Hak Akses, Backup Data |
| 3 | **Kepala Sekolah** | `kepsek.sas` | Dashboard Eksekutif, Monitoring Kehadiran, Disposisi Surat, Rapor |
| 4 | **Guru Mata Pelajaran** | `guru.sas` | Presensi Mapel, LMS E-Learning, Bank Soal & CBT Online, e-Rapor |
| 5 | **Wali Kelas** | `walikelas.sas` | Pusat Komando Rombel, Leger Nilai, Catatan Rapor, Rujukan BK |
| 6 | **Bendahara / Staf Keuangan** | `bendahara.sas` | Buku Kas Umum, Tagihan Tahunan Hasil Panen, DPS 5 Gelombang, Kwitansi |
| 7 | **Kepala Tata Usaha (KTU)** | `ktu.sas` | Agenda Surat Masuk/Keluar, Penomoran Surat Verbal, Disposisi |
| 8 | **Guru Bimbingan Konseling (BK)** | `bk.sas` | Poin Pelanggaran Kedisiplinan, Buku Kasus Konseling Rahasia |
| 9 | **Siswa SMK** | `siswa.sas` | Jadwal, LMS, Ujian CBT, Rapor, SAS Pay E-Wallet, Jurnal PKL |
| 10 | **Orang Tua / Wali Murid** | `ortu.sas` | Pantauan Absensi Gerbang, Status Tagihan Sekolah, Nilai e-Rapor |
| 11 | **Satpam / Keamanan Gerbang** | `satpam.sas` | Tap RFID Gerbang Datang/Pulang, Buku Tamu Digital, Log Patroli |
| 12 | **Petugas Perpustakaan** | `perpus.sas` | Sirkulasi Peminjaman RFID, Katalog Buku Dapodik Sarpras |
| 13 | **Instruktur Bengkel TSM (TEFA)** | `bengkel.sas` | Surat Perintah Kerja (SPK) Servis Motor, Stok Suku Cadang |
| 14 | **Koordinator Prakerin (BKK / PKL)**| `prakerin.sas` | Penempatan DUDI, Verifikasi Jurnal PKL Siswa, Penilaian Mitra |
| 15 | **Petugas UKS** | `uks.sas` | Rekam Medis Siswa Sakit, Inventaris Obat P3K, Surat Izin Pulang |
| 16 | **Kasir Kantin Sehat** | `kantin.sas` | Kasir SAS Pay Cashless, Menu Gizi, Pre-Order Makanan |

---

## 4. PETUNJUK WHATSAPP GATEWAY & NOTIFIKASI OTOMATIS

Sistem dilengkapi gateway notifikasi instan langsung ke nomor WhatsApp orang tua siswa:

### Cara Konfigurasi:
1. Masuk ke aplikasi sebagai **Admin Sekolah** (`admin.sas`).
2. Buka menu **Pengaturan** -> **WhatsApp Gateway** (`/whatsapp-gateway`).
3. Pilih Provider WhatsApp:
   - **Waha (WhatsApp HTTP API)** (Gratis & Self-hosted via Docker).
   - **Fonnte** (SaaS Cloud Resmi Indonesia).
   - **Baileys Library Engine**.
4. Masukkan **API Token** atau **URL Server Gateway**.
5. Aktifkan saklar notifikasi yang diinginkan:
   - ✅ **Notifikasi Absensi Gerbang**: Orang tua menerima pesan real-time saat siswa tap kartu RFID datang atau pulang.
   - ✅ **Kwitansi Pembayaran Keuangan**: Orang tua menerima bukti bayar digital saat melunasi cicilan SPP / DPS.
   - ✅ **Surat Konseling & Pelanggaran BK**: Orang tua menerima pemberitahuan otomatis jika siswa melanggar aturan atau dipanggil konseling.
6. Uji coba dengan form *Test Send Message* untuk memastikan pesan terkirim.

---

## 5. INTEGRASI HARDWARE HUB: SCANNER RFID & PRINTER KASIR

Menu **Hardware Hub** (`/hardware-hub`) memungkinkan integrasi perangkat keras langsung dengan aplikasi:

### A. Scanner Kartu RFID / Smart ID Card
- **Tipe Perangkat**: USB Keyboard Wedge Reader (Frekuensi 13.56MHz Mifare atau 125kHz EM-Marine) atau Tap NFC pada HP Android.
- **Cara Penggunaan**:
  - Colokkan kabel USB scanner ke laptop/PC pos satpam.
  - Masuk ke menu **Scanner RFID** (`/rfid-scan`).
  - Tempelkan kartu siswa ke scanner -> Sistem otomatis mendeteksi nomor UID, menampilkan foto siswa, memverifikasi status jam masuk, dan mengirim notifikasi WhatsApp ke orang tua secara instan.

### B. Printer Struk Kasir Thermal
- **Tipe Perangkat**: Thermal Printer 58mm atau 80mm (Koneksi Bluetooth, USB, atau Ethernet LAN seperti POS-58, Panda, Iware, Epson).
- **Cara Penggunaan**:
  - Nyalakan Bluetooth printer.
  - Masuk menu **Hardware Hub** -> Klik **Scan Perangkat Bluetooth** -> Pilih nama printer.
  - Klik tombol **Test Print Struk** untuk menguji cetakan logo sekolah, teks, dan barcode.
  - Aktifkan fitur *Cetak Otomatis Struk Pembayaran Bendahara* untuk pencetakan kwitansi langsung begitu kasir menyimpan transaksi.

---

## 6. MODUL BACKUP & PEMULIHAN DATA (DISASTER RECOVERY)

Keamanan data sekolah terjamin melalui modul **Backup & Restore** (`/backup-restore`):

1. **Snapshot Manual**:
   - Klik tombol **"Buat Backup Database Sekarang"**.
   - Sistem akan mengompres seluruh data (akademik, keuangan, presensi, pengguna) menjadi file arsip snapshot `.sql` / `.json` yang siap diunduh dan disimpan di harddisk eksternal.
2. **Auto-Backup Harian**:
   - Sistem dikonfigurasi untuk mengeksekusi pencadangan otomatis setiap malam pukul **23:59 WIB**.
3. **Sinkronisasi Cloud**:
   - Tersedia saklar integrasi Google Drive Sekolah untuk pencadangan otomatis multi-lokasi.
4. **Pemulihan Data (Restore)**:
   - Jika server mengalami kendala perangkat keras, unggah file snapshot cadangan dan masukkan PIN keamanan untuk memulihkan seluruh basis data dalam hitungan detik.

---

## 7. DISTRIBUSI APLIKASI MULTIPLATFORM (ANDROID APK, WINDOWS, WEB)

### A. Build APK Android (Untuk HP Siswa, Guru, & Orang Tua)
Jalankan perintah berikut di folder `mobile_app`:
```bash
cd mobile_app

# 1. Build Universal APK (Cocok untuk disebarkan via Google Drive / WhatsApp sekolah)
flutter build apk --release

# Lokasi file hasil build:
# mobile_app/build/app/outputs/flutter-apk/app-release.apk

# 2. Build Split Per-ABI (Ukuran file lebih kecil, ~25MB per arsitektur)
flutter build apk --split-per-abi
```

### B. Build Windows Desktop (Untuk PC Tata Usaha, Kasir, & Lab Komputer)
```bash
cd mobile_app
flutter build windows --release

# Lokasi folder aplikasi desktop:
# mobile_app/build/windows/x64/runner/Release/
```
*Tip*: Anda dapat membuat shortcut `mobile_app.exe` (yang bertitel **SIM-SMK SAS Super App**) langsung di Desktop PC TU/Keuangan.

### C. Web Portal Sekolah (Untuk Diakses Melalui Browser)
Build web telah siap di folder `mobile_app/build/web` dan dapat di-host menggunakan Nginx atau web server lokal:
```bash
# Menjalankan portal web di jaringan lokal sekolah (LAN):
cd mobile_app/build/web
python -m http.server 3300 --bind 0.0.0.0
```
Seluruh komputer dan HP di jaringan WiFi sekolah kini dapat mengakses portal pada alamat IP server (misalnya: `http://192.168.1.100:3300`).

---

## 8. STANDAR OPERASIONAL PROSEDUR (SOP) HARIAN

### Pukul 06.30 - 07.30 WIB: Gerbang & Presensi Pagi
1. Petugas Satpam membuka aplikasi di pos gerbang pada menu **Scanner RFID**.
2. Siswa menempelkan Smart ID Card ke scanner.
3. Lampu hijau menyala, data kehadiran tercatat di server, dan WhatsApp konfirmasi masuk terkirim ke wali murid.

### Pukul 07.30 - 15.30 WIB: KBM & Administrasi
1. **Guru**: Membuka menu **Presensi Mapel**, mencatat agenda materi, dan memberikan penugasan e-learning.
2. **Bendahara**: Membuka menu **Keuangan**, menerima setoran hasil panen kopi/tebu atau angsuran DPS, mencetak kwitansi thermal.
3. **Bengkel TSM**: Mencatat nomor rangka sepeda motor servis dan suku cadang yang digunakan di TEFA Unit Produksi.
4. **Perpustakaan**: Melayani peminjaman buku menggunakan scanner barcode/RFID.

### Pukul 15.30 - 17.00 WIB: Kepulangan & Monitoring
1. Siswa tap kartu kepulangan di gerbang sekolah.
2. **Kepala Sekolah**: Memeriksa ringkasan dashboard eksekutif kehadiran harian dan mendisposisi surat masuk.
3. **Sistem**: Menjalankan snapshot cadangan otomatis pada pukul 23:59 WIB.

---
*SIM-SMK SAS Super App — Solusi Manajemen Sekolah Kejuruan Modern, Terpadu, dan Handal.*
