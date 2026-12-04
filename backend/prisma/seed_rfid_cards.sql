-- Insert RFID Cards for Real Tap
INSERT INTO rfid_cards (id, "tenantId", uid, "userId", tipe, status, "createdAt", "updatedAt") VALUES
(gen_random_uuid(), 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'SMK-SAS-RFID-01', '3ab321f2-56b8-49f8-99bd-6b62d2140218', 'SISWA', 'ACTIVE', NOW(), NOW()),
(gen_random_uuid(), 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'SMK-SAS-RFID-02', 'd37fe675-bfc3-43dc-b5b1-8910fe753cfa', 'GTK', 'ACTIVE', NOW(), NOW()),
(gen_random_uuid(), 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'SMK-SAS-RFID-03', '82464fe3-1b34-43ce-9c7f-d6684ce07346', 'GTK', 'ACTIVE', NOW(), NOW()),
(gen_random_uuid(), 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'SMK-SAS-RFID-04', '0eef3e99-cd98-403e-a236-5980d6519490', 'GTK', 'ACTIVE', NOW(), NOW()),
(gen_random_uuid(), 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'SMK-SAS-RFID-05', 'c5499079-527e-4a6c-bfdc-73554718a1f7', 'GTK', 'ACTIVE', NOW(), NOW())
ON CONFLICT ("tenantId", uid) DO NOTHING;

-- Make sure Siswa profile exists for Muhammad Rizky Pratama
INSERT INTO siswa (id, "tenantId", "userId", nis, nisn, nama, "jenisKelamin", status, "createdAt", "updatedAt")
VALUES (
  gen_random_uuid(),
  'e2f6be67-b0ca-46ab-9816-9a57281ed238',
  '3ab321f2-56b8-49f8-99bd-6b62d2140218',
  '20241001',
  '0061234567',
  'Muhammad Rizky Pratama',
  'L',
  'AKTIF',
  NOW(),
  NOW()
)
ON CONFLICT ("tenantId", nis) DO NOTHING;

-- Make sure GTK profiles exist for teachers & staff
INSERT INTO gtk (id, "tenantId", "userId", nip, nama, "jenisKelamin", status, jabatan, "createdAt", "updatedAt")
VALUES (
  gen_random_uuid(),
  'e2f6be67-b0ca-46ab-9816-9a57281ed238',
  'd37fe675-bfc3-43dc-b5b1-8910fe753cfa',
  '198501012010011001',
  'Budi Santoso, S.Pd.',
  'L',
  'AKTIF',
  'Guru Kejuruan TSM',
  NOW(),
  NOW()
)
ON CONFLICT ("tenantId", nip) DO NOTHING;
