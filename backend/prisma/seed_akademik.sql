-- 1. Insert Mata Pelajaran
INSERT INTO mata_pelajaran (id, "tenantId", kode, nama, kelompok, "jamPerMinggu", "isActive", "createdAt", "updatedAt")
VALUES
('mapel-01', 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'PWPB-XI', 'Pemrograman Web & Perangkat Bergerak', 'PRODUKTIF', 6, true, NOW(), NOW()),
('mapel-02', 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'PMSM-XI', 'Pemeliharaan Mesin Sepeda Motor', 'PRODUKTIF', 8, true, NOW(), NOW()),
('mapel-03', 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'ASJ-XI', 'Administrasi Sistem Jaringan', 'PRODUKTIF', 6, true, NOW(), NOW()),
('mapel-04', 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'MTK-XI', 'Matematika Kejuruan Terapan', 'UMUM', 4, true, NOW(), NOW()),
('mapel-05', 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'BING-XI', 'Bahasa Inggris Vokasi', 'UMUM', 3, true, NOW(), NOW())
ON CONFLICT (id) DO NOTHING;

-- 2. Insert LMS Materi
INSERT INTO lms_materi (id, "tenantId", "mapelId", judul, bab, "subBab", konten, "fileUrl", "tipeFile", urutan, "isPublished", "createdAt", "updatedAt")
VALUES
(gen_random_uuid(), 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'mapel-01', 'Pengenalan Arsitektur RESTful API & Flutter Dio', 'Bab 4: Web Service & Integrasi Mobile', '4.1 Konsep REST Client', 'Materi komprehensif mengenai HTTP Client Dio, intersep JWT token, dan manajemen state Riverpod pada Flutter.', 'https://storage.smksas.sch.id/materi/flutter_dio_api.pdf', 'PDF', 1, true, NOW(), NOW()),
(gen_random_uuid(), 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'mapel-02', 'Video Panduan: Tune-up Karburator & Injeksi PGM-FI', 'Bab 2: Sistem Bahan Bakar Sepeda Motor', '2.2 Reset ECM & Setting Altitude', 'Langkah-langkah mendalam servis throttle body, kalibrasi sensor TPS, dan pembacaan kode MIL pada motor Honda & Yamaha.', 'https://storage.smksas.sch.id/materi/tuneup_injeksi_pgmfi.mp4', 'VIDEO', 1, true, NOW(), NOW()),
(gen_random_uuid(), 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'mapel-03', 'Modul Konfigurasi Routing Mikrotik OSPF & BGP', 'Bab 5: Dynamic Routing Protocols', '5.1 Multi-Area OSPF', 'Studi kasus routing antar router kejuruan, konfigurasi virtual link, dan optimasi backbone area 0.', 'https://storage.smksas.sch.id/materi/mikrotik_routing_ospf.docx', 'DOC', 1, true, NOW(), NOW()),
(gen_random_uuid(), 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'mapel-04', 'Materi Logika Fuzzy & Matriks Transformasi Kejuruan', 'Bab 3: Aljabar Linier Terapan', '3.1 Operasi Matriks Ordo 3x3', 'Penerapan matriks transformasi untuk grafik komputer dan perhitungan beban struktural bengkel.', 'https://storage.smksas.sch.id/materi/matriks_terapan.pdf', 'PDF', 1, true, NOW(), NOW())
ON CONFLICT (id) DO NOTHING;

-- 3. Insert LMS Tugas
INSERT INTO lms_tugas (id, "tenantId", "mapelId", judul, deskripsi, deadline, "nilaiMax", "createdAt", "updatedAt")
VALUES
(gen_random_uuid(), 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'mapel-01', 'Tugas Praktik 4: Pembuatan Endpoints CRUD JWT', 'Implementasikan backend REST API otentikasi login, CRUD absensi siswa, dan ekspor laporan PDF.', NOW() + INTERVAL '3 days', 100, NOW(), NOW()),
(gen_random_uuid(), 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'mapel-02', 'Job Sheet 2: Diagnosis Throttle Body & Sensor TP Honda Beat', 'Lakukan analisis kode kedipan lampu MIL 8 kali (Throttle Position Sensor) menggunakan multimeter digital & scanner HIDS.', NOW() + INTERVAL '5 days', 100, NOW(), NOW())
ON CONFLICT (id) DO NOTHING;

