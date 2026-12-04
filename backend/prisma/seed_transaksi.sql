INSERT INTO transaksi (id, "tenantId", jenis, kategori, uraian, jumlah, "sumberDana", "nomorBukti", status, tanggal, "createdAt", "updatedAt")
VALUES
(gen_random_uuid(), 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'MASUK', 'Tagihan Tahunan', 'Setoran Hasil Panen Kopi Tahap I (85 Siswa)', 127500000, 'KOMITE_SEKOLAH', 'BKM/KOMITE/00912', 'VERIFIKASI', NOW() - INTERVAL '1 day', NOW(), NOW()),
(gen_random_uuid(), 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'MASUK', 'Penyaluran BOSP', 'Pencairan Dana BOS Kinerja Tahap II', 95000000, 'BOS_KINERJA', 'BKM/KEMENDIKBUD/0022', 'VERIFIKASI', NOW() - INTERVAL '3 days', NOW(), NOW()),
(gen_random_uuid(), 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'KELUAR', 'Sarpras Bengkel', 'Pengadaan Kunci Torsi & Toolkit Praktik TSM', 18500000, 'BOS_REGULER', 'BKK/BOS/00431', 'VERIFIKASI', NOW() - INTERVAL '2 days', NOW(), NOW()),
(gen_random_uuid(), 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'KELUAR', 'Lab Komputer', 'Langganan Dedicated Fiber Internet 200 Mbps', 4500000, 'BOS_REGULER', 'BKK/BOS/00432', 'VERIFIKASI', NOW() - INTERVAL '4 days', NOW(), NOW())
ON CONFLICT DO NOTHING;
