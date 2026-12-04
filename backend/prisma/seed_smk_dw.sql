-- SEED DATA SMKS DHARMA WANITA KROMENGAN
-- NPSN: 20517715, Malang, Jawa Timur

DO $$
DECLARE
    dw_tenant_id TEXT := 'a1b2c3d4-e5f6-4a1b-8c2d-3e4f5a6b7c8d';
    pwd_hash TEXT := '$2b$12$dcWb1JsFsXLe.BgiiYA3yeYzJpqMs4WdLpBGGC8WN08gH7/tNmNl.'; -- password123
    siswa_user_id TEXT := gen_random_uuid()::TEXT;
    ortu_user_id TEXT := gen_random_uuid()::TEXT;
BEGIN
    -- 1. Insert Tenant Sekolah
    INSERT INTO tenants (id, kode, nama, npsn, alamat, kota, provinsi, telepon, email, website, logo, "isActive", "createdAt", "updatedAt")
    VALUES (
        dw_tenant_id,
        'SMK-DW-KROMENGAN',
        'SMKS Dharma Wanita Kromengan',
        '20517715',
        'Jl. Nailun Selatan No. 22, Kromengan',
        'Kabupaten Malang',
        'Jawa Timur',
        '(0341) 385555',
        'smkdwkromengan@gmail.com',
        'https://smkkromengan.sch.id',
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
        logo = EXCLUDED.logo;

    -- 2. Tenant Configurations (Geofencing GPS Kromengan Malang & Jam Sekolah)
    INSERT INTO tenant_configs (id, "tenantId", key, value, "createdAt", "updatedAt")
    VALUES
        (gen_random_uuid()::TEXT, dw_tenant_id, 'LATITUDE_SEKOLAH', '-8.125867', NOW(), NOW()),
        (gen_random_uuid()::TEXT, dw_tenant_id, 'LONGITUDE_SEKOLAH', '112.518621', NOW(), NOW()),
        (gen_random_uuid()::TEXT, dw_tenant_id, 'RADIUS_ABSENSI_METER', '50000', NOW(), NOW()),
        (gen_random_uuid()::TEXT, dw_tenant_id, 'JAM_MASUK_MAKSIMAL', '07:00', NOW(), NOW()),
        (gen_random_uuid()::TEXT, dw_tenant_id, 'JAM_PULANG_MINIMAL', '15:15', NOW(), NOW())
    ON CONFLICT ("tenantId", key) DO UPDATE SET value = EXCLUDED.value;

    -- 3. Akun Pengguna Lengkap Seluruh Role (Password: password123)
    INSERT INTO users (id, "tenantId", username, password, nama, email, role, "isActive", "createdAt", "updatedAt")
    VALUES
        (gen_random_uuid()::TEXT, dw_tenant_id, 'admin.dw', pwd_hash, 'Admin SMK DW Kromengan', 'admin@smkdwkromengan.sch.id', 'ADMIN_SEKOLAH', true, NOW(), NOW()),
        (gen_random_uuid()::TEXT, dw_tenant_id, 'kepsek.dw', pwd_hash, 'Drs. H. Mulyadi, M.Pd.', 'kepsek@smkdwkromengan.sch.id', 'KEPALA_SEKOLAH', true, NOW(), NOW()),
        (gen_random_uuid()::TEXT, dw_tenant_id, 'kurikulum.dw', pwd_hash, 'Sugeng Haryadi, S.Pd., M.T.', 'kurikulum@smkdwkromengan.sch.id', 'WAKA_KURIKULUM', true, NOW(), NOW()),
        (gen_random_uuid()::TEXT, dw_tenant_id, 'kesiswaan.dw', pwd_hash, 'Agus Triyono, S.Pd.', 'kesiswaan@smkdwkromengan.sch.id', 'WAKA_KESISWAAN', true, NOW(), NOW()),
        (gen_random_uuid()::TEXT, dw_tenant_id, 'sarpras.dw', pwd_hash, 'Hari Purnomo, S.T.', 'sarpras@smkdwkromengan.sch.id', 'WAKA_SARPRAS', true, NOW(), NOW()),
        (gen_random_uuid()::TEXT, dw_tenant_id, 'humas.dw', pwd_hash, 'Rini Astuti, S.Pd.', 'humas@smkdwkromengan.sch.id', 'WAKA_HUMAS', true, NOW(), NOW()),
        (gen_random_uuid()::TEXT, dw_tenant_id, 'ktu.dw', pwd_hash, 'Hj. Siti Aminah, S.Sos.', 'ktu@smkdwkromengan.sch.id', 'KTU', true, NOW(), NOW()),
        (gen_random_uuid()::TEXT, dw_tenant_id, 'staftu.dw', pwd_hash, 'Devi Anggraeni, A.Md.', 'staftu@smkdwkromengan.sch.id', 'STAF_TU', true, NOW(), NOW()),
        (gen_random_uuid()::TEXT, dw_tenant_id, 'bendahara.dw', pwd_hash, 'Lia Rahmawati, S.E.', 'bendahara@smkdwkromengan.sch.id', 'BENDAHARA', true, NOW(), NOW()),
        (gen_random_uuid()::TEXT, dw_tenant_id, 'operator.dw', pwd_hash, 'Andik Setiawan, S.Kom.', 'operator@smkdwkromengan.sch.id', 'OPERATOR', true, NOW(), NOW()),
        (gen_random_uuid()::TEXT, dw_tenant_id, 'gurubk.dw', pwd_hash, 'Niken Wulandari, S.Psi.', 'bk@smkdwkromengan.sch.id', 'GURU_BK', true, NOW(), NOW()),
        (gen_random_uuid()::TEXT, dw_tenant_id, 'koordinatorbk.dw', pwd_hash, 'Dra. Endah Sulistiani', 'koordinatorbk@smkdwkromengan.sch.id', 'KOORDINATOR_BK', true, NOW(), NOW()),
        (gen_random_uuid()::TEXT, dw_tenant_id, 'walikelas.dw', pwd_hash, 'Bambang Kusuma, S.Pd.', 'walikelas@smkdwkromengan.sch.id', 'WALI_KELAS', true, NOW(), NOW()),
        (gen_random_uuid()::TEXT, dw_tenant_id, 'guru.dw', pwd_hash, 'Eko Wahyudi, S.Pd.', 'guru@smkdwkromengan.sch.id', 'GURU', true, NOW(), NOW()),
        (gen_random_uuid()::TEXT, dw_tenant_id, 'guru.tsm.dw', pwd_hash, 'Wawan Prasetyo, S.T.', 'guru.tsm@smkdwkromengan.sch.id', 'GURU', true, NOW(), NOW()),
        (gen_random_uuid()::TEXT, dw_tenant_id, 'guru.tkj.dw', pwd_hash, 'Dimas Rizky, M.Kom.', 'guru.tkj@smkdwkromengan.sch.id', 'GURU', true, NOW(), NOW()),
        (gen_random_uuid()::TEXT, dw_tenant_id, 'kaprogtsm.dw', pwd_hash, 'Hadi Suwito, S.T.', 'kaprogtsm@smkdwkromengan.sch.id', 'KAPROG_TSM', true, NOW(), NOW()),
        (gen_random_uuid()::TEXT, dw_tenant_id, 'kaprogtkj.dw', pwd_hash, 'Arif Wicaksono, M.Kom.', 'kaprogtkj@smkdwkromengan.sch.id', 'KAPROG_TKJ', true, NOW(), NOW()),
        (gen_random_uuid()::TEXT, dw_tenant_id, 'bengkel.dw', pwd_hash, 'Surono (Kepala Bengkel TBSM)', 'bengkel@smkdwkromengan.sch.id', 'KEPALA_BENGKEL', true, NOW(), NOW()),
        (gen_random_uuid()::TEXT, dw_tenant_id, 'labtkj.dw', pwd_hash, 'Bayu Aji, S.Kom.', 'labtkj@smkdwkromengan.sch.id', 'KEPALA_LAB_KOMPUTER', true, NOW(), NOW()),
        (gen_random_uuid()::TEXT, dw_tenant_id, 'labipas.dw', pwd_hash, 'Dwi Lestari, S.Si.', 'labipas@smkdwkromengan.sch.id', 'KEPALA_LAB_IPAS', true, NOW(), NOW()),
        (gen_random_uuid()::TEXT, dw_tenant_id, 'laboran.dw', pwd_hash, 'Roni Hermawan, A.Md.T.', 'laboran@smkdwkromengan.sch.id', 'TEKNISI_LABORAN', true, NOW(), NOW()),
        (gen_random_uuid()::TEXT, dw_tenant_id, 'perpus.dw', pwd_hash, 'Yuni Pratiwi, S.I.Pust.', 'perpus@smkdwkromengan.sch.id', 'KEPALA_PERPUSTAKAAN', true, NOW(), NOW()),
        (gen_random_uuid()::TEXT, dw_tenant_id, 'petugasperpus.dw', pwd_hash, 'Dina Fitria', 'petugasperpus@smkdwkromengan.sch.id', 'PETUGAS_PERPUSTAKAAN', true, NOW(), NOW()),
        (gen_random_uuid()::TEXT, dw_tenant_id, 'satpam.dw', pwd_hash, 'Pak Slamet (Satpam Gerbang)', 'satpam@smkdwkromengan.sch.id', 'SATPAM', true, NOW(), NOW()),
        (gen_random_uuid()::TEXT, dw_tenant_id, 'uks.dw', pwd_hash, 'Siti Munawaroh, A.Md.Kep.', 'uks@smkdwkromengan.sch.id', 'PETUGAS_UKS', true, NOW(), NOW()),
        (gen_random_uuid()::TEXT, dw_tenant_id, 'kantin.dw', pwd_hash, 'Bu Sri Kantin Sehat', 'kantin@smkdwkromengan.sch.id', 'PETUGAS_KANTIN', true, NOW(), NOW()),
        (gen_random_uuid()::TEXT, dw_tenant_id, 'marketplace.dw', pwd_hash, 'Putri Indah, S.E.', 'market@smkdwkromengan.sch.id', 'PETUGAS_MARKETPLACE', true, NOW(), NOW()),
        (gen_random_uuid()::TEXT, dw_tenant_id, 'sopir.dw', pwd_hash, 'Pak Tarmo (Sopir Bus)', 'sopir@smkdwkromengan.sch.id', 'SOPIR', true, NOW(), NOW()),
        (gen_random_uuid()::TEXT, dw_tenant_id, 'kebersihan.dw', pwd_hash, 'Pak Kholil', 'kebersihan@smkdwkromengan.sch.id', 'PETUGAS_KEBERSIHAN', true, NOW(), NOW()),
        (gen_random_uuid()::TEXT, dw_tenant_id, 'alumni.dw', pwd_hash, 'Rizki Ramadhan, A.Md.', 'alumni@smkdwkromengan.sch.id', 'ALUMNI', true, NOW(), NOW()),
        (siswa_user_id, dw_tenant_id, 'siswa.dw', pwd_hash, 'Ahmad Fauzi', 'ahmad.fauzi@siswa.smkdwkromengan.sch.id', 'SISWA', true, NOW(), NOW()),
        (ortu_user_id, dw_tenant_id, 'ortu.dw', pwd_hash, 'Bapak Santoso (Wali Ahmad Fauzi)', 'santoso.wali@gmail.com', 'ORANG_TUA', true, NOW(), NOW())
    ON CONFLICT ("tenantId", username) DO NOTHING;

    -- 4. Tambah Profil Siswa Dapodik Lengkap
    INSERT INTO siswa (
        id, "tenantId", "userId", nis, nisn, nik, "namaLengkap",
        "tempatLahir", "tanggalLahir", "jenisKelamin", agama,
        alamat, rt, rw, kelurahan, kecamatan, kota, provinsi, "kodePos",
        telepon, email, "asalSekolah", "namaAyah", "namaIbu", "teleponOrtu",
        "pekerjaanAyah", "pekerjaanIbu", "penghasilanOrtu", "golonganDarah",
        "tinggiBadan", "beratBadan", "statusSiswa", "isActive", "createdAt", "updatedAt"
    ) VALUES (
        gen_random_uuid()::TEXT,
        dw_tenant_id,
        siswa_user_id,
        '20242001',
        '0071234589',
        '3507111205070001',
        'Ahmad Fauzi',
        'Malang',
        '2007-05-12 00:00:00',
        'L',
        'Islam',
        'Jl. Nailun Krajan No. 15',
        '02',
        '01',
        'Kromengan',
        'Kromengan',
        'Kabupaten Malang',
        'Jawa Timur',
        '65165',
        '081234567890',
        'ahmad.fauzi@siswa.smkdwkromengan.sch.id',
        'SMP Negeri 1 Kromengan',
        'Santoso',
        'Siti Maryam',
        '081298765432',
        'Wiraswasta / Petani',
        'Ibu Rumah Tangga',
        'Rp 2.500.000 - Rp 5.000.000',
        'O',
        168.0,
        58.0,
        'AKTIF',
        true,
        NOW(),
        NOW()
    ) ON CONFLICT ("tenantId", nis) DO NOTHING;

    -- 5. Profil Orang Tua
    INSERT INTO orang_tua (id, "tenantId", "userId", nama, hubungan, nik, telepon, email, pekerjaan, penghasilan, alamat, "createdAt", "updatedAt")
    VALUES (
        gen_random_uuid()::TEXT,
        dw_tenant_id,
        ortu_user_id,
        'Bapak Santoso',
        'AYAH',
        '3507111205750002',
        '081298765432',
        'santoso.wali@gmail.com',
        'Wiraswasta / Petani',
        'Rp 2.500.000 - Rp 5.000.000',
        'Jl. Nailun Krajan No. 15, Kromengan, Malang',
        NOW(),
        NOW()
    ) ON CONFLICT ("userId") DO NOTHING;

    -- 6. Inisialisasi Saldo E-Wallet Rp 100.000 untuk Semua User Baru SMK DW
    INSERT INTO "ewallet_akun" (id, "tenantId", "userId", saldo, "createdAt", "updatedAt")
    SELECT gen_random_uuid()::TEXT, u."tenantId", u.id, 100000, NOW(), NOW()
    FROM users u
    LEFT JOIN "ewallet_akun" e ON e."userId" = u.id
    WHERE e.id IS NULL AND u."tenantId" = dw_tenant_id;

END $$;