-- 4. Insert Bank Soal CBT
INSERT INTO bank_soal (id, "tenantId", "mapelId", pertanyaan, "tipeSoal", "opsiA", "opsiB", "opsiC", "opsiD", "opsiE", "jawabanBenar", bobot, tingkat, pembahasan, "createdAt", "updatedAt")
VALUES
('soal-01', 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'mapel-03', 'Protokol jaringan apa yang beroperasi pada layer Transport OSI model yang bersifat connection-oriented dan menjamin pengiriman paket data tanpa kehilangan (lossless)?', 'PILIHAN_GANDA', 'User Datagram Protocol (UDP)', 'Transmission Control Protocol (TCP)', 'Internet Protocol (IP)', 'Address Resolution Protocol (ARP)', 'Internet Control Message Protocol (ICMP)', 'B', 20, 'SEDANG', 'TCP adalah protokol transport connection-oriented dengan fitur 3-way handshake dan error checking.', NOW(), NOW()),
('soal-02', 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'mapel-02', 'Pada sepeda motor sistem injeksi PGM-FI, sensor apakah yang bertugas mendeteksi sudut bukaan katup gas untuk menentukan suplai debit bensin?', 'PILIHAN_GANDA', 'Throttle Position Sensor (TPS)', 'Engine Oil Temperature (EOT)', 'Manifold Absolute Pressure (MAP)', 'Oxygen Sensor (O2)', 'Intake Air Temperature (IAT)', 'A', 20, 'SEDANG', 'TPS mengukur derajat bukaan katup gas dan mengirim sinyal voltase ke ECU.', NOW(), NOW()),
('soal-03', 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'mapel-01', 'Dalam framework Flutter, widget apa yang digunakan untuk menyusun anak elemen (children) secara horizontal dari kiri ke kanan?', 'PILIHAN_GANDA', 'Column', 'Stack', 'Row', 'Wrap', 'ListView', 'C', 20, 'MUDAH', 'Row menyusun anak elemen secara horizontal sepanjang sumbu utama (main axis).', NOW(), NOW()),
('soal-04', 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'mapel-02', 'Berapakah standar momen pengencangan (torsi) mur as roda belakang pada sepeda motor matic Vario / Beat 110-125cc?', 'PILIHAN_GANDA', '45 Nm', '108 Nm', '78 Nm', '135 Nm', '24 Nm', 'B', 20, 'SEDANG', 'Torsi standar mur roda belakang matic Honda adalah 108 N.m (11.0 kgf.m).', NOW(), NOW()),
('soal-05', 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'mapel-03', 'Perintah Terminal CLI pada Mikrotik RouterOS untuk menampilkan konfigurasi tabel routing aktif secara rinci adalah?', 'PILIHAN_GANDA', '/ip address print', '/interface ethernet print', '/system reboot', '/ip route print', '/ping 8.8.8.8', 'D', 20, 'MUDAH', '/ip route print menampilkan daftar routing gateway, flag DAC, dan cost distance.', NOW(), NOW())
ON CONFLICT (id) DO NOTHING;

-- 5. Insert Ujian CBT
INSERT INTO ujian (id, "tenantId", "mapelId", judul, jenis, "tanggalMulai", "tanggalSelesai", durasi, "acakSoal", "acakOpsi", "tampilNilai", "nilaiMinimum", "createdAt", "updatedAt")
VALUES
('ujian-pts-2026', 'e2f6be67-b0ca-46ab-9816-9a57281ed238', 'mapel-01', 'Penilaian Tengah Semester (PTS) Kejuruan Terpadu', 'PTS', NOW() - INTERVAL '1 day', NOW() + INTERVAL '7 days', 90, false, false, true, 75, NOW(), NOW())
ON CONFLICT (id) DO NOTHING;

-- 6. Insert Soal ke Ujian
INSERT INTO ujian_soal (id, "ujianId", "bankSoalId", urutan)
VALUES
(gen_random_uuid(), 'ujian-pts-2026', 'soal-01', 1),
(gen_random_uuid(), 'ujian-pts-2026', 'soal-02', 2),
(gen_random_uuid(), 'ujian-pts-2026', 'soal-03', 3),
(gen_random_uuid(), 'ujian-pts-2026', 'soal-04', 4),
(gen_random_uuid(), 'ujian-pts-2026', 'soal-05', 5)
ON CONFLICT DO NOTHING;
