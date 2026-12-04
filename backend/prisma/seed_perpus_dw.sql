-- SEEDING KATALOG BUKU PERPUSTAKAAN SMKS DHARMA WANITA KROMENGAN
DO $$
DECLARE
    v_dw_tenant_id TEXT := 'a1b2c3d4-e5f6-4a1b-8c2d-3e4f5a6b7c8d';
BEGIN
    INSERT INTO perpus_buku (id, "tenantId", isbn, judul, pengarang, penerbit, "tahunTerbit", kategori, "subKategori", rak, "jumlahTotal", "jumlahTersedia", deskripsi, "createdAt", "updatedAt")
    VALUES
        ('buku-dw-01', v_dw_tenant_id, '978-602-244-321-5', 'Pendidikan Pancasila & Kewarganegaraan SMK Kelas X, XI, XII', 'Pusat Kurikulum dan Perbukuan Kemendikbudristek', 'Kemendikbudristek RI', 2024, 'Buku Teks Pelajaran', 'UMUM', 'Rak A-01', 120, 118, 'Buku teks utama Kurikulum Merdeka.', NOW(), NOW()),
        ('buku-dw-02', v_dw_tenant_id, '978-623-180-142-9', 'Bahasa Indonesia: Cerdas Berbahasa & Bersastra Vokasi', 'Prof. Dr. E. Kosasih, M.Pd.', 'Erlangga', 2023, 'Buku Teks Pelajaran', 'UMUM', 'Rak A-02', 90, 88, 'Buku pelajaran bahasa Indonesia berbasis teks kejuruan.', NOW(), NOW()),
        ('buku-dw-03', v_dw_tenant_id, '978-602-444-901-2', 'Teknologi Motor Bensin 4-Langkah, Kelistrikan & Injeksi PGM-FI', 'Daryanto & Bambang Irawan, S.T.', 'Bumi Aksara Vokasi', 2024, 'Buku Kejuruan TSM', 'PRODUKTIF', 'Rak C-02', 45, 42, 'Buku pegangan teknik otomotif roda dua standar Astra Honda.', NOW(), NOW()),
        ('buku-dw-04', v_dw_tenant_id, '978-623-7131-67-8', 'Administrasi Infrastruktur Jaringan & Routing Mikrotik', 'Ir. Iwan Sofana, M.T. & Hendro Nugroho', 'Informatika Bandung', 2024, 'Buku Kejuruan TKJ', 'PRODUKTIF', 'Rak C-05', 40, 38, 'Buku kompetensi keahlian infrastruktur jaringan dan fiber optik.', NOW(), NOW()),
        ('buku-dw-05', v_dw_tenant_id, '978-979-012-882-1', 'Matematika Vokasi Terapan untuk Teknik Kejuruan', 'Tim Penulis Sains Vokasi', 'Balai Pustaka', 2023, 'Buku Umum & Referensi', 'UMUM', 'Rak B-01', 35, 34, 'Matematika terapan teknik sepeda motor dan jaringan.', NOW(), NOW())
    ON CONFLICT (id) DO UPDATE SET
        judul = EXCLUDED.judul,
        "jumlahTotal" = EXCLUDED."jumlahTotal",
        "updatedAt" = NOW();
END $$;

