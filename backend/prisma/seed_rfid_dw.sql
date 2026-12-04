-- Seed RFID Cards for SMK Dharma Wanita Kromengan (Tenant: a1b2c3d4-e5f6-4a1b-8c2d-3e4f5a6b7c8d)

INSERT INTO rfid_cards (id, "tenantId", uid, "userId", tipe, status, "createdAt", "updatedAt") VALUES
(gen_random_uuid(), 'a1b2c3d4-e5f6-4a1b-8c2d-3e4f5a6b7c8d', 'SMK-SAS-RFID-01', '20b37cad-d608-4bbc-9058-f6999238c246', 'SISWA', 'ACTIVE', NOW(), NOW()),
(gen_random_uuid(), 'a1b2c3d4-e5f6-4a1b-8c2d-3e4f5a6b7c8d', 'SMK-SAS-RFID-02', '045a93d3-7b8d-44a7-a295-2d72ad1fc377', 'GTK', 'ACTIVE', NOW(), NOW()),
(gen_random_uuid(), 'a1b2c3d4-e5f6-4a1b-8c2d-3e4f5a6b7c8d', 'SMK-SAS-RFID-03', '465b8cad-2882-4872-b48f-2df3c942cd2c', 'GTK', 'ACTIVE', NOW(), NOW()),
(gen_random_uuid(), 'a1b2c3d4-e5f6-4a1b-8c2d-3e4f5a6b7c8d', 'SMK-DW-RFID-01', '20b37cad-d608-4bbc-9058-f6999238c246', 'SISWA', 'ACTIVE', NOW(), NOW()),
(gen_random_uuid(), 'a1b2c3d4-e5f6-4a1b-8c2d-3e4f5a6b7c8d', 'SMK-DW-RFID-02', '045a93d3-7b8d-44a7-a295-2d72ad1fc377', 'GTK', 'ACTIVE', NOW(), NOW()),
(gen_random_uuid(), 'a1b2c3d4-e5f6-4a1b-8c2d-3e4f5a6b7c8d', 'SMK-DW-RFID-03', '465b8cad-2882-4872-b48f-2df3c942cd2c', 'GTK', 'ACTIVE', NOW(), NOW()),
(gen_random_uuid(), 'a1b2c3d4-e5f6-4a1b-8c2d-3e4f5a6b7c8d', 'SMK-DW-RFID-04', 'cbfd727a-8135-4a14-940a-9f783921b6a3', 'GTK', 'ACTIVE', NOW(), NOW()),
(gen_random_uuid(), 'a1b2c3d4-e5f6-4a1b-8c2d-3e4f5a6b7c8d', 'SMK-DW-RFID-05', '50c78596-b2e1-40de-aa70-5034bf51658a', 'GTK', 'ACTIVE', NOW(), NOW())
ON CONFLICT ("tenantId", uid) DO NOTHING;

-- Make sure GTK profile exists for guru.dw (045a93d3-7b8d-44a7-a295-2d72ad1fc377)
INSERT INTO gtk (id, "tenantId", "userId", nip, nama, "jenisKelamin", status, jabatan, "createdAt", "updatedAt")
VALUES (
  gen_random_uuid(),
  'a1b2c3d4-e5f6-4a1b-8c2d-3e4f5a6b7c8d',
  '045a93d3-7b8d-44a7-a295-2d72ad1fc377',
  '198505152011011002',
  'Eko Wahyudi, S.Pd.',
  'L',
  'AKTIF',
  'Guru Produktif / Umum',
  NOW(),
  NOW()
) ON CONFLICT ("tenantId", nip) DO NOTHING;

-- Make sure GTK profile exists for gurubk.dw (465b8cad-2882-4872-b48f-2df3c942cd2c)
INSERT INTO gtk (id, "tenantId", "userId", nip, nama, "jenisKelamin", status, jabatan, "createdAt", "updatedAt")
VALUES (
  gen_random_uuid(),
  'a1b2c3d4-e5f6-4a1b-8c2d-3e4f5a6b7c8d',
  '465b8cad-2882-4872-b48f-2df3c942cd2c',
  '198908202014022001',
  'Niken Wulandari, S.Psi.',
  'P',
  'AKTIF',
  'Guru Bimbingan Konseling (BK)',
  NOW(),
  NOW()
) ON CONFLICT ("tenantId", nip) DO NOTHING;

-- Make sure GTK profile exists for satpam.dw (50c78596-b2e1-40de-aa70-5034bf51658a)
INSERT INTO gtk (id, "tenantId", "userId", nip, nama, "jenisKelamin", status, jabatan, "createdAt", "updatedAt")
VALUES (
  gen_random_uuid(),
  'a1b2c3d4-e5f6-4a1b-8c2d-3e4f5a6b7c8d',
  '50c78596-b2e1-40de-aa70-5034bf51658a',
  '197803122019031001',
  'Pak Slamet',
  'L',
  'AKTIF',
  'Satpam Keamanan Gerbang',
  NOW(),
  NOW()
) ON CONFLICT ("tenantId", nip) DO NOTHING;
