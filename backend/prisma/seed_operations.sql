-- SEED DATA OPERASIONAL SEKOLAH SMK SAS
-- Tenant ID: e2f6be67-b0ca-46ab-9816-9a57281ed238

-- 1. KANTIN
INSERT INTO kantin (id, "tenantId", nama, pemilik, "isActive", "createdAt")
VALUES
('kantin-01', 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'Kantin Bu Siti SAS (Nasi & Lauk Pauk)', 'Ibu Siti Khodijah', true, NOW()),
('kantin-02', 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'Pojok Sehat & Vokasi SAS (Jus & Buah)', 'Pak Rudianto', true, NOW()),
('kantin-03', 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'TEFA Bakery & Pastry SMK SAS', 'Teaching Factory Tata Boga', true, NOW())
ON CONFLICT (id) DO NOTHING;

-- 2. KANTIN MENU
INSERT INTO kantin_menu (id, "kantinId", nama, kategori, harga, stok, foto, "isAvailable", kalori, "createdAt", "updatedAt")
VALUES
('menu-01', 'kantin-01', 'Nasi Soto Ayam Kampung + Telur', 'Makanan Utama', 12000, 25, 'https://images.unsplash.com/photo-1572656631137-7935297eff55?auto=format&fit=crop&w=400&q=80', true, 380, NOW(), NOW()),
('menu-02', 'kantin-01', 'Nasi Pecel Madiun + Tempe Bacem', 'Makanan Utama', 10000, 30, 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?auto=format&fit=crop&w=400&q=80', true, 320, NOW(), NOW()),
('menu-03', 'kantin-02', 'Jus Alpukat Madu Murni', 'Minuman', 8000, 40, 'https://images.unsplash.com/photo-1603569283847-aa295f0d016a?auto=format&fit=crop&w=400&q=80', true, 180, NOW(), NOW()),
('menu-04', 'kantin-02', 'Jus Jeruk Peras Segar', 'Minuman', 6000, 50, 'https://images.unsplash.com/photo-1613478223719-2ab802602423?auto=format&fit=crop&w=400&q=80', true, 110, NOW(), NOW()),
('menu-05', 'kantin-03', 'Roti Gandum Pisang Cokelat TEFA', 'Snack Sehat', 7000, 35, 'https://images.unsplash.com/photo-1509440159596-0249088772ff?auto=format&fit=crop&w=400&q=80', true, 210, NOW(), NOW()),
('menu-06', 'kantin-02', 'Salad Buah Saus Yogurt', 'Snack Sehat', 9000, 20, 'https://images.unsplash.com/photo-1519996529931-28324d5a630e?auto=format&fit=crop&w=400&q=80', true, 150, NOW(), NOW())
ON CONFLICT (id) DO NOTHING;

-- 3. PERPUSTAKAAN BUKU
INSERT INTO perpus_buku (id, "tenantId", isbn, judul, pengarang, penerbit, "tahunTerbit", kategori, "subKategori", rak, "jumlahTotal", "jumlahTersedia", cover, deskripsi, "createdAt", "updatedAt")
VALUES
('buku-01', 'e2f6be67-b0ca-46ab-9816-9a57281ed238', '978-602-05-1234-1', 'Pemrograman Web & Mobile Modern dengan Flutter & Dart', 'Eko Prasetyo, M.Kom', 'Informatika ITB', 2025, 'TEKNOLOGI', 'RPL', 'RAK-A1-03', 12, 10, 'https://images.unsplash.com/photo-1532012164546-f432f2e37b73?auto=format&fit=crop&w=400&q=80', 'Buku panduan lengkap pengembangan aplikasi multiplatform berbasis Flutter dan Riverpod.', NOW(), NOW()),
('buku-02', 'e2f6be67-b0ca-46ab-9816-9a57281ed238', '978-602-05-5678-2', 'Teknik Servis & Tune-Up Sepeda Motor Injeksi PGM-FI', 'Drs. Hendro Wibowo', 'Erlangga Vokasi', 2024, 'OTOMOTIF', 'TBSM', 'RAK-B2-01', 15, 14, 'https://images.unsplash.com/photo-1486312338219-ce68d2c6f44d?auto=format&fit=crop&w=400&q=80', 'Panduan diagnosis sistem bahan bakar injeksi, kalibrasi ECU, dan perbaikan transmisi CVT matic.', NOW(), NOW()),
('buku-03', 'e2f6be67-b0ca-46ab-9816-9a57281ed238', '978-602-05-9012-3', 'Administrasi Sistem Jaringan & Routing Mikrotik MTCNA', 'Rizky Firmansyah', 'Andi Publisher', 2025, 'JARINGAN', 'TKJ', 'RAK-A2-05', 8, 7, 'https://images.unsplash.com/photo-1544716278-ca5e3f4abd8c?auto=format&fit=crop&w=400&q=80', 'Konfigurasi router Mikrotik, firewall, bandwidth queueing, dan multi-wan failover.', NOW(), NOW()),
('buku-04', 'e2f6be67-b0ca-46ab-9816-9a57281ed238', '978-602-05-3456-4', 'Matematika Vokasi Terapan untuk Teknik Kejuruan', 'Prof. Dr. Soedirman', 'Yrama Widya', 2023, 'UMUM', 'MATEMATIKA', 'RAK-C1-02', 25, 23, 'https://images.unsplash.com/photo-1509228468518-180dd4864904?auto=format&fit=crop&w=400&q=80', 'Aplikasi aljabar matriks, kalkulus terapan, dan trigonometri untuk mekanika bengkel dan digital.', NOW(), NOW())
ON CONFLICT (id) DO NOTHING;

-- 4. MARKETPLACE TOKO & KATEGORI & PRODUK
INSERT INTO marketplace_toko (id, "tenantId", "pemilikId", nama, deskripsi, rating, "totalPenjualan", "isActive", "createdAt", "updatedAt")
VALUES
('toko-tefa-sas', 'e2f6be67-b0ca-46ab-9816-9a57281ed238', '066d89b3-f95f-413d-bfb8-c66910d80611', 'Teaching Factory (TEFA) SMK SAS Official', 'Pusat produksi, jasa servis kejuruan, dan karya unggulan siswa-siswi SMK SAS.', 4.9, 142, true, NOW(), NOW())
ON CONFLICT (id) DO NOTHING;

INSERT INTO marketplace_kategori (id, "tenantId", nama, icon, deskripsi, urutan, "isActive", "createdAt")
VALUES
('kat-01', 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'Jasa Servis & Otomotif', 'build', 'Layanan bengkel motor TEFA dan servis berkala', 1, true, NOW()),
('kat-02', 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'Produk Digital & IT', 'computer', 'Website profil, aplikasi, dan instalasi jaringan', 2, true, NOW()),
('kat-03', 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'Karya Tata Boga & Busana', 'restaurant', 'Makanan sehat, snack box, dan seragam kejuruan', 3, true, NOW())
ON CONFLICT (id) DO NOTHING;

INSERT INTO marketplace_produk (id, "tenantId", "tokoId", "kategoriId", nama, deskripsi, harga, stok, satuan, tipe, status, "createdAt", "updatedAt")
VALUES
('prod-01', 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'toko-tefa-sas', 'kat-01', 'Jasa Servis Lengkap Motor Matic (Injeksi + Oli MPX)', 'Paket servis berkala throttle body, pembersihan CVT, penggantian oli mesin MPX2, dan pengecekan kelistrikan.', 65000, 50, 'Paket', 'JASA', 'APPROVED', NOW(), NOW()),
('prod-02', 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'toko-tefa-sas', 'kat-03', 'Kaos Polo Praktik Siswa Kejuruan SMK SAS Combed 24s', 'Seragam kaos polo bordir identitas jurusan bahan katun adem menyerap keringat.', 75000, 120, 'Pcs', 'PRODUK', 'APPROVED', NOW(), NOW()),
('prod-03', 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'toko-tefa-sas', 'kat-02', 'Jasa Pembuatan Landing Page & Web Profil Bisnis UMKM', 'Website responsif modern dengan integrasi domain, WhatsApp direct chat, dan SEO Google.', 450000, 20, 'Proyek', 'JASA', 'APPROVED', NOW(), NOW()),
('prod-04', 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'toko-tefa-sas', 'kat-03', 'Paket Box Cookies & Pastry Halal Produksi Tata Boga', 'Kue kering nastar dan kastengel butter premium bersertifikat higienis.', 35000, 45, 'Box', 'PRODUK', 'APPROVED', NOW(), NOW())
ON CONFLICT (id) DO NOTHING;

-- 5. SURAT RESMI TATA USAHA
INSERT INTO surat (id, "tenantId", "nomorSurat", tanggal, jenis, kategori, perihal, dari, tujuan, isi, status, sifat, "dibuatOleh", "createdAt", "updatedAt")
VALUES
('surat-01', 'e2f6be67-b0ca-46ab-9816-9a57281ed238', '421.5/088/SMK-SAS/IX/2026', NOW() - INTERVAL '2 days', 'SURAT_MASUK', 'DINAS', 'Undangan Rapat Koordinasi Kurikulum Vokasi Industri', 'Dinas Pendidikan Provinsi', 'Kepala SMK SAS', 'Mengharap kehadiran Kepala Sekolah dalam rangka sinkronisasi kurikulum berbasis industri tahun 2026/2027.', 'DISETUJUI', 'PENTING', '33d8faa2-ac1e-4fbd-be59-66cf884b5457', NOW(), NOW()),
('surat-02', 'e2f6be67-b0ca-46ab-9816-9a57281ed238', '421.5/089/SMK-SAS/IX/2026', NOW() - INTERVAL '1 day', 'SURAT_KELUAR', 'INDUSTRI', 'Surat Pengantar Praktik Kerja Lapangan (PKL) Siswa XI', 'SMK SAS', 'PT Astra Honda Motor', 'Dengan ini menerangkan bahwa 6 siswa jurusan TBSM siap melaksanakan kegiatan magang industri per 1 Oktober 2026.', 'TERKIRIM', 'BIASA', '33d8faa2-ac1e-4fbd-be59-66cf884b5457', NOW(), NOW()),
('surat-03', 'e2f6be67-b0ca-46ab-9816-9a57281ed238', '421.5/090/SMK-SAS/IX/2026', NOW(), 'SURAT_MASUK', 'KERJASAMA', 'Permohonan Kunjungan Industri & Rekrutmen Kerja', 'PT Telekomunikasi Indonesia Tbk', 'Kepala Sekolah & BKK', 'Pengajuan jadwal rekrutmen kerja calon lulusan jurusan Rekayasa Perangkat Lunak & Jaringan.', 'DIPROSES', 'PENTING', '33d8faa2-ac1e-4fbd-be59-66cf884b5457', NOW(), NOW())
ON CONFLICT (id) DO NOTHING;

-- 6. SATPAM BUKU TAMU
INSERT INTO satpam_visitor (id, "tenantId", nama, nik, instansi, keperluan, bertemu, "kartuVisitor", "jamMasuk", "createdAt", "updatedAt")
VALUES
('vis-01', 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'Bpk. Bambang Sugiarto', '3275012304850001', 'PT Astra Daihatsu Motor', 'Kunjungan Monitoring Prakerin Siswa TBSM', 'Kepala Bengkel & Waka Hubin', 'VIS-01', NOW() - INTERVAL '2 hours', NOW(), NOW()),
('vis-02', 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'Ibu Nurul Aini', '3275015509880003', 'Orang Tua Siswa (Wali Murid)', 'Konsultasi Beasiswa & Pembayaran SPP', 'Wali Kelas XI RPL & Bendahara', 'VIS-02', NOW() - INTERVAL '45 minutes', NOW(), NOW())
ON CONFLICT (id) DO NOTHING;

-- 7. UKS OBAT-OBATAN
INSERT INTO uks_obat (id, "tenantId", nama, kategori, stok, "stokMinimum", satuan, kadaluarsa, "createdAt", "updatedAt")
VALUES
('obat-01', 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'Paracetamol Tablet 500mg', 'ANALGESIK', 120, 20, 'Strip', NOW() + INTERVAL '18 months', NOW(), NOW()),
('obat-02', 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'Antasida Doen Tablet Kunyah', 'LAMBUNG', 80, 15, 'Strip', NOW() + INTERVAL '12 months', NOW(), NOW()),
('obat-03', 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'Betadine Antiseptik 60ml', 'LUKA LUAR', 15, 5, 'Botol', NOW() + INTERVAL '24 months', NOW(), NOW()),
('obat-04', 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'Minyak Kayu Putih Cap Lang 60ml', 'HERBAL', 25, 5, 'Botol', NOW() + INTERVAL '30 months', NOW(), NOW()),
('obat-05', 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'Oralit Serbuk Rehidrasi', 'DEHIDRASI', 60, 10, 'Sachet', NOW() + INTERVAL '14 months', NOW(), NOW())
ON CONFLICT (id) DO NOTHING;
