-- SEED FOTO PROFIL (AVATAR) SEMUA 32 ROLE + SUPER ADMIN
-- SIM-SMK SAS PostgreSQL Database

-- 1. Pimpinan & Manajemen Sekolah
UPDATE users SET avatar = 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=400&q=80' WHERE username = 'superadmin';
UPDATE users SET avatar = 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=400&q=80' WHERE username = 'admin.sas';
UPDATE users SET avatar = 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?auto=format&fit=crop&w=400&q=80' WHERE username = 'kepsek.sas';

-- 2. Wakil Kepala Sekolah (Waka)
UPDATE users SET avatar = 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=400&q=80' WHERE username = 'kurikulum.sas';
UPDATE users SET avatar = 'https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?auto=format&fit=crop&w=400&q=80' WHERE username = 'kesiswaan.sas';
UPDATE users SET avatar = 'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?auto=format&fit=crop&w=400&q=80' WHERE username = 'sarpras.sas';
UPDATE users SET avatar = 'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?auto=format&fit=crop&w=400&q=80' WHERE username = 'humas.sas';

-- 3. Tata Usaha & Keuangan
UPDATE users SET avatar = 'https://images.unsplash.com/photo-1580894732483-4a17621c179d?auto=format&fit=crop&w=400&q=80' WHERE username = 'ktu.sas';
UPDATE users SET avatar = 'https://images.unsplash.com/photo-1567532939604-b6b5b0db2604?auto=format&fit=crop&w=400&q=80' WHERE username = 'staftu.sas';
UPDATE users SET avatar = 'https://images.unsplash.com/photo-1573497019940-1c28c88b4f3e?auto=format&fit=crop&w=400&q=80' WHERE username = 'bendahara.sas';
UPDATE users SET avatar = 'https://images.unsplash.com/photo-1517841905240-472988babdf9?auto=format&fit=crop&w=400&q=80' WHERE username = 'operator.sas';

-- 4. Ketua Program Keahlian (Kaprog)
UPDATE users SET avatar = 'https://images.unsplash.com/photo-1539571696357-5a69c17a67c6?auto=format&fit=crop&w=400&q=80' WHERE username = 'kaprogtsm.sas';
UPDATE users SET avatar = 'https://images.unsplash.com/photo-1522075469751-3a6694fb2f61?auto=format&fit=crop&w=400&q=80' WHERE username = 'kaprogtkj.sas';

-- 5. Guru & Wali Kelas
UPDATE users SET avatar = 'https://images.unsplash.com/photo-1560250097-0b93528c311a?auto=format&fit=crop&w=400&q=80' WHERE username = 'guru.sas';
UPDATE users SET avatar = 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?auto=format&fit=crop&w=400&q=80' WHERE username = 'guru.tsm';
UPDATE users SET avatar = 'https://images.unsplash.com/photo-1501196354995-cbb51c65aaea?auto=format&fit=crop&w=400&q=80' WHERE username = 'walikelas.sas';

-- 6. Bimbingan Konseling (BK)
UPDATE users SET avatar = 'https://images.unsplash.com/photo-1594744803329-e58b31de8bf5?auto=format&fit=crop&w=400&q=80' WHERE username = 'koordinatorbk.sas';
UPDATE users SET avatar = 'https://images.unsplash.com/photo-1544717305-2782549b5136?auto=format&fit=crop&w=400&q=80' WHERE username = 'gurubk.sas';

-- 7. Kepala Bengkel, Lab & Teknisi
UPDATE users SET avatar = 'https://images.unsplash.com/photo-1563237023-b1e970526dcb?auto=format&fit=crop&w=400&q=80' WHERE username = 'bengkel.sas';
UPDATE users SET avatar = 'https://images.unsplash.com/photo-1559839734-2b71ea197ec2?auto=format&fit=crop&w=400&q=80' WHERE username = 'labipas.sas';
UPDATE users SET avatar = 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=400&q=80' WHERE username = 'labtkj.sas';
UPDATE users SET avatar = 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=400&q=80' WHERE username = 'laboran.sas';

-- 8. Perpustakaan, UKS, Kantin, Marketplace
UPDATE users SET avatar = 'https://images.unsplash.com/photo-1567532939604-b6b5b0db2604?auto=format&fit=crop&w=400&q=80' WHERE username = 'perpus.sas';
UPDATE users SET avatar = 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?auto=format&fit=crop&w=400&q=80' WHERE username = 'petugasperpus.sas';
UPDATE users SET avatar = 'https://images.unsplash.com/photo-1594824813576-9c4c7c8c366e?auto=format&fit=crop&w=400&q=80' WHERE username = 'uks.sas';
UPDATE users SET avatar = 'https://images.unsplash.com/photo-1580894732483-4a17621c179d?auto=format&fit=crop&w=400&q=80' WHERE username = 'kantin.sas';
UPDATE users SET avatar = 'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?auto=format&fit=crop&w=400&q=80' WHERE username = 'marketplace.sas';

-- 9. Satpam, Sopir, Kebersihan
UPDATE users SET avatar = 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=400&q=80' WHERE username = 'satpam.sas';
UPDATE users SET avatar = 'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?auto=format&fit=crop&w=400&q=80' WHERE username = 'sopir.sas';
UPDATE users SET avatar = 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?auto=format&fit=crop&w=400&q=80' WHERE username = 'kebersihan.sas';

-- 10. Alumni, Orang Tua, Siswa
UPDATE users SET avatar = 'https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?auto=format&fit=crop&w=400&q=80' WHERE username = 'alumni.sas';
UPDATE users SET avatar = 'https://images.unsplash.com/photo-1501196354995-cbb51c65aaea?auto=format&fit=crop&w=400&q=80' WHERE username = 'ortu.sas';
UPDATE users SET avatar = 'https://images.unsplash.com/photo-1539571696357-5a69c17a67c6?auto=format&fit=crop&w=400&q=80' WHERE username = 'siswa.sas';

-- Sinkronisasi juga ke tabel gtk dan siswa
UPDATE gtk g SET foto = u.avatar FROM users u WHERE g."userId" = u.id AND u.avatar IS NOT NULL;
UPDATE siswa s SET foto = u.avatar FROM users u WHERE s."userId" = u.id AND u.avatar IS NOT NULL;
