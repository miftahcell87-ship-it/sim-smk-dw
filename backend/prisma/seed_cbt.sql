-- ============================================================
-- SEED DATA CBT ONLINE EXAM ENGINE
-- SMKS Dharma Wanita Kromengan, Kab. Malang
-- ============================================================

DO $$
DECLARE
    dw_tenant_id TEXT := 'a1b2c3d4-e5f6-4a1b-8c2d-3e4f5a6b7c8d';
    mapel_tbsm_id TEXT := 'mapel-tbsm-01';
    mapel_tkj_id TEXT := 'mapel-tkj-01';
    mapel_indo_id TEXT := 'mapel-indo-01';
    ujian_pts_id TEXT := 'ujian-pts-dw-2026';
    soal_id1 TEXT := 'soal-cbt-001';
    soal_id2 TEXT := 'soal-cbt-002';
    soal_id3 TEXT := 'soal-cbt-003';
    soal_id4 TEXT := 'soal-cbt-004';
    soal_id5 TEXT := 'soal-cbt-005';
    soal_id6 TEXT := 'soal-cbt-006';
    soal_id7 TEXT := 'soal-cbt-007';
    soal_id8 TEXT := 'soal-cbt-008';
BEGIN
    -- 1. Insert/Update Mata Pelajaran
    INSERT INTO mata_pelajaran (id, "tenantId", kode, nama, kelompok, "jamPerMinggu", "isActive", "createdAt", "updatedAt")
    VALUES 
        (mapel_tbsm_id, dw_tenant_id, 'K-TBSM-01', 'Pemeliharaan Mesin Sepeda Motor (PMSM)', 'KEJURUAN_TBSM', 6, true, NOW(), NOW()),
        (mapel_tkj_id, dw_tenant_id, 'K-TKJ-01', 'Administrasi Infrastruktur Jaringan (AIJ)', 'KEJURUAN_TKJ', 6, true, NOW(), NOW()),
        (mapel_indo_id, dw_tenant_id, 'W-BINDO-01', 'Bahasa Indonesia Kejuruan', 'UMUM', 4, true, NOW(), NOW())
    ON CONFLICT ("tenantId", kode) DO UPDATE SET nama = EXCLUDED.nama;

    -- 2. Insert Bank Soal SMK
    INSERT INTO bank_soal (id, "tenantId", "mapelId", pertanyaan, "tipeSoal", "opsiA", "opsiB", "opsiC", "opsiD", "opsiE", "jawabanBenar", bobot, tingkat, pembahasan, kd, "createdAt", "updatedAt")
    VALUES
        (
            soal_id1,
            dw_tenant_id,
            mapel_tkj_id,
            'Protokol jaringan apa yang beroperasi pada layer Transport OSI model yang bersifat connection-oriented dan menjamin pengiriman paket data tanpa kehilangan (lossless)?',
            'PILIHAN_GANDA',
            'User Datagram Protocol (UDP)',
            'Transmission Control Protocol (TCP)',
            'Internet Protocol (IP)',
            'Address Resolution Protocol (ARP)',
            'Internet Control Message Protocol (ICMP)',
            'B',
            1.0,
            'XI',
            'TCP adalah connection-oriented protocol dengan three-way handshake (SYN, SYN-ACK, ACK) yang menjamin reliabilitas.',
            '3.1 Dasar Jaringan Komputer',
            NOW(),
            NOW()
        ),
        (
            soal_id2,
            dw_tenant_id,
            mapel_tbsm_id,
            'Pada sistem injeksi bahan bakar elektronik sepeda motor (PGM-FI), sensor apa yang bertugas mendeteksi sudut pembukaan katup gas untuk menentukan suplai bahan bakar utama?',
            'PILIHAN_GANDA',
            'Throttle Position Sensor (TPS)',
            'Engine Oil Temperature (EOT)',
            'Manifold Absolute Pressure (MAP)',
            'Oxygen Sensor (O2 Sensor)',
            'Crankshaft Position Sensor (CKP)',
            'A',
            1.0,
            'XI',
            'TPS mendeteksi derajat bukaan katup gas untuk menginformasikan ECM/ECU berapa banyak udara yang masuk.',
            '3.2 Sistem Injeksi Sepeda Motor',
            NOW(),
            NOW()
        ),
        (
            soal_id3,
            dw_tenant_id,
            mapel_tkj_id,
            'Perintah Terminal CLI pada Mikrotik RouterOS untuk menampilkan konfigurasi tabel routing aktif secara rinci adalah?',
            'PILIHAN_GANDA',
            '/ip address print',
            '/interface ethernet print',
            '/system reboot',
            '/ip route print',
            '/ping 8.8.8.8',
            'D',
            1.0,
            'XII',
            'Perintah /ip route print menampilkan daftar default gateway, static route, dan dynamic route aktif.',
            '3.4 Routing Statis & Dinamis',
            NOW(),
            NOW()
        ),
        (
            soal_id4,
            dw_tenant_id,
            mapel_tbsm_id,
            'Berapakah standar momen pengencangan (torsi) mur as roda belakang pada sepeda motor matic Honda Vario / Beat 110-125cc?',
            'PILIHAN_GANDA',
            '45 Nm',
            '108 Nm',
            '78 Nm',
            '135 Nm',
            '24 Nm',
            'B',
            1.0,
            'X',
            'Standar torsi pengencangan mur as roda belakang matic Honda adalah 108 - 118 N.m untuk keamanan berkendara.',
            '3.5 Servis Rangka & CVT',
            NOW(),
            NOW()
        ),
        (
            soal_id5,
            dw_tenant_id,
            mapel_tkj_id,
            'Teknologi pengkabelan serat optik yang menggunakan prinsip pantulan cahaya total melalui inti kaca silika murni disebut?',
            'PILIHAN_GANDA',
            'Twisted Pair Cable',
            'Coaxial Cable',
            'Fiber Optic (Kabel Serat Optik)',
            'Wireless Microwaves',
            'Shielded Twisted Pair',
            'C',
            1.0,
            'XI',
            'Fiber Optic mentransmisikan data kecepatan gigabit dalam bentuk pulsa cahaya melalui serat kaca.',
            '3.6 Media Transmisi Fiber Optik',
            NOW(),
            NOW()
        ),
        (
            soal_id6,
            dw_tenant_id,
            mapel_tbsm_id,
            'Gejala mesin motor matic yang bergetar hebat (gredek) pada putaran awal gas rendah biasanya disebabkan oleh?',
            'PILIHAN_GANDA',
            'Busi mati',
            'Kampas ganda dan mangkok kopling CVT kotor atau aus',
            'Tekanan angin ban kurang',
            'Lampu utama redup',
            'Koil bocor',
            'B',
            1.0,
            'XI',
            'Debu kampas ganda yang menumpuk di rumah kopling CVT menimbulkan slip sesaat sehingga timbul getaran gredek.',
            '3.7 Sistem Pemindah Tenaga Otomatis (CVT)',
            NOW(),
            NOW()
        ),
        (
            soal_id7,
            dw_tenant_id,
            mapel_tkj_id,
            'Di antara kelas alamat IP IPv4 berikut, subnet mask default untuk IP Address 192.168.1.1 (Kelas C) adalah?',
            'PILIHAN_GANDA',
            '255.0.0.0',
            '255.255.0.0',
            '255.255.255.0',
            '255.255.255.255',
            '255.240.0.0',
            'C',
            1.0,
            'X',
            'IP Kelas C memiliki network prefix /24 dengan subnet mask default 255.255.255.0.',
            '3.1 Pengalamatan IPv4 Subnetting',
            NOW(),
            NOW()
        ),
        (
            soal_id8,
            dw_tenant_id,
            mapel_indo_id,
            'Ciri khas teks prosedur kompleks yang sering digunakan dalam panduan servis SOP bengkel dan laboratorium adalah?',
            'PILIHAN_GANDA',
            'Menggunakan kalimat perintah (imperatif) yang runtut dan kata kerja aktif',
            'Menggunakan majas personifikasi',
            'Berisi opini pribadi penulis',
            'Menggunakan alur kilas balik (flashback)',
            'Disertai dialog fiksi antar tokoh',
            'A',
            1.0,
            'X',
            'Teks prosedur SOP kejuruan menggunakan konjungsi temporal, verba material, dan kalimat instruksional imperatif.',
            '3.8 Teks Prosedur Vokasi',
            NOW(),
            NOW()
        )
    ON CONFLICT (id) DO UPDATE SET
        pertanyaan = EXCLUDED.pertanyaan,
        "opsiA" = EXCLUDED."opsiA",
        "opsiB" = EXCLUDED."opsiB",
        "opsiC" = EXCLUDED."opsiC",
        "opsiD" = EXCLUDED."opsiD",
        "opsiE" = EXCLUDED."opsiE",
        "jawabanBenar" = EXCLUDED."jawabanBenar";

    -- 3. Insert Ujian Aktif
    INSERT INTO ujian (id, "tenantId", judul, jenis, "mapelId", "tanggalMulai", "tanggalSelesai", durasi, "acakSoal", "acakOpsi", "tampilNilai", "nilaiMinimum", "targetRombel", "createdAt", "updatedAt")
    VALUES (
        ujian_pts_id,
        dw_tenant_id,
        'Penilaian Tengah Semester (PTS) Kejuruan Terpadu SMKS DW',
        'PTS',
        mapel_tkj_id,
        NOW() - INTERVAL '1 day',
        NOW() + INTERVAL '30 days',
        90,
        true,
        true,
        true,
        75.0,
        'SEMUA_ROMBEL',
        NOW(),
        NOW()
    ) ON CONFLICT (id) DO UPDATE SET
        judul = EXCLUDED.judul,
        durasi = EXCLUDED.durasi,
        "tanggalSelesai" = EXCLUDED."tanggalSelesai";

    -- 4. Hubungkan Ujian dengan 8 Soal
    INSERT INTO ujian_soal (id, "ujianId", "bankSoalId", urutan)
    VALUES
        (gen_random_uuid()::TEXT, ujian_pts_id, soal_id1, 1),
        (gen_random_uuid()::TEXT, ujian_pts_id, soal_id2, 2),
        (gen_random_uuid()::TEXT, ujian_pts_id, soal_id3, 3),
        (gen_random_uuid()::TEXT, ujian_pts_id, soal_id4, 4),
        (gen_random_uuid()::TEXT, ujian_pts_id, soal_id5, 5),
        (gen_random_uuid()::TEXT, ujian_pts_id, soal_id6, 6),
        (gen_random_uuid()::TEXT, ujian_pts_id, soal_id7, 7),
        (gen_random_uuid()::TEXT, ujian_pts_id, soal_id8, 8)
    ON CONFLICT DO NOTHING;

    RAISE NOTICE 'CBT Data Seeding Selesai: 3 Mapel, 8 Soal Vokasi, 1 Ujian PTS Aktif.';
END $$;
