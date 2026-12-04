-- ============================================================
-- SEED DATA TENANT: DEMOAPP (LENGKAP SEMUA 32 ROLE)
-- Kode Tenant: DEMOAPP
-- Tenant ID: d3m04pp1-0000-4000-8000-000000000001
-- Password Semua Akun: password123
-- ============================================================

DO $$
DECLARE
    demo_tenant_id TEXT := 'd3m04pp1-0000-4000-8000-000000000001';
    pwd_hash TEXT := '$2b$12$dcWb1JsFsXLe.BgiiYA3yeYzJpqMs4WdLpBGGC8WN08gH7/tNmNl.'; -- password123
    
    -- Specific User IDs for relational profiles
    uid_siswa TEXT := 'd3m04pp1-u001-4000-8000-000000000031';
    uid_ortu TEXT := 'd3m04pp1-u001-4000-8000-000000000030';
    uid_guru TEXT := 'd3m04pp1-u001-4000-8000-000000000014';
    uid_walikelas TEXT := 'd3m04pp1-u001-4000-8000-000000000015';
    uid_kepsek TEXT := 'd3m04pp1-u001-4000-8000-000000000003';
    uid_market TEXT := 'd3m04pp1-u001-4000-8000-000000000027';
    
    siswa_id TEXT := 'd3m04pp1-s001-4000-8000-000000000001';
    ortu_id TEXT := 'd3m04pp1-o001-4000-8000-000000000001';
    gtk_guru_id TEXT := 'd3m04pp1-g001-4000-8000-000000000014';
    gtk_walikelas_id TEXT := 'd3m04pp1-g001-4000-8000-000000000015';
    gtk_kepsek_id TEXT := 'd3m04pp1-g001-4000-8000-000000000003';
