-- SEEDING MASTER DATA SMKS DHARMA WANITA KROMENGAN
-- Mengisi: TahunAjaran, ProgramKeahlian, Rombel, MataPelajaran, dan menautkan Siswa

DO $$
DECLARE
    v_dw_tenant_id TEXT := 'a1b2c3d4-e5f6-4a1b-8c2d-3e4f5a6b7c8d';
    v_ta_ganjil_id TEXT := 'ta-dw-2025-ganjil';
    v_ta_genap_id TEXT := 'ta-dw-2025-genap';
    v_prog_tsm_id TEXT := 'prog-dw-tsm';
    v_prog_tkj_id TEXT := 'prog-dw-tkj';
    v_rombel_x_tsm1 TEXT := 'rombel-dw-x-tsm1';
    v_rombel_x_tsm2 TEXT := 'rombel-dw-x-tsm2';
    v_rombel_xi_tsm1 TEXT := 'rombel-dw-xi-tsm1';
    v_rombel_xi_tkj1 TEXT := 'rombel-dw-xi-tkj1';
    v_rombel_xii_tsm1 TEXT := 'rombel-dw-xii-tsm1';
    v_rombel_xii_tkj1 TEXT := 'rombel-dw-xii-tkj1';
BEGIN
    -- 1. Insert Tahun Ajaran 2025/2026 Ganjil (Aktif) & Genap
    INSERT INTO tahun_ajaran (id, "tenantId", nama, semester, "tanggalMulai", "tanggalSelesai", "isActive", "createdAt", "updatedAt")
    VALUES 
        (v_ta_ganjil_id, v_dw_tenant_id, '2025/2026', 1, '2025-07-14 00:00:00', '2025-12-20 23:59:59', true, NOW(), NOW()),
        (v_ta_genap_id, v_dw_tenant_id, '2025/2026', 2, '2026-01-05 00:00:00', '2026-06-20 23:59:59', false, NOW(), NOW())
    ON CONFLICT ("tenantId", nama, semester) DO UPDATE SET
        "isActive" = EXCLUDED."isActive",
        "tanggalMulai" = EXCLUDED."tanggalMulai",
        "tanggalSelesai" = EXCLUDED."tanggalSelesai",
        "updatedAt" = NOW();

    -- 2. Insert Program Keahlian (TBSM & TKJ)
    INSERT INTO program_keahlian (id, "tenantId", kode, nama, "kepalaProgram", deskripsi, "isActive", "createdAt", "updatedAt")
    VALUES
        (v_prog_tsm_id, v_dw_tenant_id, 'TBSM', 'Teknik dan Bisnis Sepeda Motor', 'Bambang Irawan, S.T.', 'Kompetensi kejuruan pemeliharaan, kelistrikan, sasis, dan manajemen bengkel motor berstandar industri.', true, NOW(), NOW()),
        (v_prog_tkj_id, v_dw_tenant_id, 'TKJ', 'Teknik Komputer dan Jaringan', 'Hendro Nugroho, S.Kom.', 'Kompetensi kejuruan administrasi server, infrastruktur jaringan LAN/WAN, fiber optik, dan cloud computing.', true, NOW(), NOW())
    ON CONFLICT ("tenantId", kode) DO UPDATE SET
        nama = EXCLUDED.nama,
        "kepalaProgram" = EXCLUDED."kepalaProgram",
        deskripsi = EXCLUDED.deskripsi,
        "isActive" = true,
        "updatedAt" = NOW();

    -- 3. Insert Rombel Resmi
    INSERT INTO rombel (id, "tenantId", nama, tingkat, "programKeahlianId", "tahunAjaranId", kapasitas, "createdAt", "updatedAt")
    VALUES
        (v_rombel_x_tsm1, v_dw_tenant_id, 'X TBSM 1', 10, v_prog_tsm_id, v_ta_ganjil_id, 36, NOW(), NOW()),
        (v_rombel_x_tsm2, v_dw_tenant_id, 'X TBSM 2', 10, v_prog_tsm_id, v_ta_ganjil_id, 36, NOW(), NOW()),
        (v_rombel_xi_tsm1, v_dw_tenant_id, 'XI TBSM 1', 11, v_prog_tsm_id, v_ta_ganjil_id, 36, NOW(), NOW()),
        (v_rombel_xi_tkj1, v_dw_tenant_id, 'XI TKJ 1', 11, v_prog_tkj_id, v_ta_ganjil_id, 36, NOW(), NOW()),
        (v_rombel_xii_tsm1, v_dw_tenant_id, 'XII TBSM 1', 12, v_prog_tsm_id, v_ta_ganjil_id, 36, NOW(), NOW()),
        (v_rombel_xii_tkj1, v_dw_tenant_id, 'XII TKJ 1', 12, v_prog_tkj_id, v_ta_ganjil_id, 36, NOW(), NOW())
    ON CONFLICT ("tenantId", nama, "tahunAjaranId") DO UPDATE SET
        tingkat = EXCLUDED.tingkat,
        "programKeahlianId" = EXCLUDED."programKeahlianId",
        kapasitas = EXCLUDED.kapasitas,
        "updatedAt" = NOW();

    -- 4. Tautkan Siswa yang ada ke Rombel yang valid
    UPDATE siswa 
    SET "rombelId" = v_rombel_xi_tsm1, "programKeahlianId" = v_prog_tsm_id, "updatedAt" = NOW()
    WHERE "tenantId" = v_dw_tenant_id AND "rombelId" IS NULL;

    -- 5. Pastikan tenant SMK-SAS-1 juga memiliki minimal 1 tahun ajaran dan rombel
    INSERT INTO tahun_ajaran (id, "tenantId", nama, semester, "tanggalMulai", "tanggalSelesai", "isActive", "createdAt", "updatedAt")
    VALUES ('ta-sas-2025-ganjil', 'e2f6be67-b0ca-46ab-9816-9a57281ed238', '2025/2026', 1, '2025-07-14 00:00:00', '2025-12-20 23:59:59', true, NOW(), NOW())
    ON CONFLICT ("tenantId", nama, semester) DO NOTHING;

    INSERT INTO program_keahlian (id, "tenantId", kode, nama, "kepalaProgram", deskripsi, "isActive", "createdAt", "updatedAt")
    VALUES ('prog-sas-tsm', 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'TBSM', 'Teknik dan Bisnis Sepeda Motor', 'Bambang Irawan, S.T.', 'Kejuruan Sepeda Motor', true, NOW(), NOW())
    ON CONFLICT ("tenantId", kode) DO NOTHING;

    INSERT INTO rombel (id, "tenantId", nama, tingkat, "programKeahlianId", "tahunAjaranId", kapasitas, "createdAt", "updatedAt")
    VALUES ('rombel-sas-xi-tsm1', 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'XI TBSM 1', 11, 'prog-sas-tsm', 'ta-sas-2025-ganjil', 36, NOW(), NOW())
    ON CONFLICT ("tenantId", nama, "tahunAjaranId") DO NOTHING;

    UPDATE siswa 
    SET "rombelId" = 'rombel-sas-xi-tsm1', "programKeahlianId" = 'prog-sas-tsm', "updatedAt" = NOW()
    WHERE "tenantId" = 'e2f6be67-b0ca-46ab-9816-9a57281ed238' AND "rombelId" IS NULL;

END $$;

