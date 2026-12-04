# 🗺️ PETA SISTEM LENGKAP (SYSTEM MAP & ARCHITECTURE)
# SIM-SMK SAS — SUPER APP SEKOLAH MENENGAH KEJURUAN TERPADU

Dokumen ini merupakan **Peta Arsitektur dan Peta Modul Komprehensif** untuk seluruh ekosistem aplikasi **SIM-SMK SAS**. Dokumen ini memetakan arsitektur teknologi, 30+ modul fungsional, matriks hak akses 32 peran, topologi jaringan, integrasi perangkat keras, dan alur pergerakan data secara end-to-end.

---

## 📑 DAFTAR ISI
1. [Peta Arsitektur Tingkat Tinggi (High-Level Architecture Map)](#1-peta-arsitektur-tingkat-tinggi-high-level-architecture-map)
2. [Peta Klaster & Modul Fungsional (Functional Cluster Map)](#2-peta-klaster--modul-fungsional-functional-cluster-map)
3. [Peta Rute Navigasi Aplikasi (Application Navigation & Routing Map)](#3-peta-rute-navigasi-aplikasi-application-navigation--routing-map)
4. [Peta Alur Data Operasional (Data Flow Diagrams)](#4-peta-alur-data-operasional-data-flow-diagrams)
5. [Peta Matriks Hak Akses 32 Peran (RBAC Access Matrix)](#5-peta-matriks-hak-akses-32-peran-rbac-access-matrix)
6. [Peta Integrasi Hardware & Ekosistem Fisik](#6-peta-integrasi-hardware--ekosistem-fisik)
7. [Peta Topologi Deployment & Infrastruktur Jaringan](#7-peta-topologi-deployment--infrastruktur-jaringan)

---

## 1. PETA ARSITEKTUR TINGKAT TINGGI (HIGH-LEVEL ARCHITECTURE MAP)

```mermaid
graph TB
    subgraph PRESENTATION_LAYER ["📱 1. PRESENTATION LAYER (Flutter Universal Multiplatform)"]
        UI_Mobile["📱 Android APK (Siswa, Guru, Ortu)"]
        UI_Desktop["💻 Windows Desktop EXE (TU, Kasir, Lab)"]
        UI_Web["🌐 Web PWA Portal (Browser Desktop & Laptop)"]
        
        StateEngine["⚡ State Engine: Riverpod 3.x + GoRouter 17.x"]
        DesignSys["🎨 Design System: Material 3 Adaptive + 3D Mascot Assets"]
        
        UI_Mobile --> StateEngine
        UI_Desktop --> StateEngine
        UI_Web --> StateEngine
        StateEngine --> DesignSys
    end

    subgraph NETWORK_GATEWAY ["🔒 2. API & SECURITY GATEWAY (Next.js 16 Engine)"]
        HTTPClient["Dio HTTP Client + Auth/Tenant Interceptor"]
        APIRoute["REST API Router (Port 3001)"]
        JWTAuth["JWT Authenticator + Refresh Token + RBAC (32 Roles)"]
        TenantGuard["Multi-Tenant Isolation Guard (Tenant ID Filter)"]
        
        StateEngine --> HTTPClient
        HTTPClient --> APIRoute
        APIRoute --> JWTAuth
        JWTAuth --> TenantGuard
    end

    subgraph BUSINESS_MODULES ["⚙️ 3. BUSINESS LOGIC & CORE MODULES"]
        Mod_Akademik["📚 Akademik, LMS & CBT Online"]
        Mod_Presensi["⏱️ Presensi GPS, Mapel & RFID"]
        Mod_Keuangan["💰 Keuangan, SPP & SAS Pay E-Wallet"]
        Mod_Kejuruan["🔧 Bengkel TSM, Prakerin & Lab"]
        Mod_Pelengkap["🏢 Perpustakaan, UKS, Satpam & Kantin"]
        Mod_Sistem["⚙️ WA Gateway, Hardware Hub & Backup"]
        
        TenantGuard --> Mod_Akademik
        TenantGuard --> Mod_Presensi
        TenantGuard --> Mod_Keuangan
        TenantGuard --> Mod_Kejuruan
        TenantGuard --> Mod_Pelengkap
        TenantGuard --> Mod_Sistem
    end

    subgraph DATA_PERSISTENCE ["🐘 4. DATA PERSISTENCE LAYER (Docker PostgreSQL 16)"]
        PrismaORM["Prisma ORM 6.x (Type-Safe Query Engine)"]
        PG_DB[("PostgreSQL 16 Database Cluster (Port 5435)")]
        LocalCache["Shared Preferences & IndexedDB Local Storage"]
        
        Mod_Akademik --> PrismaORM
        Mod_Presensi --> PrismaORM
        Mod_Keuangan --> PrismaORM
        Mod_Kejuruan --> PrismaORM
        Mod_Pelengkap --> PrismaORM
        Mod_Sistem --> PrismaORM
        PrismaORM --> PG_DB
        StateEngine -.-> LocalCache
    end

    subgraph EXTERNAL_INTEGRATIONS ["🔌 5. EXTERNAL SYSTEMS & HARDWARE ECOSYSTEM"]
        DapodikAPI["🏛️ Dapodik Kemdikbud (Web Service 2025.c)"]
        WAGateway["📲 WhatsApp Gateway (Waha / Fonnte / Baileys)"]
        RFIDHW["🏷️ USB / NFC Smart Card RFID Reader"]
        PrinterHW["🖨️ Thermal Printer POS 58mm/80mm"]
        CloudDrive["☁️ Google Drive Backup Cloud Sync"]
        
        Mod_Akademik <--> DapodikAPI
        Mod_Sistem <--> WAGateway
        Mod_Presensi <--> RFIDHW
        Mod_Keuangan <--> PrinterHW
        Mod_Sistem <--> CloudDrive
    end
```

---

## 2. PETA KLASTER & MODUL FUNGSIONAL (FUNCTIONAL CLUSTER MAP)

Ekosistem SIM-SMK SAS terdiri dari **6 Klaster Strategis** yang menaungi 35 modul terintegrasi, disempurnakan secara menyeluruh melalui eksekusi **Batch 1 s/d Batch 5**:

```
+----------------------------------------------------------------------------------------------------+
|                                    SIM-SMK SAS SUPER APP ECOSYSTEM                                 |
+----------------------------------------------------------------------------------------------------+
  │
  ├── 🏫 KLASTER 1: PONDASI, MASTER DATA & PERSURATAN
  │     ├── [01] Multi-Tenant Manager (Isolasi Database Antar-Sekolah: SMK SAS & SMK DW Kromengan)
  │     ├── [02] Master Data Terpadu (Siswa, GTK, Rombel, Mapel, Jadwal, 33 Roles Lengkap)
  │     ├── [03] Sinkronisasi Dapodik 2025.c (Tarik GTK, Siswa, Sarpras, Buku)
  │     ├── [04] KTU Persuratan (Buku Agenda Surat Masuk, Penomoran Surat Keluar Verbal Otomatis)
  │     ├── [05] Lembar Disposisi Elektronik Pimpinan Sekolah & Tanda Tangan QR Digital
  │     └── [06] Mesin Cetak Dokumen (50 Template Surat Resmi Ber-Barcode & TTD Digital)
  │
  ├── ⏱️ KLASTER 2: PRESENSI, KEHADIRAN & RFID SMART CARD
  │     ├── [07] Absensi Geofencing GPS (Radius Sekolah + Validasi Kamera Selfie)
  │     ├── [08] Presensi Per Mapel Guru (⚡ Tombol "Hadirkan Semua" + Jurnal Mengajar Harian)
  │     ├── [09] Scanner Kartu Pelajar RFID/NFC (Deteksi Gerbang Masuk & Pulang Otomatis)
  │     ├── [10] Rekapitulasi Presensi Eksekutif (Cetak Format Resmi Dinas Jawa Timur & Malang)
  │     └── [11] PPDB Vokasi Digital (⚡ Cetak Kartu Bukti Pendaftaran PDF + QR Verifikasi)
  │
  ├── 📖 KLASTER 3: AKADEMIK, E-LEARNING & EVALUASI
  │     ├── [12] LMS E-Learning (Modul Ajar Digital, Video, PDF, & Pengumpulan Tugas)
  │     ├── [13] Bank Soal & CBT Online Exam (Timer Realtime, Anti-Curang, Auto-Scoring)
  │     ├── [14] e-Rapor Kurikulum Merdeka (Titimangsa Rapor, Kunci Nilai, & Cetak A4 Kop/Cap/QR)
  │     ├── [15] Buku Induk & Leger Nilai Kolektif Rombel (Ekspor Format Excel .xlsx & PDF Legal)
  │     └── [16] Command Center Wali Kelas (Broadcast Pesan Cepat Rombel, Leger, & Rujukan BK)
  │
  ├── 💰 KLASTER 4: KEUANGAN, HASIL PANEN & CASHLESS
  │     ├── [17] Buku Kas Umum Bendahara (Pencatatan Kas BOS, Komite & Yayasan)
  │     ├── [18] Tagihan Tahunan Siswa (Skema Fleksibel Hasil Panen Kopi/Tebu)
  │     ├── [19] Notifikasi Tunggakan SPP Sekali Klik (📲 Tombol Hijau Kirim WA Wali Murid)
  │     ├── [20] DPS 5 Gelombang (Indent, Gel I, II, III, IV dengan Status Pelunasan)
  │     ├── [21] SAS Pay E-Wallet (⚡ Plafon Jajan Harian Siswa / Parental Control & QR Bayar)
  │     └── [22] Cetak Kwitansi & Struk Thermal Kasir Otomatis (58mm/80mm ESC/POS)
  │
  ├── 🔧 KLASTER 5: UNIT VOKASI KEJURUAN & MITRA INDUSTRI
  │     ├── [23] Bengkel TSM TEFA Unit Produksi (⚡ Cetak Struk AHASS Thermal & Riwayat Nopol)
  │     ├── [24] Prakerin / PKL BKK (⚡ Jurnal Harian Siswa + Foto Kamera Praktik & Geotag GPS)
  │     ├── [25] Laboratorium Komputer TKJ & Lab IPAS (Inventaris PC/Reagen & Jadwal Praktik)
  │     ├── [26] Perpustakaan Digital (⚡ Scanner Barcode Kamera HP/Tablet & Peminjaman Mandiri)
  │     ├── [27] Bursa Kerja Khusus (BKK) & Tracer Study Publik (Akses Pengisian Tanpa Login)
  │     └── [28] Marketplace SPW Sekolah (Katalog Produk Siswa Kreatif & Wirausaha Muda)
  │
  └── 🛡️ KLASTER 6: KESISWAAN, LAYANAN PENUNJANG & GO-LIVE
        ├── [29] BK Kedisiplinan & Konseling (⚡ Otomasi Surat Panggilan Orang Tua)
        ├── [30] Unit Kesehatan Sekolah (UKS, Rekam Medis & P3K Siswa)
        ├── [31] Kantin Sehat Digital (⚡ Mode Pedagang: Toggle Saklar "Stok Habis / Sold Out")
        ├── [32] Buku Tamu Satpam Digital & Log Patroli Keamanan Gerbang
        ├── [33] Transportasi Sekolah (Armada Bus, Rute, Sopir, & Live Trip)
        ├── [34] Helpdesk Sarpras & IT (⚡ Wajib Upload Foto Bukti Fisik Perbaikan Teknisi)
        ├── [35] Forum Chat & Pengumuman Broadcast Sekolah
        ├── [36] WhatsApp Gateway Service (Pustaka Template Dinamis Presensi, SPP & Nilai)
        ├── [37] Hardware Hub (Konfigurasi Scanner RFID & Mini Printer Thermal)
        └── [38] Backup & Restore Database (Snapshot SQL/GZ Terjadwal & Pemulihan Instan)
```

---

### 🚀 MATRIKS PENYEMPURNAAN IMPLEMENTASI (BATCH 1 S/D BATCH 5)

Sistem telah melalui peningkatan berkesinambungan dengan fitur-fitur baru berikut:

| Batch | Fokus Area | Modul & Fitur Baru yang Diimplementasikan |
|:---:|---|---|
| **Batch 1** | **Efisiensi Guru, Presensi & PPDB** | • Tombol **"Hadirkan Semua"** (1-klik 36 siswa hadir) & Jurnal Mengajar di `/absen-mapel`<br>• Cetak Kartu Bukti Pendaftaran PDF + QR Verifikasi Resmi di `/ppdb`<br>• Ekspor Rekapitulasi Presensi Standar Cabang Dinas Pendidikan di `/rekap-absensi` |
| **Batch 2** | **Otomasi WhatsApp & BK** | • Pustaka Template Pesan Dinamis (`{nama_siswa}`, `{waktu}`, `{nominal}`) di `/whatsapp-gateway`<br>• Tombol Cepat **"Ingatkan Tagihan SPP via WA"** di `/keuangan`<br>• Otomasi Pembuatan Surat Panggilan Orang Tua Berdasarkan Poin Pelanggaran di `/bk`<br>• Broadcast Pengumuman WhatsApp Serentak 1 Rombel di `/wali-kelas` |
| **Batch 3** | **Vokasi TEFA, PKL & SPW Siswa** | • Cetak Struk Servis Motor Thermal AHASS & Pencarian Riwayat Nopol di `/bengkel`<br>• Jurnal Harian PKL Siswa Berbasis Foto Kamera Praktik & Titik Geotagging GPS di `/prakerin`<br>• Formulir Publik Tracer Study BMW (Akses Langsung Tanpa Perlu Login Akun) di `/alumni`<br>• Pengajuan Produk Mandiri Sekolah Pencetak Wirausaha (SPW) di `/marketplace` |
| **Batch 4** | **Akademik, Kurikulum & e-Rapor** | • Pengaturan Periode Aktif vs Arsip, Titimangsa Rapor, & Fitur Kunci Nilai Pelajaran di `/rapor`<br>• Cetak e-Rapor Digital Kurikulum Merdeka Standar A4 Ber-Kop, Cap & QR TTD Resmi di `/rapor`<br>• Buku Induk & Leger Nilai Kolektif 1 Rombel dengan Ekspor Excel (.xlsx) & PDF Legal di `/rapor` |
| **Batch 5** | **Ekosistem Penunjang & Fasilitas** | • Mode Pedagang Kantin: Saklar Cepat Menu **"Tersedia / Habis (Sold Out)"** & Filter Gizi di `/kantin`<br>• Scanner Barcode Kamera HP/Tablet untuk Peminjaman & Pengembalian Buku di `/perpus`<br>• Form Upload Foto Bukti Fisik Perbaikan Sarpras Teknisi & Verifikasi Pimpinan di `/helpdesk`<br>• Plafon Jajan Harian Siswa (**Parental Control**) & Proteksi Otomatis Belanja Cashless di `/ewallet` |
| **Batch 6** | **Executive Leadership (MLS) & SMS Realtime** | • Dashboard Dinamis **MLS (Manajemen Leadership Sekolah)** dengan supervisi 128 program 4 Waka (Kurikulum, Kesiswaan, Sarpras, Humas)<br>• Dashboard Dinamis **SMS (Sistem Manajemen Sekolah Operasional)** terhubung ke PostgreSQL 16 via `/api/executive/dashboard`<br>• Riverpod State Engine dengan Pull-to-Refresh & Graceful Offline Fallback di `/dashboard` |

---

## 3. PETA RUTE NAVIGASI APLIKASI (APPLICATION NAVIGATION & ROUTING MAP)

Seluruh navigasi dikendalikan oleh deklaratif router **GoRouter** ([`app_router.dart`](file:///f:/PROJEK%20APLIKASI/APLIKASI%20SEKOLAH%20SMK%20SAS/mobile_app/lib/core/router/app_router.dart)):

```mermaid
graph LR
    Start([🚀 Mulai Aplikasi]) --> SelectSchool["/select-school (Pilih Tenant Sekolah)"]
    SelectSchool --> Login["/login (Login Multi-Peran)"]
    
    Login --> DashboardShell{"/dashboard (Dashboard Shell Sesuai Role)"}
    
    subgraph SUB_ROUTES ["NAVIGASI MODUL TERPADU"]
        DashboardShell --> R_Master["/master-data"]
        DashboardShell --> R_Dapodik["/dapodik-sync"]
        DashboardShell --> R_AbsenGps["/absen-gps"]
        DashboardShell --> R_AbsenMapel["/absen-mapel"]
        DashboardShell --> R_Rfid["/rfid-scan"]
        DashboardShell --> R_Rekap["/rekap-absensi"]
        DashboardShell --> R_Lms["/lms"]
        DashboardShell --> R_Cbt["/cbt-exam"]
        DashboardShell --> R_Rapor["/rapor"]
        DashboardShell --> R_Surat["/cetak-surat"]
        DashboardShell --> R_Keuangan["/keuangan"]
        DashboardShell --> R_Ktu["/ktu"]
        DashboardShell --> R_Ewallet["/ewallet"]
        DashboardShell --> R_Bk["/bk"]
        DashboardShell --> R_Bengkel["/bengkel"]
        DashboardShell --> R_Perpus["/perpus"]
        DashboardShell --> R_Prakerin["/prakerin"]
        DashboardShell --> R_Uks["/uks"]
        DashboardShell --> R_Satpam["/satpam"]
        DashboardShell --> R_Kantin["/kantin"]
        DashboardShell --> R_Lab["/lab"]
        DashboardShell --> R_WaliKelas["/wali-kelas"]
        DashboardShell --> R_Alumni["/alumni"]
        DashboardShell --> R_Transport["/transportasi"]
        DashboardShell --> R_Marketplace["/marketplace"]
        DashboardShell --> R_Helpdesk["/helpdesk"]
        DashboardShell --> R_Chat["/chat"]
        DashboardShell --> R_Notif["/notifications"]
        
        %% Modul Go-Live & Settings
        DashboardShell --> R_ServerConfig["/server-config"]
        DashboardShell --> R_WAGateway["/whatsapp-gateway"]
        DashboardShell --> R_HardwareHub["/hardware-hub"]
        DashboardShell --> R_BackupRestore["/backup-restore"]
    end
```

---

## 4. PETA ALUR DATA OPERASIONAL (DATA FLOW DIAGRAMS)

### A. Alur Absensi Siswa -> WhatsApp Otomatis ke Orang Tua
```mermaid
sequenceDiagram
    autonumber
    actor Siswa as 🎒 Siswa SMK
    participant RFID as 🏷️ Scanner RFID
    participant App as 📱 Mobile / Web App
    participant Backend as ⚡ Backend Next.js
    participant DB as 🐘 PostgreSQL
    participant WA as 📲 WhatsApp Gateway
    actor Ortu as 👨‍👩‍👧 Wali Murid

    Siswa->>RFID: Tempelkan Smart ID Card
    RFID->>App: Kirim Data UID Kartu (13.56MHz/NFC)
    App->>Backend: POST /api/rfid/tap {uid, lokasi: "GERBANG_UTAMA"}
    Backend->>DB: Validasi Siswa & Simpan Record Kehadiran
    DB-->>Backend: Data Siswa (Nama, Kelas, No HP Ortu, Status: Tepat Waktu)
    Backend-->>App: Status Berhasil (Lampu Hijau & Suara Beep)
    Backend->>WA: POST /api/whatsapp/send (Format Template Absen)
    WA->>Ortu: Notifikasi WA ("Ananda Rizky telah hadir di sekolah pkl 06.45 WIB")
```

### B. Alur Pembayaran Keuangan -> Kwitansi Digital & Cetak Thermal
```mermaid
sequenceDiagram
    autonumber
    actor Wali as 👨‍🌾 Wali Murid (Petani Kopi/Tebu)
    actor Bendahara as 👩‍💼 Bendahara Sekolah
    participant App as 💻 Komputer Loket TU
    participant Backend as ⚡ Backend Next.js
    participant DB as 🐘 PostgreSQL
    participant Printer as 🖨️ Printer Thermal POS
    participant WA as 📲 WhatsApp Gateway

    Wali->>Bendahara: Menyerahkan Setoran Cicilan Hasil Panen
    Bendahara->>App: Input Nominal Bayar di Menu Keuangan
    App->>Backend: POST /api/keuangan/transaksi
    Backend->>DB: Catat Buku Kas & Kurangi Saldo Tagihan Tahunan Siswa
    DB-->>Backend: Terbitkan Nomor Kwitansi Resmi (KW-2026-XXXX)
    Backend-->>App: Transaksi Sah & Saldo Terkini
    App->>Printer: Cetak Kwitansi Kertas 58mm/80mm (ESC/POS)
    Backend->>WA: Kirim Bukti Pembayaran Digital via WhatsApp ke No HP Wali
```

### C. Alur Sinkronisasi Web Service Dapodik 2025.c
```mermaid
sequenceDiagram
    autonumber
    actor Admin as 👨‍💻 Operator Dapodik
    participant App as 💻 Menu Dapodik Sync
    participant Backend as ⚡ Backend Connector
    participant Dapodik as 🏛️ Server Dapodik (Port 5774)
    participant DB as 🐘 PostgreSQL SIM-SMK

    Admin->>App: Klik "Mulai Sinkronisasi Dapodik"
    App->>Backend: POST /api/dapodik/sync {action: "FULL_SYNC"}
    Backend->>Dapodik: GET Web Service Token & Request Data Entitas
    Dapodik-->>Backend: JSON Master (Siswa, GTK, Rombel, Sarpras, Buku)
    Backend->>DB: UPSERT (Update or Insert) ke Tabel Master Database
    DB-->>Backend: 100% Selaras (0 Konflik)
    Backend-->>App: Ringkasan Sinkronisasi Berhasil (Badge Hijau)
```

---

## 5. PETA MATRIKS HAK AKSES 32 PERAN (RBAC ACCESS MATRIX)

Sistem menerapkan **Role-Based Access Control (RBAC)** ketat untuk memastikan integritas dan kerahasiaan data sekolah:

| Kategori Peran | Nama Peran (Role Code) | Hak Akses Utama | Modul yang Dibuka |
|---|---|---|---|
| **Eksekutif & Pimpinan** | `SUPERADMIN`, `KEPALA_SEKOLAH`, `WAKIL_KEPSEK_KURIKULUM`, `WAKIL_KEPSEK_KESISWAAN`, `WAKIL_KEPSEK_SARPRAS`, `WAKIL_KEPSEK_HUMAS` | Akses Global, Supervisi, Laporan Eksekutif, Disposisi Surat, Persetujuan Anggaran | Dashboard Eksekutif, Rapor, Master Data, KTU Disposisi, Laporan Finansial |
| **Pendidik (Guru)** | `GURU_MAPEL`, `WALI_KELAS`, `GURU_BK`, `GURU_PIKET`, `KOORDINATOR_EKSTRAKURIKULER` | KBM, Presensi Mapel, Nilai Kurikulum Merdeka, Buku Kasus BK, Leger Nilai | Presensi Mapel, LMS E-Learning, CBT Ujian, e-Rapor, BK Konseling, Leger Rombel |
| **Administrasi & Staf** | `ADMIN_SEKOLAH`, `KEPALA_TU`, `STAF_TU`, `BENDAHARA_BOS`, `BENDAHARA_KOMITE`, `OPERATOR_DAPODIK` | Manajemen Akun, Agenda Persuratan, Buku Kas Umum, Sinkronisasi Dapodik, Tagihan Panen & DPS | Master Data, Dapodik Sync, KTU Persuratan, Keuangan, Cetak Surat, Backup Data |
| **Unit Vokasi & Fasilitas** | `KEPALA_BENGKEL`, `INSTRUKTUR_BENGKEL`, `KEPALA_LAB`, `TEKNISI_LAB`, `KEPALA_PERPUSTAKAAN`, `STAF_PERPUSTAKAAN`, `KOORDINATOR_BKK`, `PEMBIMBING_PRAKERIN` | Inventaris Alat & Suku Cadang, SPK Servis, Jadwal Lab, Sirkulasi Buku RFID, Penempatan DUDI | Bengkel TSM TEFA, Lab TKJ/IPAS, Perpustakaan, BKK Alumni, Jurnal PKL Prakerin |
| **Layanan & Keamanan** | `PETUGAS_UKS`, `PENGELOLA_KANTIN`, `KOMANDAN_SATPAM`, `PETUGAS_SATPAM`, `SOPIR_SEKOLAH` | Buku Tamu Digital, Rekam Medis UKS, Kasir Kantin SAS Pay, Armada Transportasi | Satpam Gerbang, UKS, Kantin Sehat, Transportasi, Scanner RFID |
| **Peserta Didik & Wali** | `SISWA`, `WALI_MURID`, `ALUMNI`, `MITRA_DUDI` | Jadwal Belajar, Ujian Online, Pantauan Absensi, Kartu SAS Pay, Pelunasan Tagihan, Loker BKK | Dashboard Siswa/Ortu, LMS, CBT, e-Rapor, E-Wallet, Tracer Alumni |

---

## 6. PETA INTEGRASI HARDWARE & EKOSISTEM FISIK

SIM-SMK SAS dirancang khusus untuk berinteraksi langsung dengan peralatan fisik di lingkungan sekolah:

```
[ KAMPUS SMK SAS ]
   │
   ├── 🚧 POS SATPAM / GERBANG UTAMA
   │     ├── Hardware: USB Keyboard Wedge RFID Reader (13.56MHz Mifare)
   │     ├── Perangkat Host: PC All-in-One / Laptop Satpam
   │     └── Fungsi: Tap Masuk/Pulang Siswa & Guru -> Auto-WA ke Orang Tua
   │
   ├── 💳 KANTIN SEHAT & KOPERASI SISWA
   │     ├── Hardware: NFC Reader / Barcode Scanner + Mini Thermal Printer 58mm
   │     ├── Perangkat Host: Tablet Android Kasir Kantin
   │     └── Fungsi: Pembayaran Contactless SAS Pay E-Wallet + Cetak Struk
   │
   ├── 🏢 LOKET TATA USAHA & BENDAHARA
   │     ├── Hardware: Desktop Thermal Printer POS 80mm USB / Ethernet LAN
   │     ├── Perangkat Host: PC Desktop Bagian Keuangan
   │     └── Fungsi: Cetak Bukti Pembayaran SPP/DPS Resmi & Slip Setoran Panen
   │
   ├── 🏍️ BENGKEL TEFA OTOMOTIF (TSM)
   │     ├── Hardware: Barcode / QR Scanner Suku Cadang + Printer SPK
   │     ├── Perangkat Host: PC Bengkel Servis
   │     └── Fungsi: Pencatatan No Rangka Motor, Part Digunakan & SPK Mekanik
   │
   └── 📚 PERPUSTAKAAN DIGITAL
         ├── Hardware: RFID Reader Sirkulasi Buku
         ├── Perangkat Host: PC Layanan Sirkulasi Perpus
         └── Fungsi: Peminjaman & Pengembalian Buku Mandiri Cepat (0.5 Detik)
```

---

## 7. PETA TOPOLOGI DEPLOYMENT & INFRASTRUKTUR JARINGAN

### Arsitektur Jaringan Sekolah (Local Area Network & Internet):

```
                                  🌐 INTERNET PUBLIC
                                          │
                  ┌───────────────────────┴───────────────────────┐
                  ▼                                               ▼
         [ 📲 HP Orang Tua ]                              [ ☁️ Google Drive ]
        (Notifikasi WhatsApp)                           (Auto-Backup Snapshot)
                  │
                  ▼
         [ 🛡️ Router / Firewall Sekolah (MikroTik) ]
                  │
                  ├── 📡 WiFi Guru & Siswa (Subnet: 192.168.10.0/24)
                  │     └── Akses Absen GPS & LMS E-Learning
                  │
                  └── 🔌 LAN Kabel Kantor & Server (Subnet: 192.168.1.0/24)
                        │
                        ▼
                 [ 🖥️ SERVER UTAMA SEKOLAH (DOCKER HOST) ]
                        │
                        ├── Container 1: `smksas_backend` (Port 3001)
                        │     ├── REST API Service (Next.js 16)
                        │     ├── WebSocket Server (Chat & Presensi Live)
                        │     └── WhatsApp Connector Daemon
                        │
                        ├── Container 2: `smksas_postgres` (Port 5435)
                        │     └── Database Engine PostgreSQL 16 Multi-Tenant
                        │
                        └── Web Static Hosting: `mobile_app/build/web` (Port 3300)
                              └── Portal Web Sekolah SIM-SMK SAS
```

---

## 8. SPESIFIKASI MINIMAL PERANGKAT (SYSTEM REQUIREMENTS)

### A. Server Sekolah (Pusat Data):
* **Sistem Operasi**: Windows 10/11 Pro 64-bit, Ubuntu Server 22.04 LTS, atau Debian 12.
* **Prosesor**: Intel Core i3 Generasi 8 ke atas / AMD Ryzen 3 (Minimal 4 Core).
* **RAM**: Minimal 8 GB DDR4 (Direkomendasikan 16 GB).
* **Penyimpanan**: 120 GB SSD (NVMe direkomendasikan untuk kecepatan query database).
* **Kebutuhan Software**: Docker Desktop / Docker Engine & Docker Compose.

### B. Komputer Klien (Ruang TU, Lab, Perpustakaan, Kasir):
* **Sistem Operasi**: Windows 7/8/10/11 atau Linux/MacOS.
* **RAM**: Minimal 2 GB (Aplikasi Desktop sangat ringan karena di-build native menggunakan Flutter Engine).
* **Browser**: Google Chrome versi 100+, Microsoft Edge, atau Mozilla Firefox.

### C. Gawai Pintar (Siswa, Guru, Orang Tua):
* **Smartphone**: Android versi 8.0 (Oreo) ke atas atau iOS 13+.
* **Fitur Tambahan**: Kamera (untuk selfie presensi & QR scanner) dan GPS (untuk geofencing kehadiran).

---

## 9. REFERENSI FILE IMPLEMENTASI UTAMA

Bagi tim pengembang dan administrator teknis, berikut adalah berkas-berkas utama implementasi:

* **Pondasi Multiplatform & Routing**: [`mobile_app/lib/core/router/app_router.dart`](file:///f:/PROJEK%20APLIKASI/APLIKASI%20SEKOLAH%20SMK%20SAS/mobile_app/lib/core/router/app_router.dart)
* **Design System & Theme**: [`mobile_app/lib/core/theme/app_theme.dart`](file:///f:/PROJEK%20APLIKASI/APLIKASI%20SEKOLAH%20SMK%20SAS/mobile_app/lib/core/theme/app_theme.dart) & [`app_colors.dart`](file:///f:/PROJEK%20APLIKASI/APLIKASI%20SEKOLAH%20SMK%20SAS/mobile_app/lib/core/theme/app_colors.dart)
* **Katalog Modul Dashboard**: [`mobile_app/lib/features/dashboard/screens/dashboard_shell.dart`](file:///f:/PROJEK%20APLIKASI/APLIKASI%20SEKOLAH%20SMK%20SAS/mobile_app/lib/features/dashboard/screens/dashboard_shell.dart)
* **WhatsApp Gateway Service**: [`mobile_app/lib/features/settings/services/whatsapp_service.dart`](file:///f:/PROJEK%20APLIKASI/APLIKASI%20SEKOLAH%20SMK%20SAS/mobile_app/lib/features/settings/services/whatsapp_service.dart)
* **Hardware Hub Screen**: [`mobile_app/lib/features/settings/screens/hardware_hub_screen.dart`](file:///f:/PROJEK%20APLIKASI/APLIKASI%20SEKOLAH%20SMK%20SAS/mobile_app/lib/features/settings/screens/hardware_hub_screen.dart)
* **Backup & Restore Screen**: [`mobile_app/lib/features/settings/screens/backup_restore_screen.dart`](file:///f:/PROJEK%20APLIKASI/APLIKASI%20SEKOLAH%20SMK%20SAS/mobile_app/lib/features/settings/screens/backup_restore_screen.dart)
* **Docker Compose Config**: [`docker-compose.yml`](file:///f:/PROJEK%20APLIKASI/APLIKASI%20SEKOLAH%20SMK%20SAS/docker-compose.yml)
* **Buku Panduan Go-Live**: [`PANDUAN_GO_LIVE_SMK_SAS.md`](file:///f:/PROJEK%20APLIKASI/APLIKASI%20SEKOLAH%20SMK%20SAS/PANDUAN_GO_LIVE_SMK_SAS.md)

---
*SIM-SMK SAS — Sistem Informasi Manajemen Sekolah Kejuruan Terintegrasi Generasi Baru.*
