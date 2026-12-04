-- Make sure Siswa profile exists for Muhammad Rizky Pratama
INSERT INTO siswa (id, "tenantId", "userId", nis, nisn, "namaLengkap", "jenisKelamin", "statusSiswa", "createdAt", "updatedAt")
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
ON CONFLICT DO NOTHING;

-- Make sure GTK profiles exist for teachers & staff
INSERT INTO gtk (id, "tenantId", "userId", nip, "namaLengkap", "jenisKelamin", "statusKepegawaian", jabatan, "createdAt", "updatedAt")
VALUES (
  gen_random_uuid(),
  'e2f6be67-b0ca-46ab-9816-9a57281ed238',
  'd37fe675-bfc3-43dc-b5b1-8910fe753cfa',
  '198501012010011001',
  'Budi Santoso, S.Pd.',
  'L',
  'TETAP',
  'Guru Kejuruan TSM',
  NOW(),
  NOW()
)
ON CONFLICT DO NOTHING;
