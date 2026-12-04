-- ============================================================
-- SEED DATA TEFA, ALUMNI & ABSENSI GPS
-- SMKS DHARMA WANITA KROMENGAN MALANG
-- ============================================================

-- 1. Radar Geofence GPS SMKS Dharma Wanita Kromengan
INSERT INTO tenant_configs ("id", "tenantId", "key", "value", "createdAt", "updatedAt")
VALUES 
  ('cfg-lat-dw', 'a1b2c3d4-e5f6-4a1b-8c2d-3e4f5a6b7c8d', 'LATITUDE_SEKOLAH', '-8.1593', NOW(), NOW()),
  ('cfg-lon-dw', 'a1b2c3d4-e5f6-4a1b-8c2d-3e4f5a6b7c8d', 'LONGITUDE_SEKOLAH', '112.5186', NOW(), NOW()),
  ('cfg-rad-dw', 'a1b2c3d4-e5f6-4a1b-8c2d-3e4f5a6b7c8d', 'RADIUS_ABSENSI_METER', '150', NOW(), NOW()),
  ('cfg-in-dw',  'a1b2c3d4-e5f6-4a1b-8c2d-3e4f5a6b7c8d', 'JAM_MASUK_MAKSIMAL', '07:15', NOW(), NOW()),
  ('cfg-out-dw', 'a1b2c3d4-e5f6-4a1b-8c2d-3e4f5a6b7c8d', 'JAM_PULANG_MINIMAL', '15:30', NOW(), NOW())
ON CONFLICT ("tenantId", "key") DO UPDATE 
SET "value" = EXCLUDED."value", "updatedAt" = NOW();

-- 2. Unit Usaha TEFA Sekolah
INSERT INTO tefa_unit ("id", "tenantId", "nama", "bidang", "deskripsi", "penanggungJawab", "isActive", "createdAt", "updatedAt")
VALUES 
  (
    'tefa-unit-tbsm-dw-01',
    'a1b2c3d4-e5f6-4a1b-8c2d-3e4f5a6b7c8d',
    'TEFA Bengkel Motor TBSM (Dharma Wanita Motor)',
    'OTOMOTIF_SEPEDA_MOTOR',
    'Unit produksi bengkel resmi: tune-up injeksi PGM-FI, pembersihan CVT, overhaul mesin, kelistrikan, dan suku cadang motor.',
    'Bambang Irawan, S.T. (Kepala Bengkel TBSM)',
    true,
    NOW(),
    NOW()
  ),
  (
    'tefa-unit-tkj-dw-02',
    'a1b2c3d4-e5f6-4a1b-8c2d-3e4f5a6b7c8d',
    'TEFA IT Solution & Networking TKJ',
    'TEKNOLOGI_INFORMASI',
    'Layanan servis laptop/PC, instalasi Windows & software, perakitan komputer kantor, dan instalasi WiFi/Mikrotik.',
    'Dian Permana, S.Kom. (Kepala Lab TKJ)',
    true,
    NOW(),
    NOW()
  )
ON CONFLICT ("id") DO UPDATE 
SET "nama" = EXCLUDED."nama", "updatedAt" = NOW();

-- 3. Katalog Produk dan Jasa TEFA
INSERT INTO tefa_produk_jasa ("id", "unitId", "nama", "jenis", "harga", "deskripsi", "isActive", "createdAt", "updatedAt")
VALUES
  (
    'prod-tbsm-01',
    'tefa-unit-tbsm-dw-01',
    'Servis Tune-Up & Pembersihan Injeksi PGM-FI',
    'JASA',
    35000,
    'Pembersihan throttle body, cek busi, filter udara, tekanan kompresi, dan reset sistem injeksi menggunakan scanner OBD-II.',
    true,
    NOW(),
    NOW()
  ),
  (
    'prod-tbsm-02',
    'tefa-unit-tbsm-dw-01',
    'Paket Servis CVT Matic + Grease Belt',
    'JASA',
    40000,
    'Bongkar bersihkan pulley depan-belakang, cek roller, v-belt, kampas ganda, dan pelumasan gemuk CVT tahan panas.',
    true,
    NOW(),
    NOW()
  ),
  (
    'prod-tbsm-03',
    'tefa-unit-tbsm-dw-01',
    'Oli Mesin AHM MPX2 Matic 0.8L',
    'BARANG',
    52000,
    'Oli mesin resmi Honda AHM Oil MPX2 SAE 10W-30 SJ JASO MB untuk motor matic.',
    true,
    NOW(),
    NOW()
  ),
  (
    'prod-tkj-01',
    'tefa-unit-tkj-dw-02',
    'Instalasi Ulang OS Windows 11 + Software Standar',
    'JASA',
    50000,
    'Instalasi sistem operasi resmi, driver lengkap, Microsoft Office, PDF reader, antivirus, browser, dan optimalisasi sistem.',
    true,
    NOW(),
    NOW()
  ),
  (
    'prod-tkj-02',
    'tefa-unit-tkj-dw-02',
    'Servis Hardware & Ganti Thermal Paste Komputer/Laptop',
    'JASA',
    75000,
    'Pembersihan fan pendingin heatsink, pergantian pasta termal Arctic MX-4, dan pengecekan kesehatan RAM/SSD.',
    true,
    NOW(),
    NOW()
  )
ON CONFLICT ("id") DO UPDATE 
SET "harga" = EXCLUDED."harga", "updatedAt" = NOW();

