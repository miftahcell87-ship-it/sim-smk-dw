-- ============================================================
-- SEED DATA TUGAS & PENILAIAN KBM LMS
-- SMKS Dharma Wanita Kromengan, Kab. Malang
-- ============================================================

DO $$
DECLARE
    dw_tenant_id TEXT := 'a1b2c3d4-e5f6-4a1b-8c2d-3e4f5a6b7c8d';
    tugas1_id TEXT := 'tugas-tbsm-001';
    tugas2_id TEXT := 'tugas-tkj-001';
    tugas3_id TEXT := 'tugas-indo-001';
    mapel_tbsm TEXT := 'mapel-tbsm-01';
    mapel_tkj TEXT := 'mapel-tkj-01';
    mapel_indo TEXT := 'mapel-indo-01';
    siswa_user_id TEXT;
    siswa_user_id2 TEXT;
BEGIN
    -- Pastikan mapel sudah ada
    INSERT INTO mata_pelajaran (id, "tenantId", kode, nama, kelompok, "jamPerMinggu", "isActive", "createdAt", "updatedAt")
    VALUES 
        (mapel_tbsm, dw_tenant_id, 'K-TBSM-01', 'Pemeliharaan Mesin Sepeda Motor (PMSM)', 'KEJURUAN_TBSM', 6, true, NOW(), NOW()),
        (mapel_tkj, dw_tenant_id, 'K-TKJ-01', 'Administrasi Infrastruktur Jaringan (AIJ)', 'KEJURUAN_TKJ', 6, true, NOW(), NOW()),
        (mapel_indo, dw_tenant_id, 'W-BINDO-01', 'Bahasa Indonesia Kejuruan', 'UMUM', 4, true, NOW(), NOW())
    ON CONFLICT ("tenantId", kode) DO UPDATE SET nama = EXCLUDED.nama;

    -- 1. Insert Tugas 1: TBSM
    INSERT INTO lms_tugas (id, "tenantId", "mapelId", judul, deskripsi, "fileUrl", deadline, "nilaiMax", "createdAt", "updatedAt")
    VALUES (
        tugas1_id,
        dw_tenant_id,
        mapel_tbsm,
        'Analisis Kode Kerusakan MIL 12 (Injektor Error) Honda Vario 125',
        'Lembar Kerja Praktik TBSM Bengkel SAS:\n1. Jelaskan urutan kedipan panjang dan pendek kode MIL 12 pada panel instrumen.\n2. Sebutkan langkah pengukuran tahanan koil injektor menggunakan multimeter digital (standar 11-13 ohm).\n3. Analisis dampak kerusakan injektor terhadap emisi gas buang dan performa akselerasi motor.\n4. Sertakan kesimpulan hasil praktikum di unit simulator bengkel.',
        'https://docs.smkdwkromengan.sch.id/modul/tbsm/pmsm-injeksi.pdf',
        NOW() + INTERVAL '7 days',
        100,
        NOW(),
        NOW()
    )
    ON CONFLICT (id) DO UPDATE SET 
        judul = EXCLUDED.judul,
        deskripsi = EXCLUDED.deskripsi,
        deadline = EXCLUDED.deadline;

    -- 2. Insert Tugas 2: TKJ
    INSERT INTO lms_tugas (id, "tenantId", "mapelId", judul, deskripsi, "fileUrl", deadline, "nilaiMax", "createdAt", "updatedAt")
    VALUES (
        tugas2_id,
        dw_tenant_id,
        mapel_tkj,
        'Rancang Bangun VLAN & InterVLAN Routing Mikrotik RouterOS v7',
        'Lembar Praktik Jaringan Komputer:\n1. Buat topologi 2 VLAN: VLAN 10 (Ruang Guru/TU) dan VLAN 20 (Lab CBT Siswa).\n2. Tuliskan baris CLI Mikrotik untuk konfigurasi /interface vlan, IP Address, dan DHCP Server.\n3. Jelaskan mekanisme filter firewall agar VLAN 20 tidak dapat mengakses server manajemen di VLAN 10.',
        'https://docs.smkdwkromengan.sch.id/modul/tkj/mikrotik-intervlan.pdf',
        NOW() + INTERVAL '5 days',
        100,
        NOW(),
        NOW()
    )
    ON CONFLICT (id) DO UPDATE SET 
        judul = EXCLUDED.judul,
        deskripsi = EXCLUDED.deskripsi,
        deadline = EXCLUDED.deadline;

    -- 3. Insert Tugas 3: Umum / Bahasa Indonesia
    INSERT INTO lms_tugas (id, "tenantId", "mapelId", judul, deskripsi, "fileUrl", deadline, "nilaiMax", "createdAt", "updatedAt")
    VALUES (
        tugas3_id,
        dw_tenant_id,
        mapel_indo,
        'Penyusunan Surat Penawaran Kerjasama TEFA Bengkel TBSM ke Industri',
        'Petunjuk Praktik Literasi Administrasi Industri:\n1. Susun draft surat dinas resmi penawaran kerjasama servis berkala sepeda motor untuk armada operasional mitra PT AHM / Bengkel AHASS.\n2. Gunakan format bahasa baku resmi, nomor surat standar SMK DW Kromengan, dan lampiran paket jasa servis.',
        NULL,
        NOW() + INTERVAL '3 days',
        100,
        NOW(),
        NOW()
    )
    ON CONFLICT (id) DO UPDATE SET 
        judul = EXCLUDED.judul,
        deskripsi = EXCLUDED.deskripsi,
        deadline = EXCLUDED.deadline;

    -- Cari user siswa untuk contoh submission
    SELECT "userId" INTO siswa_user_id FROM siswa WHERE "tenantId" = dw_tenant_id LIMIT 1;
    SELECT "userId" INTO siswa_user_id2 FROM siswa WHERE "tenantId" = dw_tenant_id OFFSET 1 LIMIT 1;

    -- Jika ada siswa, buat sample pengumpulan jawaban
    IF siswa_user_id IS NOT NULL THEN
        INSERT INTO lms_tugas_submission (id, "tugasId", "siswaId", "fileUrl", jawaban, nilai, komentar, "dinilaiOleh", "dinilaiAt", "submittedAt")
        VALUES (
            'sub-tbsm-001',
            tugas1_id,
            siswa_user_id,
            'https://storage.smkdwkromengan.sch.id/submissions/laporan_praktik_mil12.pdf',
            'Hasil Analisis Praktikum Injeksi PGM-FI:\n1. Kode MIL 12 terbaca 1 kedipan panjang (10) dan 2 kedipan pendek (2). Menunjukkan malfungsi rangkaian injektor.\n2. Hasil pengukuran tahanan injektor pada simulator menunjukkan 12.4 Ohm (sesuai standar manual servis Honda 11-13 Ohm).\n3. Tegangan input soket injektor ke ground terbaca 12.2V (tegangan baterai normal).\n4. Ditemukan kabel bodi warna merah muda/belang hitam terjepit rangka sehingga signal ground dari ECM terputus intermiten. Telah dilakukan perbaikan solderan kabel dan reset ECM. Mesin kembali normal langsam 1.500 RPM.',
            92.0,
            'Analisis sangat sistematis dan sesuai SOP bengkel resmi Astra Honda Motor. Pertahankan ketelitian pengetesan kontinuitas!',
            'Drs. Eko Prasetyo, M.T. (Kaprog TBSM)',
            NOW() - INTERVAL '1 hours',
            NOW() - INTERVAL '3 hours'
        )
        ON CONFLICT ("tugasId", "siswaId") DO UPDATE SET 
            jawaban = EXCLUDED.jawaban,
            nilai = EXCLUDED.nilai,
            komentar = EXCLUDED.komentar;
    END IF;

    IF siswa_user_id2 IS NOT NULL THEN
        INSERT INTO lms_tugas_submission (id, "tugasId", "siswaId", "fileUrl", jawaban, nilai, komentar, "dinilaiOleh", "dinilaiAt", "submittedAt")
        VALUES (
            'sub-tkj-001',
            tugas2_id,
            siswa_user_id2,
            NULL,
            'Konfigurasi VLAN Mikrotik RB750Gr3:\n/interface vlan add name=VLAN10-GURU vlan-id=10 interface=ether2\n/interface vlan add name=VLAN20-LAB vlan-id=20 interface=ether2\n/ip address add address=192.168.10.1/24 interface=VLAN10-GURU\n/ip address add address=192.168.20.1/24 interface=VLAN20-LAB\n/ip pool add name=pool-vlan20 ranges=192.168.20.10-192.168.20.250\n/ip dhcp-server add name=dhcp-lab interface=VLAN20-LAB address-pool=pool-vlan20 disabled=no\nFirewall Rule isolasi antar VLAN:\n/ip firewall filter add chain=forward src-address=192.168.20.0/24 dst-address=192.168.10.0/24 action=drop comment="Drop Lab to Guru"',
            NULL,
            NULL,
            NULL,
            NULL,
            NOW() - INTERVAL '45 minutes'
        )
        ON CONFLICT ("tugasId", "siswaId") DO UPDATE SET 
            jawaban = EXCLUDED.jawaban;
    END IF;

END $$;