BEGIN
    -- 1. Insert/Update Tenant demoapp
    INSERT INTO tenants (id, kode, nama, npsn, alamat, kota, provinsi, telepon, email, website, logo, "isActive", "createdAt", "updatedAt")
    VALUES (
        demo_tenant_id,
        'DEMOAPP',
        'SMK Demo App Indonesia',
        '99887766',
        'Jl. Pendidikan Kejuruan Digital Terpadu No. 1',
        'Jakarta',
        'DKI Jakarta',
        '(021) 77889900',
        'demo@demoapp.sch.id',
        'https://demoapp.sch.id',
        'https://smk.wifiku.site/uploads/smk_dw_kromengan.png',
        true,
        NOW(),
        NOW()
    ) ON CONFLICT (kode) DO UPDATE SET
        nama = EXCLUDED.nama,
        npsn = EXCLUDED.npsn,
        alamat = EXCLUDED.alamat,
        kota = EXCLUDED.kota,
        provinsi = EXCLUDED.provinsi,
        telepon = EXCLUDED.telepon,
        email = EXCLUDED.email,
        website = EXCLUDED.website,
        logo = EXCLUDED.logo,
        "isActive" = true;

    -- 2. Tenant Configurations (Geofencing GPS & Jam Masuk)
    INSERT INTO tenant_configs (id, "tenantId", key, value, "createdAt", "updatedAt")
    VALUES
        (gen_random_uuid()::TEXT, demo_tenant_id, 'LATITUDE_SEKOLAH', '-6.2088', NOW(), NOW()),
        (gen_random_uuid()::TEXT, demo_tenant_id, 'LONGITUDE_SEKOLAH', '106.8456', NOW(), NOW()),
        (gen_random_uuid()::TEXT, demo_tenant_id, 'RADIUS_ABSENSI_METER', '50000', NOW(), NOW()),
        (gen_random_uuid()::TEXT, demo_tenant_id, 'JAM_MASUK_MAKSIMAL', '07:15', NOW(), NOW()),
        (gen_random_uuid()::TEXT, demo_tenant_id, 'JAM_PULANG_MINIMAL', '15:30', NOW(), NOW())
    ON CONFLICT ("tenantId", key) DO UPDATE SET value = EXCLUDED.value;

    -- 3. Tahun Ajaran & Program Keahlian & Rombel
    INSERT INTO tahun_ajaran (id, "tenantId", tahun, semester, "isAktif", "tanggalMulai", "tanggalSelesai", "createdAt", "updatedAt")
    VALUES ('ta-demo-2026', demo_tenant_id, '2026/2027', 'GANJIL', true, '2026-07-15', '2026-12-20', NOW(), NOW())
    ON CONFLICT (id) DO UPDATE SET "isAktif" = true;

    INSERT INTO program_keahlian (id, "tenantId", kode, nama, bidang, "createdAt", "updatedAt")
    VALUES
        ('prog-demo-tkj', demo_tenant_id, 'TKJ', 'Teknik Komputer & Jaringan', 'Teknologi Informasi & Komunikasi', NOW(), NOW()),
        ('prog-demo-tsm', demo_tenant_id, 'TBSM', 'Teknik & Bisnis Sepeda Motor', 'Teknologi & Rekayasa', NOW(), NOW())
    ON CONFLICT (id) DO NOTHING;

    INSERT INTO rombel (id, "tenantId", nama, tingkat, "programKeahlianId", "tahunAjaranId", "createdAt", "updatedAt")
    VALUES
        ('rombel-demo-tkj', demo_tenant_id, 'XII TKJ 1', 12, 'prog-demo-tkj', 'ta-demo-2026', NOW(), NOW()),
        ('rombel-demo-tsm', demo_tenant_id, 'XII TBSM 1', 12, 'prog-demo-tsm', 'ta-demo-2026', NOW(), NOW())
    ON CONFLICT (id) DO NOTHING;

    -- 4. INSERT SEMUA 32 ROLE USERS
    INSERT INTO users (id, "tenantId", username, password, nama, email, role, "isActive", "createdAt", "updatedAt")
    VALUES
        ('d3m04pp1-u001-4000-8000-000000000001', demo_tenant_id, 'superadmin.demo', pwd_hash, 'Super Administrator Demo', 'superadmin@demoapp.sch.id', 'SUPER_ADMIN', true, NOW(), NOW()),
        ('d3m04pp1-u001-4000-8000-000000000002', demo_tenant_id, 'admin.demo', pwd_hash, 'Admin Sekolah Demo', 'admin@demoapp.sch.id', 'ADMIN_SEKOLAH', true, NOW(), NOW()),
        (uid_kepsek, demo_tenant_id, 'kepsek.demo', pwd_hash, 'Dr. H. Bambang Subagyo, M.Pd. (Kepala Sekolah)', 'kepsek@demoapp.sch.id', 'KEPALA_SEKOLAH', true, NOW(), NOW()),
        ('d3m04pp1-u001-4000-8000-000000000004', demo_tenant_id, 'kurikulum.demo', pwd_hash, 'Ahmad Fauzan, M.Pd. (Waka Kurikulum)', 'kurikulum@demoapp.sch.id', 'WAKA_KURIKULUM', true, NOW(), NOW()),
        ('d3m04pp1-u001-4000-8000-000000000005', demo_tenant_id, 'kesiswaan.demo', pwd_hash, 'Rahmat Hidayat, S.Pd. (Waka Kesiswaan)', 'kesiswaan@demoapp.sch.id', 'WAKA_KESISWAAN', true, NOW(), NOW()),
        ('d3m04pp1-u001-4000-8000-000000000006', demo_tenant_id, 'sarpras.demo', pwd_hash, 'Dedi Gunawan, S.T. (Waka Sarpras)', 'sarpras@demoapp.sch.id', 'WAKA_SARPRAS', true, NOW(), NOW()),
        ('d3m04pp1-u001-4000-8000-000000000007', demo_tenant_id, 'humas.demo', pwd_hash, 'Siti Rahmawati, M.M. (Waka Hubin & Humas)', 'humas@demoapp.sch.id', 'WAKA_HUMAS', true, NOW(), NOW()),
        ('d3m04pp1-u001-4000-8000-000000000008', demo_tenant_id, 'ktu.demo', pwd_hash, 'Dra. Hj. Tri Wahyuni (Kepala TU)', 'ktu@demoapp.sch.id', 'KTU', true, NOW(), NOW()),
        ('d3m04pp1-u001-4000-8000-000000000009', demo_tenant_id, 'staftu.demo', pwd_hash, 'Maya Anggraeni, A.Md. (Staf TU)', 'staftu@demoapp.sch.id', 'STAF_TU', true, NOW(), NOW()),
        ('d3m04pp1-u001-4000-8000-000000000010', demo_tenant_id, 'bendahara.demo', pwd_hash, 'Ratna Dewi, S.E. (Bendahara Sekolah)', 'bendahara@demoapp.sch.id', 'BENDAHARA', true, NOW(), NOW()),
        ('d3m04pp1-u001-4000-8000-000000000011', demo_tenant_id, 'operator.demo', pwd_hash, 'Fajar Nugraha, S.Kom. (Operator Dapodik)', 'operator@demoapp.sch.id', 'OPERATOR', true, NOW(), NOW()),
        ('d3m04pp1-u001-4000-8000-000000000012', demo_tenant_id, 'kaprogtsm.demo', pwd_hash, 'Hadi Suwito, S.T. (Kaprog Otomotif TBSM)', 'kaprogtsm@demoapp.sch.id', 'KAPROG_TSM', true, NOW(), NOW()),
        ('d3m04pp1-u001-4000-8000-000000000013', demo_tenant_id, 'kaprogtkj.demo', pwd_hash, 'Arif Wicaksono, M.Kom. (Kaprog Komputer TKJ)', 'kaprogtkj@demoapp.sch.id', 'KAPROG_TKJ', true, NOW(), NOW()),
        (uid_guru, demo_tenant_id, 'guru.demo', pwd_hash, 'Budi Santoso, S.Pd. (Guru Produktif)', 'guru@demoapp.sch.id', 'GURU', true, NOW(), NOW()),
        (uid_walikelas, demo_tenant_id, 'walikelas.demo', pwd_hash, 'Agus Setiawan, S.Pd. (Wali Kelas XII)', 'walikelas@demoapp.sch.id', 'WALI_KELAS', true, NOW(), NOW()),
        ('d3m04pp1-u001-4000-8000-000000000016', demo_tenant_id, 'koordinatorbk.demo', pwd_hash, 'Dra. Hj. Sri Wahyuni, M.Psi. (Koord BK)', 'koordinatorbk@demoapp.sch.id', 'KOORDINATOR_BK', true, NOW(), NOW()),
        ('d3m04pp1-u001-4000-8000-000000000017', demo_tenant_id, 'gurubk.demo', pwd_hash, 'Dewi Kartika, S.Psi. (Guru Konselor BK)', 'bk@demoapp.sch.id', 'GURU_BK', true, NOW(), NOW()),
        ('d3m04pp1-u001-4000-8000-000000000018', demo_tenant_id, 'bengkel.demo', pwd_hash, 'Ir. Joko Susilo (Kepala Bengkel Motor)', 'bengkel@demoapp.sch.id', 'KEPALA_BENGKEL', true, NOW(), NOW()),
        ('d3m04pp1-u001-4000-8000-000000000019', demo_tenant_id, 'labipas.demo', pwd_hash, 'Nurul Hidayati, S.Si. (Kepala Lab IPAS)', 'labipas@demoapp.sch.id', 'KEPALA_LAB_IPAS', true, NOW(), NOW()),
        ('d3m04pp1-u001-4000-8000-000000000020', demo_tenant_id, 'labkomputer.demo', pwd_hash, 'Rian Pratama, M.Kom. (Kepala Lab Komputer)', 'labkomputer@demoapp.sch.id', 'KEPALA_LAB_KOMPUTER', true, NOW(), NOW()),
        ('d3m04pp1-u001-4000-8000-000000000021', demo_tenant_id, 'laboran.demo', pwd_hash, 'Roni Hermawan, A.Md.T. (Teknisi Laboran)', 'laboran@demoapp.sch.id', 'TEKNISI_LABORAN', true, NOW(), NOW()),
        ('d3m04pp1-u001-4000-8000-000000000022', demo_tenant_id, 'perpus.demo', pwd_hash, 'Sri Rahayu, S.I.Pust. (Kepala Perpustakaan)', 'perpus@demoapp.sch.id', 'KEPALA_PERPUSTAKAAN', true, NOW(), NOW()),
        ('d3m04pp1-u001-4000-8000-000000000023', demo_tenant_id, 'petugasperpus.demo', pwd_hash, 'Anita Larasati, S.Hum. (Petugas Perpus)', 'petugasperpus@demoapp.sch.id', 'PETUGAS_PERPUSTAKAAN', true, NOW(), NOW()),
        ('d3m04pp1-u001-4000-8000-000000000024', demo_tenant_id, 'satpam.demo', pwd_hash, 'Bambang Supriyanto (Kepala Satpam)', 'satpam@demoapp.sch.id', 'SATPAM', true, NOW(), NOW()),
        ('d3m04pp1-u001-4000-8000-000000000025', demo_tenant_id, 'uks.demo', pwd_hash, 'Ns. Fitri Handayani, S.Kep. (Tenaga Medis UKS)', 'uks@demoapp.sch.id', 'PETUGAS_UKS', true, NOW(), NOW()),
        ('d3m04pp1-u001-4000-8000-000000000026', demo_tenant_id, 'kantin.demo', pwd_hash, 'Ibu Siti Aminah (Kantin Sehat Sekolah)', 'kantin@demoapp.sch.id', 'PETUGAS_KANTIN', true, NOW(), NOW()),
        (uid_market, demo_tenant_id, 'marketplace.demo', pwd_hash, 'Dina Marlina, S.E. (Pengelola TEFA Mart)', 'market@demoapp.sch.id', 'PETUGAS_MARKETPLACE', true, NOW(), NOW()),
        ('d3m04pp1-u001-4000-8000-000000000028', demo_tenant_id, 'sopir.demo', pwd_hash, 'Pak Joko Susilo (Sopir Bus Operasional)', 'sopir@demoapp.sch.id', 'SOPIR', true, NOW(), NOW()),
        ('d3m04pp1-u001-4000-8000-000000000029', demo_tenant_id, 'kebersihan.demo', pwd_hash, 'Pak Sutrisno (Koordinator Kebersihan)', 'kebersihan@demoapp.sch.id', 'PETUGAS_KEBERSIHAN', true, NOW(), NOW()),
        (uid_ortu, demo_tenant_id, 'ortu.demo', pwd_hash, 'Bpk. Santoso (Wali Murid)', 'ortu@demoapp.sch.id', 'ORANG_TUA', true, NOW(), NOW()),
        (uid_siswa, demo_tenant_id, 'siswa.demo', pwd_hash, 'Muhammad Rizky Pratama (Siswa Teladan)', 'siswa@demoapp.sch.id', 'SISWA', true, NOW(), NOW()),
        ('d3m04pp1-u001-4000-8000-000000000032', demo_tenant_id, 'alumni.demo', pwd_hash, 'Rian Hidayat, A.Md. (Alumni Bekerja di Industri)', 'alumni@demoapp.sch.id', 'ALUMNI', true, NOW(), NOW())
    ON CONFLICT ("tenantId", username) DO UPDATE SET
        password = EXCLUDED.password,
        nama = EXCLUDED.nama,
        email = EXCLUDED.email,
        role = EXCLUDED.role,
        "isActive" = true;

    -- 5. Profil Siswa
    INSERT INTO siswa (
        id, "tenantId", "userId", nis, nisn, nik, "namaLengkap",
        "tempatLahir", "tanggalLahir", "jenisKelamin", agama,
        alamat, rt, rw, kelurahan, kecamatan, kota, provinsi, "kodePos",
        telepon, email, "asalSekolah", "namaAyah", "namaIbu", "teleponOrtu",
        "pekerjaanAyah", "pekerjaanIbu", "penghasilanOrtu", "golonganDarah",
        "tinggiBadan", "beratBadan", "statusSiswa", "isActive", "rombelId", "programKeahlianId",
        "createdAt", "updatedAt"
    ) VALUES (
        siswa_id,
        demo_tenant_id,
        uid_siswa,
        '2026001',
        '0079998881',
        '3275010101080001',
        'Muhammad Rizky Pratama',
        'Jakarta',
        '2008-05-12',
        'LAKI_LAKI',
        'ISLAM',
        'Jl. Melati Indah No. 15',
        '03',
        '05',
        'Cilandak Barat',
        'Cilandak',
        'Jakarta Selatan',
        'DKI Jakarta',
        '12430',
        '081299887766',
        'siswa@demoapp.sch.id',
        'SMP Negeri 1 Jakarta',
        'Bpk. Santoso',
        'Ibu Sulastri',
        '081211223344',
        'Wiraswasta / Pemilik Bengkel',
        'Ibu Rumah Tangga',
        'Rp 5.000.000 - Rp 10.000.000',
        'O',
        170.0,
        60.0,
        'AKTIF',
        true,
        'rombel-demo-tkj',
        'prog-demo-tkj',
        NOW(),
        NOW()
    ) ON CONFLICT (id) DO UPDATE SET
        nis = EXCLUDED.nis,
        nisn = EXCLUDED.nisn,
        "namaLengkap" = EXCLUDED."namaLengkap",
        "statusSiswa" = 'AKTIF',
        "isActive" = true;

    -- 6. Profil Orang Tua & Relasi Orang Tua Siswa
    INSERT INTO orang_tua (id, "tenantId", "userId", nama, hubungan, nik, telepon, email, pekerjaan, penghasilan, alamat, "createdAt", "updatedAt")
    VALUES (
        ortu_id,
        demo_tenant_id,
        uid_ortu,
        'Bpk. Santoso',
        'AYAH',
        '3275010101700001',
        '081211223344',
        'ortu@demoapp.sch.id',
        'Wiraswasta',
        'Rp 7.500.000',
        'Jl. Melati Indah No. 15, Jakarta Selatan',
        NOW(),
        NOW()
    ) ON CONFLICT (id) DO UPDATE SET
        nama = EXCLUDED.nama,
        telepon = EXCLUDED.telepon;

    INSERT INTO orang_tua_siswa (id, "orangTuaId", "siswaId", "createdAt")
    VALUES (gen_random_uuid()::TEXT, ortu_id, siswa_id, NOW())
    ON CONFLICT DO NOTHING;

    -- 7. Profil GTK (Guru, Wali Kelas, Kepala Sekolah)
    INSERT INTO gtk (
        id, "tenantId", "userId", nip, nuptk, nik, "namaLengkap",
        "tempatLahir", "tanggalLahir", "jenisKelamin", agama,
        alamat, telepon, email, "pendidikanTerakhir", jurusan, universitas, "tahunLulus",
        "statusKepegawaian", jabatan, "bidangKeahlian", sertifikasi, "isActive", "createdAt", "updatedAt"
    ) VALUES
        (gtk_guru_id, demo_tenant_id, uid_guru, '198501012010011001', '1234567890123456', '3275010101850001', 'Budi Santoso, S.Pd.', 'Bandung', '1985-01-01', 'LAKI_LAKI', 'ISLAM', 'Jl. Sukajadi No. 10', '081234567801', 'guru@demoapp.sch.id', 'S1', 'Pendidikan Teknik Informatika', 'Universitas Pendidikan Indonesia', 2008, 'PNS', 'Guru Produktif IT & Jaringan', 'Jaringan Komputer & Cloud', true, true, NOW(), NOW()),
        (gtk_walikelas_id, demo_tenant_id, uid_walikelas, '198702022012011002', '2345678901234567', '3275010202870002', 'Agus Setiawan, S.Pd.', 'Jakarta', '1987-02-02', 'LAKI_LAKI', 'ISLAM', 'Jl. Kemang Timur No. 4', '081234567802', 'walikelas@demoapp.sch.id', 'S1', 'Pendidikan Teknik Mesin', 'Universitas Negeri Jakarta', 2010, 'PNS', 'Wali Kelas XII TKJ 1', 'Mekanika & Kejuruan', true, true, NOW(), NOW()),
        (gtk_kepsek_id, demo_tenant_id, uid_kepsek, '197503031998011003', '3456789012345678', '3275010303750003', 'Dr. H. Bambang Subagyo, M.Pd.', 'Semarang', '1975-03-03', 'LAKI_LAKI', 'ISLAM', 'Jl. Menteng Raya No. 9', '081234567803', 'kepsek@demoapp.sch.id', 'S3', 'Manajemen Pendidikan Kejuruan', 'Universitas Negeri Yogyakarta', 2015, 'PNS', 'Kepala Sekolah', 'Leadership Vokasi & Akreditasi', true, true, NOW(), NOW())
    ON CONFLICT (id) DO UPDATE SET
        "namaLengkap" = EXCLUDED."namaLengkap",
        jabatan = EXCLUDED.jabatan;

    -- Update Wali Kelas pada Rombel
    UPDATE rombel SET "waliKelasId" = gtk_walikelas_id WHERE id = 'rombel-demo-tkj';

    -- 8. E-Wallet Akun untuk Semua Pengguna Demo (Saldo Default Rp 250.000)
    INSERT INTO ewallet_akun (id, "tenantId", "userId", saldo, "createdAt", "updatedAt")
    SELECT gen_random_uuid()::TEXT, u."tenantId", u.id, 250000, NOW(), NOW()
    FROM users u
    LEFT JOIN ewallet_akun e ON e."userId" = u.id
    WHERE e.id IS NULL AND u."tenantId" = demo_tenant_id;

    -- 9. Kantin & Menu Sehat
    INSERT INTO kantin (id, "tenantId", nama, pemilik, "isActive", "createdAt")
    VALUES ('kantin-demo-01', demo_tenant_id, 'Kantin Sehat Vokasi Demo', 'Ibu Siti Aminah', true, NOW())
    ON CONFLICT (id) DO NOTHING;

    INSERT INTO kantin_menu (id, "kantinId", nama, kategori, harga, stok, foto, "isAvailable", kalori, "createdAt", "updatedAt")
    VALUES
        ('menu-demo-01', 'kantin-demo-01', 'Nasi Ayam Geprek Sambal Matah', 'Makanan Utama', 13000, 30, 'https://images.unsplash.com/photo-1572656631137-7935297eff55?auto=format&fit=crop&w=400&q=80', true, 420, NOW(), NOW()),
        ('menu-demo-02', 'kantin-demo-01', 'Jus Jeruk Murni Dingin Segar', 'Minuman', 6000, 50, 'https://images.unsplash.com/photo-1613478223719-2ab802602423?auto=format&fit=crop&w=400&q=80', true, 110, NOW(), NOW()),
        ('menu-demo-03', 'kantin-demo-01', 'Roti Bakar Keju Cokelat TEFA', 'Snack', 8000, 25, 'https://images.unsplash.com/photo-1509440159596-0249088772ff?auto=format&fit=crop&w=400&q=80', true, 260, NOW(), NOW())
    ON CONFLICT (id) DO NOTHING;

    -- 10. Buku Perpustakaan Digital
    INSERT INTO perpus_buku (id, "tenantId", isbn, judul, pengarang, penerbit, "tahunTerbit", kategori, "subKategori", rak, "jumlahTotal", "jumlahTersedia", cover, deskripsi, "createdAt", "updatedAt")
    VALUES
        ('buku-demo-01', demo_tenant_id, '978-602-05-9901-1', 'Arsitektur Jaringan Cloud & Server Enterprise', 'Ir. Wahyu Pratama', 'Informatika Press', 2026, 'TEKNOLOGI', 'TKJ', 'RAK-TIK-01', 10, 8, 'https://images.unsplash.com/photo-1544716278-ca5e3f4abd8c?auto=format&fit=crop&w=400&q=80', 'Buku panduan implementasi jaringan modern Mikrotik, Cisco, dan Linux Server.', NOW(), NOW()),
        ('buku-demo-02', demo_tenant_id, '978-602-05-9902-2', 'Sistem Injeksi Otomotif & ECU Tuning Modern', 'Drs. Hendro Wibowo', 'Erlangga Vokasi', 2025, 'OTOMOTIF', 'TBSM', 'RAK-OTO-02', 12, 11, 'https://images.unsplash.com/photo-1486312338219-ce68d2c6f44d?auto=format&fit=crop&w=400&q=80', 'Bedah tuntas injeksi motor modern, kalibrasi sensor throttle, dan tune-up ECU.', NOW(), NOW())
    ON CONFLICT (id) DO NOTHING;

    -- 11. Marketplace TEFA Toko & Produk
    INSERT INTO marketplace_toko (id, "tenantId", "pemilikId", nama, deskripsi, rating, "totalPenjualan", "isActive", "createdAt", "updatedAt")
    VALUES ('toko-demo-tefa', demo_tenant_id, uid_market, 'Teaching Factory (TEFA) Mart Demo', 'Produk dan jasa karya siswa kejuruan terpercaya.', 4.9, 88, true, NOW(), NOW())
    ON CONFLICT (id) DO NOTHING;

    INSERT INTO marketplace_kategori (id, "tenantId", nama, icon, deskripsi, urutan, "isActive", "createdAt")
    VALUES
        ('kat-demo-01', demo_tenant_id, 'Jasa Servis Motor & Bengkel', 'build', 'Layanan bengkel motor TEFA dan servis berkala', 1, true, NOW()),
        ('kat-demo-02', demo_tenant_id, 'Produk IT & Elektronik', 'computer', 'Kabel LAN, flashdisk, dan aksesori laptop', 2, true, NOW())
    ON CONFLICT (id) DO NOTHING;

    INSERT INTO marketplace_produk (id, "tenantId", "tokoId", "kategoriId", nama, deskripsi, harga, stok, satuan, tipe, status, "createdAt", "updatedAt")
    VALUES
        ('prod-demo-01', demo_tenant_id, 'toko-demo-tefa', 'kat-demo-01', 'Servis Ringan Sepeda Motor + Ganti Oli MPX', 'Paket tune-up, cek rem, dan kuras oli mesin.', 55000, 30, 'Paket', 'JASA', 'APPROVED', NOW(), NOW()),
        ('prod-demo-02', demo_tenant_id, 'toko-demo-tefa', 'kat-demo-02', 'Kabel LAN Cat6 Crimping Presisi 5 Meter', 'Kabel jaringan UTP Cat6 siap pakai untuk lab komputer.', 25000, 40, 'Pcs', 'PRODUK', 'APPROVED', NOW(), NOW())
    ON CONFLICT (id) DO NOTHING;

    -- 12. Pengumuman Resmi Sekolah
    INSERT INTO pengumuman (id, "tenantId", judul, konten, "authorId", "targetRole", "isPinned", "createdAt", "updatedAt")
    VALUES (
        gen_random_uuid()::TEXT,
        demo_tenant_id,
        'Selamat Datang di Portal Terpadu Demo App',
        'Aplikasi SIM-SMK terpadu mencakup 30 modul dan 32 role operasional sekolah. Anda dapat login menggunakan seluruh akun demo yang tersedia dengan password: password123.',
        uid_kepsek,
        'ALL',
        true,
        NOW(),
        NOW()
    ) ON CONFLICT DO NOTHING;

END $$;
