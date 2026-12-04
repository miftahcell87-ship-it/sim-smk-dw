INSERT INTO users (id, "tenantId", username, password, nama, email, role, "isActive", "createdAt", "updatedAt") VALUES
(gen_random_uuid(), 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'guru.sas', '$2b$12$dcWb1JsFsXLe.BgiiYA3yeYzJpqMs4WdLpBGGC8WN08gH7/tNmNl.', 'Budi Santoso, S.Pd.', 'guru@smksas1.sch.id', 'GURU', true, NOW(), NOW()),
(gen_random_uuid(), 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'staftu.sas', '$2b$12$dcWb1JsFsXLe.BgiiYA3yeYzJpqMs4WdLpBGGC8WN08gH7/tNmNl.', 'Maya Indah, A.Md.', 'staftu@smksas1.sch.id', 'STAF_TU', true, NOW(), NOW()),
(gen_random_uuid(), 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'kaprogtsm.sas', '$2b$12$dcWb1JsFsXLe.BgiiYA3yeYzJpqMs4WdLpBGGC8WN08gH7/tNmNl.', 'Wahyu Hidayat, S.T.', 'kaprogtsm@smksas1.sch.id', 'KAPROG_TSM', true, NOW(), NOW()),
(gen_random_uuid(), 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'kaprogtkj.sas', '$2b$12$dcWb1JsFsXLe.BgiiYA3yeYzJpqMs4WdLpBGGC8WN08gH7/tNmNl.', 'Rian Pratama, M.Kom.', 'kaprogtkj@smksas1.sch.id', 'KAPROG_TKJ', true, NOW(), NOW()),
(gen_random_uuid(), 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'koordinatorbk.sas', '$2b$12$dcWb1JsFsXLe.BgiiYA3yeYzJpqMs4WdLpBGGC8WN08gH7/tNmNl.', 'Dra. Hj. Sri Wahyuni, M.Psi.', 'koordinatorbk@smksas1.sch.id', 'KOORDINATOR_BK', true, NOW(), NOW()),
(gen_random_uuid(), 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'laboran.sas', '$2b$12$dcWb1JsFsXLe.BgiiYA3yeYzJpqMs4WdLpBGGC8WN08gH7/tNmNl.', 'Dedi Kurniawan, A.Md.T.', 'laboran@smksas1.sch.id', 'TEKNISI_LABORAN', true, NOW(), NOW()),
(gen_random_uuid(), 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'petugasperpus.sas', '$2b$12$dcWb1JsFsXLe.BgiiYA3yeYzJpqMs4WdLpBGGC8WN08gH7/tNmNl.', 'Anita Larasati, S.Hum.', 'petugasperpus@smksas1.sch.id', 'PETUGAS_PERPUSTAKAAN', true, NOW(), NOW()),
(gen_random_uuid(), 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'marketplace.sas', '$2b$12$dcWb1JsFsXLe.BgiiYA3yeYzJpqMs4WdLpBGGC8WN08gH7/tNmNl.', 'Dina Marlina, S.E.', 'market@smksas1.sch.id', 'PETUGAS_MARKETPLACE', true, NOW(), NOW()),
(gen_random_uuid(), 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'sopir.sas', '$2b$12$dcWb1JsFsXLe.BgiiYA3yeYzJpqMs4WdLpBGGC8WN08gH7/tNmNl.', 'Pak Joko Susilo (Sopir)', 'sopir@smksas1.sch.id', 'SOPIR', true, NOW(), NOW()),
(gen_random_uuid(), 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'kebersihan.sas', '$2b$12$dcWb1JsFsXLe.BgiiYA3yeYzJpqMs4WdLpBGGC8WN08gH7/tNmNl.', 'Pak Sutrisno', 'kebersihan@smksas1.sch.id', 'PETUGAS_KEBERSIHAN', true, NOW(), NOW()),
(gen_random_uuid(), 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'alumni.sas', '$2b$12$dcWb1JsFsXLe.BgiiYA3yeYzJpqMs4WdLpBGGC8WN08gH7/tNmNl.', 'Rian Hidayat, A.Md.', 'alumni@smksas1.sch.id', 'ALUMNI', true, NOW(), NOW())
ON CONFLICT ("tenantId", "username") DO NOTHING;

-- Berikan saldo e-wallet untuk setiap user baru
INSERT INTO "ewallet_akun" (id, "tenantId", "userId", saldo, "createdAt", "updatedAt")
SELECT gen_random_uuid(), u."tenantId", u.id, 100000, NOW(), NOW()
FROM users u
LEFT JOIN "ewallet_akun" e ON e."userId" = u.id
WHERE e.id IS NULL AND u."tenantId" IS NOT NULL;