-- 4. Work Order / Pesanan TEFA Berjalan & Selesai
INSERT INTO tefa_pesanan (
  "id", "tenantId", "unitId", "pelanggan", "telepon", "itemPesanan", "totalBiaya", 
  "siswaIds", "guruId", "status", "tanggalMasuk", "tanggalTarget", "tanggalSelesai", "catatan", "createdAt", "updatedAt"
)
VALUES
  (
    'pesanan-dw-001',
    'a1b2c3d4-e5f6-4a1b-8c2d-3e4f5a6b7c8d',
    'tefa-unit-tbsm-dw-01',
    'Bpk. Supriyadi (Warga Bangsri)',
    '081234567890',
    'Servis Tune-up + Pembersihan CVT + Oli Mesin MPX2 (Honda Vario 125 N 4182 DW)',
    127000,
    'Ahmad Dani, Muhammad Farhan (Kelas XII TBSM 1)',
    '045a93d3-7b8d-44a7-a295-2d72ad1fc377',
    'SELESAI',
    NOW() - INTERVAL '2 days',
    NOW() - INTERVAL '1 days',
    NOW() - INTERVAL '1 days',
    'CVT sudah dibersihkan, getar pada putaran bawah hilang total, oli diganti.',
    NOW() - INTERVAL '2 days',
    NOW()
  ),
  (
    'pesanan-dw-002',
    'a1b2c3d4-e5f6-4a1b-8c2d-3e4f5a6b7c8d',
    'tefa-unit-tbsm-dw-01',
    'Ibu Nurul Hayati (Guru SMPN 1 Kromengan)',
    '085678901234',
    'Ganti Kampas Rem Depan + Belakang + Servis Injeksi (Honda Beat ESP N 2931 DW)',
    85000,
    'Rizky Pratama (Kelas XII TBSM 1)',
    '045a93d3-7b8d-44a7-a295-2d72ad1fc377',
    'DIKERJAKAN_SISWA',
    NOW() - INTERVAL '4 hours',
    NOW() + INTERVAL '2 hours',
    NULL,
    'Sedang dibongkar kaliper rem depan dan penyetelan kabel tromol belakang.',
    NOW() - INTERVAL '4 hours',
    NOW()
  ),
  (
    'pesanan-dw-003',
    'a1b2c3d4-e5f6-4a1b-8c2d-3e4f5a6b7c8d',
    'tefa-unit-tkj-dw-02',
    'Kantor Balai Desa Bangsri Kromengan',
    '082198765432',
    'Servis 2 Unit PC Pelayanan: Install Ulang OS Windows 11 + Bersihkan Debu & Ganti Pasta Termal',
    250000,
    'Dinda Ayu, Bagus Saputra (Kelas XII TKJ 1)',
    '045a93d3-7b8d-44a7-a295-2d72ad1fc377',
    'SELESAI',
    NOW() - INTERVAL '3 days',
    NOW() - INTERVAL '2 days',
    NOW() - INTERVAL '2 days',
    'Kedua PC sudah lancar untuk aplikasi kependudukan desa, driver printer Epson terpasang.',
    NOW() - INTERVAL '3 days',
    NOW()
  )
ON CONFLICT ("id") DO UPDATE 
SET "status" = EXCLUDED."status", "updatedAt" = NOW();

-- 5. Lowongan Kerja BKK SMK Dharma Wanita Kromengan
INSERT INTO alumni_lowongan (
  "id", "tenantId", "dipostingOleh", "perusahaan", "posisi", "deskripsi", "syarat", "lokasi", "gaji", "kontakEmail", "deadline", "isActive", "createdAt"
)
VALUES
  (
    'lowongan-dw-001',
    'a1b2c3d4-e5f6-4a1b-8c2d-3e4f5a6b7c8d',
    'BKK SMKS Dharma Wanita Kromengan',
    'PT Astra International Tbk - Honda Sales Operation Malang',
    'Teknisi Mekanik Motor Honda (AHASS)',
    'Melakukan servis berkala, perawatan sistem injeksi PGM-FI, dan diagnosa kerusakan motor Honda.',
    'Lulusan SMK Jurusan TBSM/TSM, nilai praktik kejuruan min. 75, disiplin dan jujur.',
    'Malang Kota & Kepanjen',
    'Rp 3.500.000 - Rp 4.200.000',
    'recruitment.honda.malang@astra.co.id',
    NOW() + INTERVAL '30 days',
    true,
    NOW()
  ),
  (
    'lowongan-dw-002',
    'a1b2c3d4-e5f6-4a1b-8c2d-3e4f5a6b7c8d',
    'BKK SMKS Dharma Wanita Kromengan',
    'PT Citra Net Solusindo (ISP Malang Raya)',
    'Teknisi Jaringan & Fiber Optic (Junior Network Technician)',
    'Instalasi kabel FO, konfigurasi router Mikrotik, setup ONT, dan penanganan gangguan koneksi pelanggan.',
    'Lulusan SMK Jurusan TKJ / RPL, paham dasar TCP/IP, crimping RJ45 & splicing kabel optik.',
    'Malang Raya (Kromengan, Kepanjen, Sumberpucung)',
    'Rp 3.200.000 - Rp 4.000.000',
    'hrd@citranet-malang.net',
    NOW() + INTERVAL '45 days',
    true,
    NOW()
  )
ON CONFLICT ("id") DO NOTHING;
