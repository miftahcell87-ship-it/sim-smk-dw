-- ============================================================================
-- SEED DATA EKSEKUTIF KEPEMIMPINAN (MLS & SMS)
-- SMKS DHARMA WANITA KROMENGAN & SMK SAS
-- ============================================================================

DO $$
DECLARE
    dw_tenant_id TEXT := 'a1b2c3d4-e5f6-4a1b-8c2d-3e4f5a6b7c8d';
    sas_tenant_id TEXT := 'e2f6be67-b0ca-46ab-9816-9a57281ed238';
    current_year TEXT := '2026/2027';
    i INT;
BEGIN
    -- 1. Bersihkan program kerja lama untuk reset rapi
    DELETE FROM program_kerja WHERE "tenantId" IN (dw_tenant_id, sas_tenant_id);
    DELETE FROM prestasi WHERE "tenantId" IN (dw_tenant_id, sas_tenant_id);
    DELETE FROM rapat WHERE "tenantId" IN (dw_tenant_id, sas_tenant_id);
    DELETE FROM kalender_pendidikan WHERE "tenantId" IN (dw_tenant_id, sas_tenant_id);

    -- ========================================================================
    -- A. PROGRAM KERJA WAKA KURIKULUM (32 Program: 23 Selesai, 6 Proses, 3 Belum)
    -- ========================================================================
    -- 5 Log Utama Sesuai Gambar 2:
    INSERT INTO program_kerja (id, "tenantId", "tahunAjaran", bidang, program, kegiatan, sasaran, target, pic, status, "createdAt", "updatedAt")
    VALUES
        (gen_random_uuid()::TEXT, dw_tenant_id, current_year, 'KURIKULUM', 'Supervisi Pembelajaran', 'Kunjungan kelas & evaluasi modul ajar', 'Guru Mapel', '100% Guru', 'Waka Kurikulum', 'SELESAI', '2026-08-26 08:00:00', '2026-08-26 08:00:00'),
        (gen_random_uuid()::TEXT, dw_tenant_id, current_year, 'KURIKULUM', 'Monitoring Perangkat Ajar', 'Pemeriksaan ATP, Modul Ajar, & Asesmen', 'Seluruh Guru', '100% Lengkap', 'Waka Kurikulum', 'SELESAI', '2026-08-25 09:00:00', '2026-08-25 09:00:00'),
        (gen_random_uuid()::TEXT, dw_tenant_id, current_year, 'KURIKULUM', 'Rapat MGMP Internal', 'Penyelarasan CP Kurikulum Merdeka antar konsentrasi', 'Ketua MGMP', '5 Konsentrasi', 'Waka Kurikulum', 'SELESAI', '2026-08-25 13:00:00', '2026-08-25 13:00:00'),
        (gen_random_uuid()::TEXT, dw_tenant_id, current_year, 'KURIKULUM', 'Evaluasi Pembelajaran', 'Review ketuntasan materi tengah semester', 'Semua Kelas', 'Nilai > KKM', 'Waka Kurikulum', 'SELESAI', '2026-08-24 10:00:00', '2026-08-24 10:00:00'),
        (gen_random_uuid()::TEXT, dw_tenant_id, current_year, 'KURIKULUM', 'Penyusunan Jadwal Ujian', 'Pemetaan ruang & jadwal CBT Semester Ganjil', 'Panitia Ujian', 'Jadwal Final', 'Waka Kurikulum', 'SELESAI', '2026-08-24 14:00:00', '2026-08-24 14:00:00');

    -- 18 Selesai Lainnya (Total Selesai = 23):
    FOR i IN 6..23 LOOP
        INSERT INTO program_kerja (id, "tenantId", "tahunAjaran", bidang, program, kegiatan, sasaran, target, pic, status, "createdAt", "updatedAt")
        VALUES (gen_random_uuid()::TEXT, dw_tenant_id, current_year, 'KURIKULUM', 'Program Kurikulum Merdeka Tahap ' || i, 'Pengembangan materi & KBM vokasi', 'Guru & Siswa', '100%', 'Waka Kurikulum', 'SELESAI', NOW() - (i || ' days')::INTERVAL, NOW() - (i || ' days')::INTERVAL);
    END LOOP;

    -- 6 Dalam Proses:
    FOR i IN 1..6 LOOP
        INSERT INTO program_kerja (id, "tenantId", "tahunAjaran", bidang, program, kegiatan, sasaran, target, pic, status, "createdAt", "updatedAt")
        VALUES (gen_random_uuid()::TEXT, dw_tenant_id, current_year, 'KURIKULUM', 'Implementasi Modul Ajar Digital Konsentrasi ' || i, 'Digitalisasi bahan ajar di LMS', 'Kelas X, XI, XII', '80% Konten', 'Waka Kurikulum', 'PROSES', NOW(), NOW());
    END LOOP;

    -- 3 Belum Terlaksana:
    FOR i IN 1..3 LOOP
        INSERT INTO program_kerja (id, "tenantId", "tahunAjaran", bidang, program, kegiatan, sasaran, target, pic, status, "createdAt", "updatedAt")
        VALUES (gen_random_uuid()::TEXT, dw_tenant_id, current_year, 'KURIKULUM', 'Workshop Kurikulum Berbasis AI & Industri Seri ' || i, 'Pelatihan guru dengan instruktur industri', 'Dewan Guru', 'Tersertifikasi', 'Waka Kurikulum', 'BELUM', NOW(), NOW());
    END LOOP;

    -- ========================================================================
    -- B. PROGRAM KERJA WAKA KESISWAAN (28 Program: 19 Selesai, 7 Proses, 2 Belum)
    -- ========================================================================
    -- 5 Log Utama Sesuai Gambar 2:
    INSERT INTO program_kerja (id, "tenantId", "tahunAjaran", bidang, program, kegiatan, sasaran, target, pic, status, "createdAt", "updatedAt")
    VALUES
        (gen_random_uuid()::TEXT, dw_tenant_id, current_year, 'KESISWAAN', 'Pembinaan Disiplin Siswa', 'Pemeriksaan kelengkapan seragam & kerapian', 'Rombel X & XI', '0 Pelanggaran Berat', 'Waka Kesiswaan', 'SELESAI', '2026-08-26 07:15:00', '2026-08-26 07:15:00'),
        (gen_random_uuid()::TEXT, dw_tenant_id, current_year, 'KESISWAAN', 'Rapat OSIS & MPK', 'Koordinasi LDKS & pemilihan ketua OSIS baru', 'Pengurus OSIS', 'Program Kerja OSIS', 'Waka Kesiswaan', 'SELESAI', '2026-08-25 14:00:00', '2026-08-25 14:00:00'),
        (gen_random_uuid()::TEXT, dw_tenant_id, current_year, 'KESISWAAN', 'Kegiatan Ekstrakurikuler', 'Pelaksanaan latihan rutin Pramuka & Paskibra', 'Peserta Ekskul', '100% Aktif', 'Waka Kesiswaan', 'SELESAI', '2026-08-25 15:30:00', '2026-08-25 15:30:00'),
        (gen_random_uuid()::TEXT, dw_tenant_id, current_year, 'KESISWAAN', 'Upacara Bendera', 'Upacara rutin hari Senin & apresiasi prestasi', 'Seluruh Warga Sekolah', 'Tertib & Khidmat', 'Waka Kesiswaan', 'SELESAI', '2026-08-24 07:00:00', '2026-08-24 07:00:00'),
        (gen_random_uuid()::TEXT, dw_tenant_id, current_year, 'KESISWAAN', 'Pendataan Siswa Bermasalah', 'Identifikasi siswa terlambat berulang bersama BK', 'Siswa Terindikasi', 'Bimbingan Personal', 'Waka Kesiswaan', 'SELESAI', '2026-08-24 11:00:00', '2026-08-24 11:00:00');

    -- 14 Selesai Lainnya (Total = 19):
    FOR i IN 6..19 LOOP
        INSERT INTO program_kerja (id, "tenantId", "tahunAjaran", bidang, program, kegiatan, sasaran, target, pic, status, "createdAt", "updatedAt")
        VALUES (gen_random_uuid()::TEXT, dw_tenant_id, current_year, 'KESISWAAN', 'Program Karakter & Tata Tertib Siswa Ke-' || i, 'Pembiasaan 5S (Senyum, Salam, Sapa, Sopan, Santun)', 'Semua Siswa', 'Karakter Baik', 'Waka Kesiswaan', 'SELESAI', NOW() - (i || ' days')::INTERVAL, NOW() - (i || ' days')::INTERVAL);
    END LOOP;

    -- 7 Dalam Proses:
    FOR i IN 1..7 LOOP
        INSERT INTO program_kerja (id, "tenantId", "tahunAjaran", bidang, program, kegiatan, sasaran, target, pic, status, "createdAt", "updatedAt")
        VALUES (gen_random_uuid()::TEXT, dw_tenant_id, current_year, 'KESISWAAN', 'Pelaksanaan Lomba Antar Rombel / Classmeeting Bagian ' || i, 'Turnamen Futsal & E-Sport Pendidikan', 'Rombel Aktif', 'Sportif', 'Waka Kesiswaan', 'PROSES', NOW(), NOW());
    END LOOP;

    -- 2 Belum Terlaksana:
    FOR i IN 1..2 LOOP
        INSERT INTO program_kerja (id, "tenantId", "tahunAjaran", bidang, program, kegiatan, sasaran, target, pic, status, "createdAt", "updatedAt")
        VALUES (gen_random_uuid()::TEXT, dw_tenant_id, current_year, 'KESISWAAN', 'Kemah Bhakti Vokasi Pedesaan Tahap ' || i, 'Bakti sosial siswa di lingkungan sekitar Kromengan', 'Kelas XI', 'Terlaksana Tertib', 'Waka Kesiswaan', 'BELUM', NOW(), NOW());
    END LOOP;

    -- ========================================================================
    -- C. PROGRAM KERJA WAKA SARPRAS (26 Program: 17 Selesai, 6 Proses, 3 Belum)
    -- ========================================================================
    -- 5 Log Utama Sesuai Gambar 2:
    INSERT INTO program_kerja (id, "tenantId", "tahunAjaran", bidang, program, kegiatan, sasaran, target, pic, status, "createdAt", "updatedAt")
    VALUES
        (gen_random_uuid()::TEXT, dw_tenant_id, current_year, 'SARPRAS', 'Pengecekan Ruang & Lab', 'Inspeksi kelayakan kelistrikan & AC Lab Komputer', 'Lab TKJ 1 & 2', 'Semua Berfungsi', 'Waka Sarpras', 'SELESAI', '2026-08-26 13:00:00', '2026-08-26 13:00:00'),
        (gen_random_uuid()::TEXT, dw_tenant_id, current_year, 'SARPRAS', 'Perbaikan Sarpras Rusak', 'Penggantian 6 unit kran toilet & perbaikan pintu kelas', 'Fasilitas Umum', 'Kondisi Baik', 'Waka Sarpras', 'SELESAI', '2026-08-25 11:00:00', '2026-08-25 11:00:00'),
        (gen_random_uuid()::TEXT, dw_tenant_id, current_year, 'SARPRAS', 'Inventarisasi Barang Masuk', 'Pencatatan barcode 20 unit PC baru bantuan DAK', 'Inventaris Lab', '100% Terinput', 'Waka Sarpras', 'SELESAI', '2026-08-25 14:00:00', '2026-08-25 14:00:00'),
        (gen_random_uuid()::TEXT, dw_tenant_id, current_year, 'SARPRAS', 'Pengadaan ATK & Modul', 'Distribusi kertas, toner printer TU, dan buku kas', 'Seluruh Unit Kerja', 'Terpenuhi', 'Waka Sarpras', 'SELESAI', '2026-08-24 09:00:00', '2026-08-24 09:00:00'),
        (gen_random_uuid()::TEXT, dw_tenant_id, current_year, 'SARPRAS', 'Perawatan Alat Bengkel', 'Kalibrasi tyre changer & kompresor bengkel TBSM', 'Bengkel Motor', 'SOP Bengkel AHM', 'Waka Sarpras', 'SELESAI', '2026-08-24 15:00:00', '2026-08-24 15:00:00');

    -- 12 Selesai Lainnya (Total = 17):
    FOR i IN 6..17 LOOP
        INSERT INTO program_kerja (id, "tenantId", "tahunAjaran", bidang, program, kegiatan, sasaran, target, pic, status, "createdAt", "updatedAt")
        VALUES (gen_random_uuid()::TEXT, dw_tenant_id, current_year, 'SARPRAS', 'Pemeliharaan Sarana Gedung Bagian ' || i, 'Pengecatan & perbaikan instalasi air/listrik', 'Gedung A, B, C', 'Terpelihara', 'Waka Sarpras', 'SELESAI', NOW() - (i || ' days')::INTERVAL, NOW() - (i || ' days')::INTERVAL);
    END LOOP;

    -- 6 Dalam Proses:
    FOR i IN 1..6 LOOP
        INSERT INTO program_kerja (id, "tenantId", "tahunAjaran", bidang, program, kegiatan, sasaran, target, pic, status, "createdAt", "updatedAt")
        VALUES (gen_random_uuid()::TEXT, dw_tenant_id, current_year, 'SARPRAS', 'Peningkatan Bandwidth Internet Dedicated FO Titik ' || i, 'Pemasangan access point WiFi 6 tiap lorong', 'Jaringan Sekolah', 'Cakupan 100%', 'Waka Sarpras', 'PROSES', NOW(), NOW());
    END LOOP;

    -- 3 Belum Terlaksana:
    FOR i IN 1..3 LOOP
        INSERT INTO program_kerja (id, "tenantId", "tahunAjaran", bidang, program, kegiatan, sasaran, target, pic, status, "createdAt", "updatedAt")
        VALUES (gen_random_uuid()::TEXT, dw_tenant_id, current_year, 'SARPRAS', 'Pembangunan Solar Panel Hemat Energi Rooftop Bengkel ' || i, 'Inisiatif Green Energy Kampus Vokasi', 'Atap Bengkel TEFA', 'Selesai Q4', 'Waka Sarpras', 'BELUM', NOW(), NOW());
    END LOOP;

    -- ========================================================================
    -- D. PROGRAM KERJA WAKA HUMAS / HUBIN (30 Program: 21 Selesai, 6 Proses, 3 Belum)
    -- ========================================================================
    -- 5 Log Utama Sesuai Gambar 2:
    INSERT INTO program_kerja (id, "tenantId", "tahunAjaran", bidang, program, kegiatan, sasaran, target, pic, status, "createdAt", "updatedAt")
    VALUES
        (gen_random_uuid()::TEXT, dw_tenant_id, current_year, 'HUMAS', 'Koordinasi dengan DUDI', 'Rapat kemitraan penyerapan lulusan dengan PT Pindad', 'Mitra Industri', 'MoU Rekrutmen', 'Waka Humas', 'SELESAI', '2026-08-26 15:30:00', '2026-08-26 15:30:00'),
        (gen_random_uuid()::TEXT, dw_tenant_id, current_year, 'HUMAS', 'Publikasi Media Sosial', 'Posting konten showcase kejuaraan & produk SPW', 'Medsos Sekolah', 'Engagement Naik', 'Waka Humas', 'SELESAI', '2026-08-25 10:00:00', '2026-08-25 10:00:00'),
        (gen_random_uuid()::TEXT, dw_tenant_id, current_year, 'HUMAS', 'Kunjungan Industri AHM', 'Survei lokasi factory tour siswa kelas X TBSM', 'PT Astra Honda Motor', 'Jadwal Disepakati', 'Waka Humas', 'SELESAI', '2026-08-25 13:30:00', '2026-08-25 13:30:00'),
        (gen_random_uuid()::TEXT, dw_tenant_id, current_year, 'HUMAS', 'Kerja Sama / MoU Baru', 'Penandatanganan kerjasama PKL dengan 4 bengkel resmi', 'Bengkel Mitra', '4 Mitra Baru', 'Waka Humas', 'SELESAI', '2026-08-24 11:30:00', '2026-08-24 11:30:00'),
        (gen_random_uuid()::TEXT, dw_tenant_id, current_year, 'HUMAS', 'Informasi Loker & PPDB', 'Sebar pamflet informasi karir & pendaftaran siswa baru', 'Masyarakat & SMP', 'Kuota Terpenuhi', 'Waka Humas', 'SELESAI', '2026-08-24 16:00:00', '2026-08-24 16:00:00');

    -- 16 Selesai Lainnya (Total = 21):
    FOR i IN 6..21 LOOP
        INSERT INTO program_kerja (id, "tenantId", "tahunAjaran", bidang, program, kegiatan, sasaran, target, pic, status, "createdAt", "updatedAt")
        VALUES (gen_random_uuid()::TEXT, dw_tenant_id, current_year, 'HUMAS', 'Kemitraan DUDI & Penyelarasan Kurikulum Industri ' || i, 'Sinkronisasi kompetensi kerja vokasi', 'Mitra DUDI Jatim', 'Selaras', 'Waka Humas', 'SELESAI', NOW() - (i || ' days')::INTERVAL, NOW() - (i || ' days')::INTERVAL);
    END LOOP;

    -- 6 Dalam Proses:
    FOR i IN 1..6 LOOP
        INSERT INTO program_kerja (id, "tenantId", "tahunAjaran", bidang, program, kegiatan, sasaran, target, pic, status, "createdAt", "updatedAt")
        VALUES (gen_random_uuid()::TEXT, dw_tenant_id, current_year, 'HUMAS', 'Tracer Study Alumni Angkatan 2024/2025 Wilayah ' || i, 'Pengisian kuesioner bekerja/kuliah/wirausaha', 'Alumni', 'Respon > 85%', 'Waka Humas', 'PROSES', NOW(), NOW());
    END LOOP;

    -- 3 Belum Terlaksana:
    FOR i IN 1..3 LOOP
        INSERT INTO program_kerja (id, "tenantId", "tahunAjaran", bidang, program, kegiatan, sasaran, target, pic, status, "createdAt", "updatedAt")
        VALUES (gen_random_uuid()::TEXT, dw_tenant_id, current_year, 'HUMAS', 'Job Fair Terpadu SMK se-Malang Raya Seri ' || i, 'Pameran bursa kerja vokasi bersama Disnaker', 'Pencari Kerja', '50 Perusahaan', 'Waka Humas', 'BELUM', NOW(), NOW());
    END LOOP;

    -- ========================================================================
    -- E. PROGRAM STRATEGIS PIMPINAN (12 Program: 2 Selesai, 4 Proses, 6 Belum)
    -- Total Komprehensif Sekolah: 116 + 12 = 128 Program
    -- Selesai: 80 + 2 = 82 (64.06%)
    -- Proses: 25 + 4 = 29 (22.66%)
    -- Belum: 11 + 6 = 17 (13.28%)
    -- ========================================================================
    INSERT INTO program_kerja (id, "tenantId", "tahunAjaran", bidang, program, kegiatan, sasaran, target, pic, status, "createdAt", "updatedAt")
    VALUES
        (gen_random_uuid()::TEXT, dw_tenant_id, current_year, 'PIMPINAN', 'Akreditasi Sekolah Unggul Vokasi', 'Penyusunan instrumen 8 SNP', 'Sekolah', 'Predikat A', 'Kepala Sekolah', 'SELESAI', NOW(), NOW()),
        (gen_random_uuid()::TEXT, dw_tenant_id, current_year, 'PIMPINAN', 'Sistem Tata Kelola Keuangan Terintegrasi', 'Implementasi SAS Pay & BKU', 'Bendahara', 'Transparan', 'Kepala Sekolah', 'SELESAI', NOW(), NOW()),
        (gen_random_uuid()::TEXT, dw_tenant_id, current_year, 'PIMPINAN', 'Digitalisasi Manajemen Leadership Sekolah (MLS)', 'Pengembangan Dashboard MLS 4 Waka', 'Pimpinan', 'Go Live', 'Kepala Sekolah', 'PROSES', NOW(), NOW()),
        (gen_random_uuid()::TEXT, dw_tenant_id, current_year, 'PIMPINAN', 'Pengembangan Unit Produksi TEFA Mandiri', 'Peningkatan Omset Bengkel Motor & IT', 'Unit Produksi', 'Target Tercapai', 'Kepala Sekolah', 'PROSES', NOW(), NOW()),
        (gen_random_uuid()::TEXT, dw_tenant_id, current_year, 'PIMPINAN', 'Kemitraan Industri Skala Internasional', 'Inisiasi magang luar negeri Jepang/Jerman', 'Siswa Vokasi', '10 Siswa', 'Kepala Sekolah', 'PROSES', NOW(), NOW()),
        (gen_random_uuid()::TEXT, dw_tenant_id, current_year, 'PIMPINAN', 'Penataan Masterplan Kampus Hijau', 'Desain lanskap & kenyamanan belajar', 'Lingkungan', 'Desain 3D', 'Kepala Sekolah', 'PROSES', NOW(), NOW()),
        (gen_random_uuid()::TEXT, dw_tenant_id, current_year, 'PIMPINAN', 'Beasiswa Prestasi Putra Daerah', 'Pemberian SPP gratis untuk siswa berprestasi', 'Siswa Kurang Mampu', '20 Siswa', 'Kepala Sekolah', 'BELUM', NOW(), NOW()),
        (gen_random_uuid()::TEXT, dw_tenant_id, current_year, 'PIMPINAN', 'Sertifikasi ISO 9001:2015 Manajemen Mutu', 'Audit eksternal sistem manajemen sekolah', 'Semua Bagian', 'Tersertifikasi', 'Kepala Sekolah', 'BELUM', NOW(), NOW()),
        (gen_random_uuid()::TEXT, dw_tenant_id, current_year, 'PIMPINAN', 'Pemberdayaan Alumni Wirausaha Muda', 'Inkubasi bisnis modal usaha alumni', 'Alumni SMK', '5 Usaha Rintisan', 'Kepala Sekolah', 'BELUM', NOW(), NOW()),
        (gen_random_uuid()::TEXT, dw_tenant_id, current_year, 'PIMPINAN', 'Pusat Pelatihan Komputer Komunitas Sekitar', 'CSR pengabdian masyarakat Kromengan', 'Warga Lokal', '50 Peserta', 'Kepala Sekolah', 'BELUM', NOW(), NOW()),
        (gen_random_uuid()::TEXT, dw_tenant_id, current_year, 'PIMPINAN', 'Pengembangan Laboratorium Otomasi Robotik', 'Pengadaan robotik lengan industri & PLC', 'Lab TKJ & Mesin', 'Fasilitas Siap', 'Kepala Sekolah', 'BELUM', NOW(), NOW()),
        (gen_random_uuid()::TEXT, dw_tenant_id, current_year, 'PIMPINAN', 'Reuni Akbar & Forum Silaturahmi DUDI', 'Temu akbar alumni & industri per 5 tahun', 'Alumni & DUDI', '1000 Hadir', 'Kepala Sekolah', 'BELUM', NOW(), NOW());

    -- ========================================================================
    -- F. AGENDA RAPAT PIMPINAN (Sesuai Kotak Merah Gambar 2)
    -- ========================================================================
    INSERT INTO rapat (id, "tenantId", judul, tanggal, waktu, tempat, "agendaItems", status, "createdAt", "updatedAt")
    VALUES (
        gen_random_uuid()::TEXT,
        dw_tenant_id,
        'Rapat Pimpinan Sekolah',
        '2026-08-28 08:00:00',
        '08:00 WIB',
        'Ruang Kepala Sekolah',
        'Evaluasi Program Agustus & Perencanaan September',
        'DIJADWALKAN',
        NOW(),
        NOW()
    );

    -- ========================================================================
    -- G. KALENDER KEGIATAN & AGENDA SEKOLAH
    -- ========================================================================
    INSERT INTO kalender_pendidikan (id, "tenantId", "tahunAjaran", tanggal, keterangan, jenis, "isLibur", "createdAt")
    VALUES
        (gen_random_uuid()::TEXT, dw_tenant_id, current_year, '2026-08-26', 'Rapat Evaluasi Bulanan', 'RAPAT', false, NOW()),
        (gen_random_uuid()::TEXT, dw_tenant_id, current_year, '2026-08-28', 'Supervisi Pembelajaran Guru', 'SUPERVISI', false, NOW()),
        (gen_random_uuid()::TEXT, dw_tenant_id, current_year, '2026-09-02', 'Kegiatan Literasi Perpustakaan', 'LITERASI', false, NOW()),
        (gen_random_uuid()::TEXT, dw_tenant_id, current_year, '2026-09-05', 'Projek Showcase P5 & Kewirausahaan', 'PROJEK', false, NOW());

    -- ========================================================================
    -- H. PRESTASI SISWA (Sesuai List Gambar 1)
    -- ========================================================================
    DECLARE
        first_siswa_id TEXT;
    BEGIN
        SELECT id INTO first_siswa_id FROM siswa WHERE "tenantId" = dw_tenant_id LIMIT 1;
        IF first_siswa_id IS NULL THEN
            SELECT id INTO first_siswa_id FROM siswa LIMIT 1;
        END IF;

        IF first_siswa_id IS NOT NULL THEN
            INSERT INTO prestasi (id, "tenantId", "siswaId", tanggal, nama, jenis, tingkat, peringkat, penyelenggara, "createdAt")
            VALUES
                (gen_random_uuid()::TEXT, dw_tenant_id, first_siswa_id, '2026-08-20', 'Juara 1 LKS Otomotif', 'VOKASI', 'Tingkat Provinsi Jawa Timur', 'Juara 1', 'Dinas Pendidikan Jawa Timur', NOW()),
                (gen_random_uuid()::TEXT, dw_tenant_id, first_siswa_id, '2026-08-18', 'Juara 2 Kompetisi Robotik', 'TEKNOLOGI', 'Tingkat Kabupaten Malang', 'Juara 2', 'Politeknik Negeri Malang', NOW()),
                (gen_random_uuid()::TEXT, dw_tenant_id, first_siswa_id, '2026-08-15', 'Juara 3 MTQ Pelajar', 'KEAGAMAAN', 'Tingkat Kecamatan Kromengan', 'Juara 3', 'Kecamatan Kromengan', NOW());
        END IF;
    END;

    -- ========================================================================
    -- I. PENGUMUMAN TERBARU (Sesuai Gambar 1)
    -- ========================================================================
    DECLARE
        admin_user_id TEXT;
    BEGIN
        SELECT id INTO admin_user_id FROM users WHERE "tenantId" = dw_tenant_id LIMIT 1;
        IF admin_user_id IS NULL THEN
            SELECT id INTO admin_user_id FROM users LIMIT 1;
        END IF;

        IF admin_user_id IS NOT NULL THEN
            DELETE FROM pengumuman WHERE "tenantId" = dw_tenant_id;
            INSERT INTO pengumuman (id, "tenantId", judul, konten, jenis, "targetRole", "isPublished", "dibuatOleh", "createdAt", "updatedAt")
            VALUES
                (gen_random_uuid()::TEXT, dw_tenant_id, 'SKTP 28 Juli 2026 untuk Non ASN sudah mulai meluncur.', 'Pemberitahuan pencairan tunjangan profesi guru non ASN.', 'GTK', 'GURU', true, admin_user_id, '2026-08-25 10:00:00', NOW()),
                (gen_random_uuid()::TEXT, dw_tenant_id, 'Update Aplikasi GajiHub untuk Guru & Karyawan.', 'Mohon seluruh GTK memperbarui aplikasi payroll GajiHub versi 2.4.', 'KEUANGAN', 'GTK', true, admin_user_id, '2026-08-24 14:00:00', NOW()),
                (gen_random_uuid()::TEXT, dw_tenant_id, 'Kirab Tumpeng - Info Keamanan & Ketertiban Lingkungan.', 'Agenda tradisi perayaan HUT sekolah & HUT RI bersama warga Kromengan.', 'UMUM', 'SEMUA', true, admin_user_id, '2026-08-23 09:00:00', NOW());
        END IF;
    END;

END $$;
