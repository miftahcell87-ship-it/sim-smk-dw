-- CreateSchema
CREATE SCHEMA IF NOT EXISTS "public";

-- CreateEnum
CREATE TYPE "Role" AS ENUM ('SUPER_ADMIN', 'ADMIN_SEKOLAH', 'KEPALA_SEKOLAH', 'WAKA_KURIKULUM', 'WAKA_KESISWAAN', 'WAKA_SARPRAS', 'WAKA_HUMAS', 'KTU', 'STAF_TU', 'BENDAHARA', 'OPERATOR', 'KAPROG_TSM', 'KAPROG_TKJ', 'GURU', 'WALI_KELAS', 'KOORDINATOR_BK', 'GURU_BK', 'KEPALA_BENGKEL', 'KEPALA_LAB_IPAS', 'KEPALA_LAB_KOMPUTER', 'TEKNISI_LABORAN', 'KEPALA_PERPUSTAKAAN', 'PETUGAS_PERPUSTAKAAN', 'SATPAM', 'PETUGAS_UKS', 'PETUGAS_KANTIN', 'PETUGAS_MARKETPLACE', 'SOPIR', 'PETUGAS_KEBERSIHAN', 'ORANG_TUA', 'SISWA', 'ALUMNI');

-- CreateTable
CREATE TABLE "tenants" (
    "id" TEXT NOT NULL,
    "kode" TEXT NOT NULL,
    "nama" TEXT NOT NULL,
    "npsn" TEXT,
    "alamat" TEXT,
    "kota" TEXT,
    "provinsi" TEXT,
    "telepon" TEXT,
    "email" TEXT,
    "website" TEXT,
    "logo" TEXT,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "tenants_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "tenant_configs" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "key" TEXT NOT NULL,
    "value" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "tenant_configs_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "users" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT,
    "username" TEXT NOT NULL,
    "email" TEXT,
    "password" TEXT NOT NULL,
    "nama" TEXT NOT NULL,
    "avatar" TEXT,
    "role" "Role" NOT NULL DEFAULT 'SISWA',
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "lastLogin" TIMESTAMP(3),
    "refreshToken" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "users_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "log_activities" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT,
    "userId" TEXT NOT NULL,
    "action" TEXT NOT NULL,
    "module" TEXT NOT NULL,
    "detail" TEXT,
    "ipAddress" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "log_activities_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "notifications" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT,
    "userId" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "body" TEXT NOT NULL,
    "type" TEXT NOT NULL,
    "referenceId" TEXT,
    "referenceType" TEXT,
    "isRead" BOOLEAN NOT NULL DEFAULT false,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "notifications_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "profil_sekolah" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "npsn" TEXT,
    "namaSekolah" TEXT NOT NULL,
    "statusSekolah" TEXT,
    "bentukPendidikan" TEXT,
    "akreditasi" TEXT,
    "kurikulum" TEXT,
    "alamat" TEXT,
    "rt" TEXT,
    "rw" TEXT,
    "kelurahan" TEXT,
    "kecamatan" TEXT,
    "kota" TEXT,
    "provinsi" TEXT,
    "kodePos" TEXT,
    "latitude" DOUBLE PRECISION,
    "longitude" DOUBLE PRECISION,
    "radiusAbsensi" INTEGER DEFAULT 100,
    "telepon" TEXT,
    "fax" TEXT,
    "email" TEXT,
    "website" TEXT,
    "logo" TEXT,
    "visi" TEXT,
    "misi" TEXT,
    "tujuan" TEXT,
    "sejarah" TEXT,
    "kopSurat" TEXT,
    "stempelDigital" TEXT,
    "ttdKepsek" TEXT,
    "ttdKtu" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "profil_sekolah_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "struktur_organisasi" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "jabatan" TEXT NOT NULL,
    "nama" TEXT NOT NULL,
    "gtkId" TEXT,
    "urutan" INTEGER NOT NULL DEFAULT 0,
    "parentId" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "struktur_organisasi_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "program_keahlian" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "kode" TEXT NOT NULL,
    "nama" TEXT NOT NULL,
    "kepalaProgram" TEXT,
    "deskripsi" TEXT,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "program_keahlian_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "tahun_ajaran" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "nama" TEXT NOT NULL,
    "semester" INTEGER NOT NULL,
    "tanggalMulai" TIMESTAMP(3) NOT NULL,
    "tanggalSelesai" TIMESTAMP(3) NOT NULL,
    "isActive" BOOLEAN NOT NULL DEFAULT false,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "tahun_ajaran_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "gtk" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "nip" TEXT,
    "nuptk" TEXT,
    "nik" TEXT,
    "namaLengkap" TEXT NOT NULL,
    "tempatLahir" TEXT,
    "tanggalLahir" TIMESTAMP(3),
    "jenisKelamin" TEXT,
    "agama" TEXT,
    "alamat" TEXT,
    "telepon" TEXT,
    "email" TEXT,
    "pendidikanTerakhir" TEXT,
    "jurusan" TEXT,
    "universitas" TEXT,
    "tahunLulus" INTEGER,
    "statusKepegawaian" TEXT,
    "jabatan" TEXT,
    "bidangKeahlian" TEXT,
    "sertifikasi" BOOLEAN DEFAULT false,
    "nomorSertifikasi" TEXT,
    "masaKerjaTahun" INTEGER,
    "masaKerjaBulan" INTEGER,
    "foto" TEXT,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "gtk_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "gtk_kinerja" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "gtkId" TEXT NOT NULL,
    "tahunAjaran" TEXT NOT NULL,
    "semester" INTEGER NOT NULL,
    "sasaranKinerja" TEXT,
    "targetKinerja" TEXT,
    "realisasi" TEXT,
    "nilai" DOUBLE PRECISION,
    "predikat" TEXT,
    "catatan" TEXT,
    "penilaiId" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "gtk_kinerja_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "gtk_pelatihan" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "gtkId" TEXT NOT NULL,
    "nama" TEXT NOT NULL,
    "penyelenggara" TEXT,
    "jenis" TEXT,
    "tanggalMulai" TIMESTAMP(3),
    "tanggalSelesai" TIMESTAMP(3),
    "jamPelatihan" INTEGER,
    "sertifikat" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "gtk_pelatihan_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "beban_mengajar" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "gtkId" TEXT NOT NULL,
    "tahunAjaranId" TEXT NOT NULL,
    "mapelId" TEXT NOT NULL,
    "rombelId" TEXT NOT NULL,
    "jamPerMinggu" INTEGER NOT NULL DEFAULT 0,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "beban_mengajar_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "supervisi" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "guruId" TEXT NOT NULL,
    "supervisorId" TEXT NOT NULL,
    "jenis" TEXT NOT NULL,
    "tanggal" TIMESTAMP(3) NOT NULL,
    "instrumen" TEXT,
    "hasil" TEXT,
    "nilaiTotal" DOUBLE PRECISION,
    "catatan" TEXT,
    "rtl" TEXT,
    "statusRtl" TEXT DEFAULT 'BELUM',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "supervisi_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "siswa" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "nis" TEXT,
    "nisn" TEXT,
    "nik" TEXT,
    "namaLengkap" TEXT NOT NULL,
    "tempatLahir" TEXT,
    "tanggalLahir" TIMESTAMP(3),
    "jenisKelamin" TEXT,
    "agama" TEXT,
    "alamat" TEXT,
    "rt" TEXT,
    "rw" TEXT,
    "kelurahan" TEXT,
    "kecamatan" TEXT,
    "kota" TEXT,
    "provinsi" TEXT,
    "kodePos" TEXT,
    "telepon" TEXT,
    "email" TEXT,
    "asalSekolah" TEXT,
    "tanggalMasuk" TIMESTAMP(3),
    "rombelId" TEXT,
    "programKeahlianId" TEXT,
    "namaAyah" TEXT,
    "namaIbu" TEXT,
    "teleponOrtu" TEXT,
    "pekerjaanAyah" TEXT,
    "pekerjaanIbu" TEXT,
    "penghasilanOrtu" TEXT,
    "golonganDarah" TEXT,
    "tinggiBadan" DOUBLE PRECISION,
    "beratBadan" DOUBLE PRECISION,
    "riwayatPenyakit" TEXT,
    "alergi" TEXT,
    "foto" TEXT,
    "statusSiswa" TEXT NOT NULL DEFAULT 'AKTIF',
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "siswa_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "orang_tua" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "nama" TEXT NOT NULL,
    "hubungan" TEXT,
    "nik" TEXT,
    "telepon" TEXT,
    "email" TEXT,
    "pekerjaan" TEXT,
    "penghasilan" TEXT,
    "alamat" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "orang_tua_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "orang_tua_siswa" (
    "id" TEXT NOT NULL,
    "orangTuaId" TEXT NOT NULL,
    "siswaId" TEXT NOT NULL,
    "hubungan" TEXT NOT NULL,

    CONSTRAINT "orang_tua_siswa_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "rombel" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "nama" TEXT NOT NULL,
    "tingkat" INTEGER NOT NULL,
    "programKeahlianId" TEXT,
    "tahunAjaranId" TEXT NOT NULL,
    "waliKelasId" TEXT,
    "kapasitas" INTEGER DEFAULT 36,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "rombel_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "pelanggaran" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "siswaId" TEXT NOT NULL,
    "tanggal" TIMESTAMP(3) NOT NULL,
    "jenis" TEXT NOT NULL,
    "kategori" TEXT,
    "deskripsi" TEXT,
    "poin" INTEGER NOT NULL DEFAULT 0,
    "tindakan" TEXT,
    "pencatat" TEXT,
    "bukti" TEXT,
    "status" TEXT NOT NULL DEFAULT 'AKTIF',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "pelanggaran_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "prestasi" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "siswaId" TEXT NOT NULL,
    "tanggal" TIMESTAMP(3) NOT NULL,
    "nama" TEXT NOT NULL,
    "jenis" TEXT,
    "tingkat" TEXT,
    "peringkat" TEXT,
    "penyelenggara" TEXT,
    "sertifikat" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "prestasi_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ekstrakurikuler" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "nama" TEXT NOT NULL,
    "pembina" TEXT,
    "jadwal" TEXT,
    "deskripsi" TEXT,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "ekstrakurikuler_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ekskul_anggota" (
    "id" TEXT NOT NULL,
    "ekskulId" TEXT NOT NULL,
    "siswaId" TEXT NOT NULL,
    "jabatan" TEXT,
    "tahunAjaran" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "ekskul_anggota_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "beasiswa" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "siswaId" TEXT NOT NULL,
    "nama" TEXT NOT NULL,
    "sumber" TEXT,
    "nominal" DOUBLE PRECISION,
    "tanggalMulai" TIMESTAMP(3),
    "tanggalSelesai" TIMESTAMP(3),
    "status" TEXT NOT NULL DEFAULT 'AKTIF',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "beasiswa_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "mata_pelajaran" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "kode" TEXT NOT NULL,
    "nama" TEXT NOT NULL,
    "kelompok" TEXT,
    "jamPerMinggu" INTEGER,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "mata_pelajaran_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "jadwal_pelajaran" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "tahunAjaran" TEXT,
    "hari" TEXT NOT NULL,
    "jamKe" INTEGER NOT NULL,
    "jamMulai" TEXT NOT NULL,
    "jamSelesai" TEXT NOT NULL,
    "mapelId" TEXT NOT NULL,
    "guruId" TEXT NOT NULL,
    "rombelId" TEXT NOT NULL,
    "ruangan" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "jadwal_pelajaran_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "kalender_pendidikan" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "tahunAjaran" TEXT,
    "tanggal" TIMESTAMP(3) NOT NULL,
    "keterangan" TEXT NOT NULL,
    "jenis" TEXT NOT NULL,
    "isLibur" BOOLEAN NOT NULL DEFAULT false,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "kalender_pendidikan_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "nilai" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "siswaId" TEXT NOT NULL,
    "mapelId" TEXT NOT NULL,
    "tahunAjaran" TEXT NOT NULL,
    "semester" INTEGER NOT NULL,
    "jenis" TEXT NOT NULL,
    "nilaiAngka" DOUBLE PRECISION,
    "nilaiHuruf" TEXT,
    "deskripsi" TEXT,
    "penilaiId" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "nilai_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "rapor" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "siswaId" TEXT NOT NULL,
    "tahunAjaran" TEXT NOT NULL,
    "semester" INTEGER NOT NULL,
    "nilaiRataRata" DOUBLE PRECISION,
    "totalHadir" INTEGER,
    "totalSakit" INTEGER,
    "totalIzin" INTEGER,
    "totalAlpa" INTEGER,
    "catatanWaliKelas" TEXT,
    "catatanKepsek" TEXT,
    "statusNaik" TEXT,
    "filePdf" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "rapor_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "lms_materi" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "mapelId" TEXT NOT NULL,
    "judul" TEXT NOT NULL,
    "bab" TEXT,
    "subBab" TEXT,
    "konten" TEXT,
    "fileUrl" TEXT,
    "tipeFile" TEXT,
    "urutan" INTEGER NOT NULL DEFAULT 0,
    "isPublished" BOOLEAN NOT NULL DEFAULT false,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "lms_materi_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "lms_progress" (
    "id" TEXT NOT NULL,
    "materiId" TEXT NOT NULL,
    "siswaId" TEXT NOT NULL,
    "isCompleted" BOOLEAN NOT NULL DEFAULT false,
    "completedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "lms_progress_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "lms_tugas" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "mapelId" TEXT NOT NULL,
    "judul" TEXT NOT NULL,
    "deskripsi" TEXT,
    "fileUrl" TEXT,
    "deadline" TIMESTAMP(3),
    "nilaiMax" DOUBLE PRECISION DEFAULT 100,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "lms_tugas_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "lms_tugas_submission" (
    "id" TEXT NOT NULL,
    "tugasId" TEXT NOT NULL,
    "siswaId" TEXT NOT NULL,
    "fileUrl" TEXT,
    "jawaban" TEXT,
    "nilai" DOUBLE PRECISION,
    "komentar" TEXT,
    "dinilaiOleh" TEXT,
    "dinilaiAt" TIMESTAMP(3),
    "submittedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "lms_tugas_submission_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "lms_forum" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "mapelId" TEXT NOT NULL,
    "judul" TEXT NOT NULL,
    "konten" TEXT,
    "authorId" TEXT NOT NULL,
    "isPinned" BOOLEAN NOT NULL DEFAULT false,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "lms_forum_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "lms_forum_reply" (
    "id" TEXT NOT NULL,
    "forumId" TEXT NOT NULL,
    "authorId" TEXT NOT NULL,
    "konten" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "lms_forum_reply_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "bank_soal" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "mapelId" TEXT NOT NULL,
    "pertanyaan" TEXT NOT NULL,
    "tipeSoal" TEXT NOT NULL,
    "opsiA" TEXT,
    "opsiB" TEXT,
    "opsiC" TEXT,
    "opsiD" TEXT,
    "opsiE" TEXT,
    "jawabanBenar" TEXT,
    "bobot" DOUBLE PRECISION DEFAULT 1,
    "tingkat" TEXT,
    "pembahasan" TEXT,
    "kd" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "bank_soal_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ujian" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "judul" TEXT NOT NULL,
    "jenis" TEXT NOT NULL,
    "mapelId" TEXT,
    "tanggalMulai" TIMESTAMP(3) NOT NULL,
    "tanggalSelesai" TIMESTAMP(3) NOT NULL,
    "durasi" INTEGER NOT NULL,
    "acakSoal" BOOLEAN NOT NULL DEFAULT true,
    "acakOpsi" BOOLEAN NOT NULL DEFAULT true,
    "tampilNilai" BOOLEAN NOT NULL DEFAULT true,
    "nilaiMinimum" DOUBLE PRECISION,
    "targetRombel" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "ujian_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ujian_soal" (
    "id" TEXT NOT NULL,
    "ujianId" TEXT NOT NULL,
    "bankSoalId" TEXT NOT NULL,
    "urutan" INTEGER NOT NULL,

    CONSTRAINT "ujian_soal_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ujian_hasil" (
    "id" TEXT NOT NULL,
    "ujianId" TEXT NOT NULL,
    "siswaId" TEXT NOT NULL,
    "jawaban" TEXT,
    "nilaiTotal" DOUBLE PRECISION,
    "benar" INTEGER,
    "salah" INTEGER,
    "kosong" INTEGER,
    "mulaiAt" TIMESTAMP(3),
    "selesaiAt" TIMESTAMP(3),
    "status" TEXT NOT NULL DEFAULT 'BELUM',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "ujian_hasil_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "absensi_harian_siswa" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "siswaId" TEXT,
    "userId" TEXT NOT NULL,
    "tanggal" DATE NOT NULL,
    "status" TEXT NOT NULL DEFAULT 'ALPA',
    "jamMasuk" TIMESTAMP(3),
    "latMasuk" DOUBLE PRECISION,
    "lonMasuk" DOUBLE PRECISION,
    "fotoMasuk" TEXT,
    "jarakMasuk" DOUBLE PRECISION,
    "metodeAbsenMasuk" TEXT,
    "jamPulang" TIMESTAMP(3),
    "latPulang" DOUBLE PRECISION,
    "lonPulang" DOUBLE PRECISION,
    "fotoPulang" TEXT,
    "jarakPulang" DOUBLE PRECISION,
    "metodePulang" TEXT,
    "keterangan" TEXT,
    "buktiIzin" TEXT,
    "validasiOleh" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "absensi_harian_siswa_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "absensi_harian_gtk" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "tanggal" DATE NOT NULL,
    "status" TEXT NOT NULL DEFAULT 'ALPA',
    "jamMasuk" TIMESTAMP(3),
    "latMasuk" DOUBLE PRECISION,
    "lonMasuk" DOUBLE PRECISION,
    "fotoMasuk" TEXT,
    "jarakMasuk" DOUBLE PRECISION,
    "metodeAbsenMasuk" TEXT,
    "jamPulang" TIMESTAMP(3),
    "latPulang" DOUBLE PRECISION,
    "lonPulang" DOUBLE PRECISION,
    "fotoPulang" TEXT,
    "jarakPulang" DOUBLE PRECISION,
    "metodePulang" TEXT,
    "keterangan" TEXT,
    "buktiIzin" TEXT,
    "jenisCuti" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "absensi_harian_gtk_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "absensi_per_mapel" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "guruId" TEXT NOT NULL,
    "rombelId" TEXT NOT NULL,
    "mapelId" TEXT,
    "tanggal" DATE NOT NULL,
    "jamKe" INTEGER NOT NULL,
    "materi" TEXT,
    "catatan" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "absensi_per_mapel_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "absensi_per_mapel_detail" (
    "id" TEXT NOT NULL,
    "absensiMapelId" TEXT NOT NULL,
    "siswaId" TEXT NOT NULL,
    "status" TEXT NOT NULL DEFAULT 'HADIR',
    "catatan" TEXT,

    CONSTRAINT "absensi_per_mapel_detail_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "pengajuan_izin" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "tipe" TEXT NOT NULL,
    "tanggalMulai" DATE NOT NULL,
    "tanggalSelesai" DATE NOT NULL,
    "jenis" TEXT NOT NULL,
    "alasan" TEXT,
    "bukti" TEXT,
    "status" TEXT NOT NULL DEFAULT 'PENDING',
    "approvedBy" TEXT,
    "approvedAt" TIMESTAMP(3),
    "catatan" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "pengajuan_izin_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "rfid_cards" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "uid" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "tipe" TEXT NOT NULL,
    "status" TEXT NOT NULL DEFAULT 'ACTIVE',
    "tanggalCetak" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "rfid_cards_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "rfid_readers" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "nama" TEXT NOT NULL,
    "lokasi" TEXT NOT NULL,
    "ipAddress" TEXT,
    "tipe" TEXT,
    "status" TEXT NOT NULL DEFAULT 'ACTIVE',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "rfid_readers_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "rfid_events" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "cardId" TEXT NOT NULL,
    "readerId" TEXT,
    "eventType" TEXT NOT NULL,
    "timestamp" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "metadata" TEXT,

    CONSTRAINT "rfid_events_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "bk_konseling" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "siswaId" TEXT NOT NULL,
    "konselorId" TEXT NOT NULL,
    "jenis" TEXT NOT NULL,
    "bidang" TEXT,
    "tanggal" TIMESTAMP(3) NOT NULL,
    "masalah" TEXT,
    "tujuan" TEXT,
    "pendekatan" TEXT,
    "proses" TEXT,
    "hasil" TEXT,
    "tindakLanjut" TEXT,
    "isRahasia" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "bk_konseling_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "bk_kasus" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "siswaId" TEXT NOT NULL,
    "konselorId" TEXT NOT NULL,
    "tanggal" TIMESTAMP(3) NOT NULL,
    "kategori" TEXT,
    "deskripsi" TEXT,
    "tingkatResiko" TEXT,
    "penanganan" TEXT,
    "homeVisit" BOOLEAN NOT NULL DEFAULT false,
    "panggilanOrtu" BOOLEAN NOT NULL DEFAULT false,
    "rujukan" TEXT,
    "status" TEXT NOT NULL DEFAULT 'BERJALAN',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "bk_kasus_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "bk_asesmen" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "siswaId" TEXT NOT NULL,
    "jenis" TEXT NOT NULL,
    "tanggal" TIMESTAMP(3) NOT NULL,
    "hasil" TEXT,
    "rekomendasi" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "bk_asesmen_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "bk_program_kerja" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "tahunAjaran" TEXT NOT NULL,
    "layanan" TEXT NOT NULL,
    "kegiatan" TEXT NOT NULL,
    "sasaran" TEXT,
    "target" TEXT,
    "pelaksanaan" TEXT,
    "hasil" TEXT,
    "evaluasi" TEXT,
    "status" TEXT NOT NULL DEFAULT 'RENCANA',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "bk_program_kerja_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "anggaran" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "tahunAjaran" TEXT NOT NULL,
    "jenis" TEXT NOT NULL,
    "sumberDana" TEXT,
    "totalAnggaran" DOUBLE PRECISION NOT NULL DEFAULT 0,
    "totalRealisasi" DOUBLE PRECISION NOT NULL DEFAULT 0,
    "status" TEXT NOT NULL DEFAULT 'DRAFT',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "anggaran_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "anggaran_item" (
    "id" TEXT NOT NULL,
    "anggaranId" TEXT NOT NULL,
    "kodeRekening" TEXT,
    "uraian" TEXT NOT NULL,
    "program" TEXT,
    "kegiatan" TEXT,
    "volume" INTEGER,
    "satuan" TEXT,
    "hargaSatuan" DOUBLE PRECISION,
    "jumlahAnggaran" DOUBLE PRECISION NOT NULL DEFAULT 0,
    "jumlahRealisasi" DOUBLE PRECISION NOT NULL DEFAULT 0,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "anggaran_item_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "transaksi" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "tanggal" TIMESTAMP(3) NOT NULL,
    "jenis" TEXT NOT NULL,
    "kategori" TEXT,
    "uraian" TEXT NOT NULL,
    "jumlah" DOUBLE PRECISION NOT NULL,
    "sumberDana" TEXT,
    "nomorBukti" TEXT,
    "fileBukti" TEXT,
    "ppn" DOUBLE PRECISION DEFAULT 0,
    "pph" DOUBLE PRECISION DEFAULT 0,
    "anggaranItemId" TEXT,
    "status" TEXT NOT NULL DEFAULT 'DRAFT',
    "dibuatOleh" TEXT,
    "diverifikasiOleh" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "transaksi_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "kas_bank" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "nama" TEXT NOT NULL,
    "jenis" TEXT NOT NULL,
    "nomorRekening" TEXT,
    "atasNama" TEXT,
    "saldo" DOUBLE PRECISION NOT NULL DEFAULT 0,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "kas_bank_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "kas_bank_mutasi" (
    "id" TEXT NOT NULL,
    "kasBankId" TEXT NOT NULL,
    "tanggal" TIMESTAMP(3) NOT NULL,
    "jenis" TEXT NOT NULL,
    "uraian" TEXT NOT NULL,
    "jumlah" DOUBLE PRECISION NOT NULL,
    "saldoAkhir" DOUBLE PRECISION NOT NULL,
    "transaksiId" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "kas_bank_mutasi_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "pembayaran_spp" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "siswaId" TEXT NOT NULL,
    "bulan" INTEGER NOT NULL,
    "tahun" INTEGER NOT NULL,
    "nominal" DOUBLE PRECISION NOT NULL,
    "tanggalBayar" TIMESTAMP(3),
    "status" TEXT NOT NULL DEFAULT 'BELUM',
    "metode" TEXT,
    "bukti" TEXT,
    "petugasId" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "pembayaran_spp_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "surat" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "nomorSurat" TEXT,
    "tanggal" TIMESTAMP(3) NOT NULL,
    "jenis" TEXT NOT NULL,
    "kategori" TEXT,
    "perihal" TEXT NOT NULL,
    "dari" TEXT,
    "tujuan" TEXT,
    "isi" TEXT,
    "lampiran" TEXT,
    "status" TEXT NOT NULL DEFAULT 'DRAFT',
    "sifat" TEXT,
    "dibuatOleh" TEXT NOT NULL,
    "templateId" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "surat_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "disposisi" (
    "id" TEXT NOT NULL,
    "suratId" TEXT NOT NULL,
    "dari" TEXT NOT NULL,
    "kepada" TEXT NOT NULL,
    "instruksi" TEXT,
    "catatan" TEXT,
    "batasWaktu" TIMESTAMP(3),
    "status" TEXT NOT NULL DEFAULT 'BELUM',
    "selesaiAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "disposisi_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "template_surat" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "nama" TEXT NOT NULL,
    "kategori" TEXT NOT NULL,
    "konten" TEXT NOT NULL,
    "isDefault" BOOLEAN NOT NULL DEFAULT false,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "template_surat_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "arsip_digital" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "nama" TEXT NOT NULL,
    "kategori" TEXT,
    "fileUrl" TEXT NOT NULL,
    "fileType" TEXT,
    "ukuranBytes" INTEGER,
    "deskripsi" TEXT,
    "uploadOleh" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "arsip_digital_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "rapat" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "judul" TEXT NOT NULL,
    "tanggal" TIMESTAMP(3) NOT NULL,
    "waktu" TEXT,
    "tempat" TEXT,
    "agendaItems" TEXT,
    "undangan" TEXT,
    "daftarHadir" TEXT,
    "notulen" TEXT,
    "keputusan" TEXT,
    "tindakLanjut" TEXT,
    "fileLampiran" TEXT,
    "status" TEXT NOT NULL DEFAULT 'DIJADWALKAN',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "rapat_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "nomor_surat_config" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "kategori" TEXT NOT NULL,
    "prefix" TEXT NOT NULL,
    "counterTerakhir" INTEGER NOT NULL DEFAULT 0,
    "format" TEXT,
    "tahun" INTEGER NOT NULL,

    CONSTRAINT "nomor_surat_config_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ruangan" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "kode" TEXT NOT NULL,
    "nama" TEXT NOT NULL,
    "jenis" TEXT NOT NULL,
    "lantai" INTEGER,
    "luas" DOUBLE PRECISION,
    "kapasitas" INTEGER,
    "kondisi" TEXT,
    "foto" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "ruangan_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "inventaris" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "kodeBarang" TEXT,
    "namaBarang" TEXT NOT NULL,
    "kategori" TEXT,
    "merk" TEXT,
    "tahunPengadaan" INTEGER,
    "hargaPerolehan" DOUBLE PRECISION,
    "jumlah" INTEGER NOT NULL DEFAULT 1,
    "satuan" TEXT,
    "ruanganId" TEXT,
    "kondisi" TEXT NOT NULL DEFAULT 'BAIK',
    "penanggungJawab" TEXT,
    "qrCode" TEXT,
    "foto" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "inventaris_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "pemeliharaan" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "inventarisId" TEXT NOT NULL,
    "tanggal" TIMESTAMP(3) NOT NULL,
    "jenis" TEXT NOT NULL,
    "deskripsi" TEXT,
    "biaya" DOUBLE PRECISION,
    "pelaksana" TEXT,
    "hasil" TEXT,
    "fotoBefore" TEXT,
    "fotoAfter" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "pemeliharaan_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "pengadaan" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "nomorPengadaan" TEXT,
    "tanggal" TIMESTAMP(3) NOT NULL,
    "sumberDana" TEXT,
    "totalBiaya" DOUBLE PRECISION NOT NULL DEFAULT 0,
    "status" TEXT NOT NULL DEFAULT 'DRAFT',
    "diajukanOleh" TEXT,
    "disetujuiOleh" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "pengadaan_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "pengadaan_item" (
    "id" TEXT NOT NULL,
    "pengadaanId" TEXT NOT NULL,
    "inventarisId" TEXT,
    "namaBarang" TEXT NOT NULL,
    "jumlah" INTEGER NOT NULL,
    "satuan" TEXT,
    "hargaSatuan" DOUBLE PRECISION,
    "total" DOUBLE PRECISION,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "pengadaan_item_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "bengkel_motor" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "noPolisi" TEXT,
    "merk" TEXT,
    "tipe" TEXT,
    "tahun" INTEGER,
    "noRangka" TEXT,
    "noMesin" TEXT,
    "warna" TEXT,
    "pemilik" TEXT,
    "kondisi" TEXT,
    "foto" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "bengkel_motor_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "bengkel_servis" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "motorId" TEXT NOT NULL,
    "tanggal" TIMESTAMP(3) NOT NULL,
    "jenis" TEXT NOT NULL,
    "keluhan" TEXT,
    "diagnosis" TEXT,
    "tindakan" TEXT,
    "spareParts" TEXT,
    "biayaJasa" DOUBLE PRECISION,
    "biayaSparepart" DOUBLE PRECISION,
    "totalBiaya" DOUBLE PRECISION,
    "siswaIds" TEXT,
    "guruPembimbing" TEXT,
    "status" TEXT NOT NULL DEFAULT 'BARU',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "bengkel_servis_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "bengkel_alat_bahan" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "nama" TEXT NOT NULL,
    "kategori" TEXT NOT NULL,
    "jenis" TEXT,
    "stok" INTEGER NOT NULL DEFAULT 0,
    "stokMinimum" INTEGER NOT NULL DEFAULT 5,
    "satuan" TEXT,
    "kondisi" TEXT,
    "lokasi" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "bengkel_alat_bahan_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "bengkel_k3" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "tanggal" TIMESTAMP(3) NOT NULL,
    "jenis" TEXT NOT NULL,
    "lokasi" TEXT,
    "deskripsi" TEXT,
    "korban" TEXT,
    "tindakan" TEXT,
    "pencatat" TEXT,
    "foto" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "bengkel_k3_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "bengkel_praktikum" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "tanggal" TIMESTAMP(3) NOT NULL,
    "judul" TEXT NOT NULL,
    "kompetensi" TEXT,
    "rombelId" TEXT,
    "guruId" TEXT,
    "alatDigunakan" TEXT,
    "bahanDigunakan" TEXT,
    "hasilPenilaian" TEXT,
    "catatan" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "bengkel_praktikum_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "perpus_buku" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "isbn" TEXT,
    "judul" TEXT NOT NULL,
    "pengarang" TEXT,
    "penerbit" TEXT,
    "tahunTerbit" INTEGER,
    "kategori" TEXT,
    "subKategori" TEXT,
    "rak" TEXT,
    "jumlahTotal" INTEGER NOT NULL DEFAULT 1,
    "jumlahTersedia" INTEGER NOT NULL DEFAULT 1,
    "rfidTag" TEXT,
    "cover" TEXT,
    "deskripsi" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "perpus_buku_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "perpus_peminjaman" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "bukuId" TEXT NOT NULL,
    "siswaId" TEXT,
    "peminjamNama" TEXT,
    "tanggalPinjam" TIMESTAMP(3) NOT NULL,
    "tanggalKembali" TIMESTAMP(3),
    "tanggalHarusKembali" TIMESTAMP(3) NOT NULL,
    "denda" DOUBLE PRECISION NOT NULL DEFAULT 0,
    "dendaDibayar" BOOLEAN NOT NULL DEFAULT false,
    "status" TEXT NOT NULL DEFAULT 'DIPINJAM',
    "petugasId" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "perpus_peminjaman_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "perpus_anggota" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "userId" TEXT,
    "nama" TEXT NOT NULL,
    "jenis" TEXT NOT NULL,
    "nomorAnggota" TEXT,
    "rfidCard" TEXT,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "perpus_anggota_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "perpus_kunjungan" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "pengunjungId" TEXT,
    "nama" TEXT,
    "jenis" TEXT,
    "tanggal" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "tujuan" TEXT,
    "metodeCheckin" TEXT,

    CONSTRAINT "perpus_kunjungan_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "perpus_literasi" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "judul" TEXT NOT NULL,
    "jenis" TEXT,
    "tanggal" TIMESTAMP(3),
    "deskripsi" TEXT,
    "peserta" TEXT,
    "hasil" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "perpus_literasi_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "lab_alat_bahan" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "labJenis" TEXT NOT NULL,
    "nama" TEXT NOT NULL,
    "kategori" TEXT NOT NULL,
    "merk" TEXT,
    "stok" INTEGER NOT NULL DEFAULT 0,
    "stokMinimum" INTEGER NOT NULL DEFAULT 2,
    "satuan" TEXT,
    "kondisi" TEXT,
    "lokasi" TEXT,
    "tanggalKalibrasi" TIMESTAMP(3),
    "foto" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "lab_alat_bahan_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "lab_praktikum" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "labJenis" TEXT NOT NULL,
    "tanggal" TIMESTAMP(3) NOT NULL,
    "judul" TEXT NOT NULL,
    "kompetensi" TEXT,
    "rombelId" TEXT,
    "guruId" TEXT,
    "alatDigunakan" TEXT,
    "bahanDigunakan" TEXT,
    "prosedur" TEXT,
    "hasil" TEXT,
    "kesimpulan" TEXT,
    "catatan" TEXT,
    "foto" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "lab_praktikum_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "lab_proyek" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "labJenis" TEXT NOT NULL,
    "judul" TEXT NOT NULL,
    "deskripsi" TEXT,
    "siswaIds" TEXT,
    "guruId" TEXT,
    "tanggalMulai" TIMESTAMP(3),
    "tanggalSelesai" TIMESTAMP(3),
    "status" TEXT NOT NULL DEFAULT 'RENCANA',
    "hasilProduk" TEXT,
    "dokumentasi" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "lab_proyek_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "lab_jadwal_penggunaan" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "labJenis" TEXT NOT NULL,
    "hari" TEXT NOT NULL,
    "jamKe" INTEGER NOT NULL,
    "rombelId" TEXT,
    "guruId" TEXT,
    "kegiatan" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "lab_jadwal_penggunaan_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "marketplace_kategori" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "nama" TEXT NOT NULL,
    "icon" TEXT,
    "deskripsi" TEXT,
    "urutan" INTEGER NOT NULL DEFAULT 0,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "marketplace_kategori_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "marketplace_toko" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "pemilikId" TEXT NOT NULL,
    "siswaId" TEXT,
    "nama" TEXT NOT NULL,
    "deskripsi" TEXT,
    "logo" TEXT,
    "banner" TEXT,
    "rating" DOUBLE PRECISION DEFAULT 0,
    "totalPenjualan" INTEGER NOT NULL DEFAULT 0,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "marketplace_toko_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "marketplace_produk" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "tokoId" TEXT NOT NULL,
    "kategoriId" TEXT,
    "nama" TEXT NOT NULL,
    "deskripsi" TEXT,
    "harga" DOUBLE PRECISION NOT NULL,
    "stok" INTEGER NOT NULL DEFAULT 0,
    "satuan" TEXT,
    "tipe" TEXT NOT NULL DEFAULT 'PRODUK',
    "status" TEXT NOT NULL DEFAULT 'PENDING',
    "moderasiNote" TEXT,
    "moderasiOleh" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "marketplace_produk_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "marketplace_produk_foto" (
    "id" TEXT NOT NULL,
    "produkId" TEXT NOT NULL,
    "url" TEXT NOT NULL,
    "urutan" INTEGER NOT NULL DEFAULT 0,

    CONSTRAINT "marketplace_produk_foto_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "marketplace_order" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "nomorOrder" TEXT,
    "pembeliId" TEXT NOT NULL,
    "totalHarga" DOUBLE PRECISION NOT NULL,
    "metodeBayar" TEXT,
    "statusBayar" TEXT NOT NULL DEFAULT 'PENDING',
    "statusOrder" TEXT NOT NULL DEFAULT 'BARU',
    "catatan" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "marketplace_order_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "marketplace_order_item" (
    "id" TEXT NOT NULL,
    "orderId" TEXT NOT NULL,
    "produkId" TEXT NOT NULL,
    "jumlah" INTEGER NOT NULL,
    "hargaSatuan" DOUBLE PRECISION NOT NULL,
    "subtotal" DOUBLE PRECISION NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "marketplace_order_item_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "marketplace_pembayaran" (
    "id" TEXT NOT NULL,
    "orderId" TEXT NOT NULL,
    "metode" TEXT NOT NULL,
    "jumlah" DOUBLE PRECISION NOT NULL,
    "bukti" TEXT,
    "verifikasiOleh" TEXT,
    "status" TEXT NOT NULL DEFAULT 'PENDING',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "marketplace_pembayaran_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "marketplace_review" (
    "id" TEXT NOT NULL,
    "produkId" TEXT NOT NULL,
    "reviewerId" TEXT NOT NULL,
    "rating" INTEGER NOT NULL,
    "komentar" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "marketplace_review_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "marketplace_saldo" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "tokoId" TEXT NOT NULL,
    "saldo" DOUBLE PRECISION NOT NULL DEFAULT 0,
    "totalPendapatan" DOUBLE PRECISION NOT NULL DEFAULT 0,
    "totalPenarikan" DOUBLE PRECISION NOT NULL DEFAULT 0,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "marketplace_saldo_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "marketplace_penarikan" (
    "id" TEXT NOT NULL,
    "saldoId" TEXT NOT NULL,
    "jumlah" DOUBLE PRECISION NOT NULL,
    "metode" TEXT NOT NULL,
    "status" TEXT NOT NULL DEFAULT 'PENDING',
    "approvedBy" TEXT,
    "catatan" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "marketplace_penarikan_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "marketplace_chat" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "senderId" TEXT NOT NULL,
    "receiverId" TEXT NOT NULL,
    "produkId" TEXT,
    "pesan" TEXT NOT NULL,
    "isRead" BOOLEAN NOT NULL DEFAULT false,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "marketplace_chat_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ewallet_akun" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "saldo" DOUBLE PRECISION NOT NULL DEFAULT 0,
    "limitHarian" DOUBLE PRECISION,
    "pin" TEXT,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "ewallet_akun_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ewallet_topup" (
    "id" TEXT NOT NULL,
    "akunId" TEXT NOT NULL,
    "jumlah" DOUBLE PRECISION NOT NULL,
    "metode" TEXT NOT NULL,
    "bukti" TEXT,
    "status" TEXT NOT NULL DEFAULT 'PENDING',
    "approvedBy" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "ewallet_topup_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ewallet_transaksi" (
    "id" TEXT NOT NULL,
    "akunId" TEXT NOT NULL,
    "jenis" TEXT NOT NULL,
    "jumlah" DOUBLE PRECISION NOT NULL,
    "saldoSebelum" DOUBLE PRECISION NOT NULL,
    "saldoSesudah" DOUBLE PRECISION NOT NULL,
    "referensi" TEXT,
    "referensiTipe" TEXT,
    "keterangan" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "ewallet_transaksi_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "kantin" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "nama" TEXT NOT NULL,
    "pemilik" TEXT,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "kantin_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "kantin_menu" (
    "id" TEXT NOT NULL,
    "kantinId" TEXT NOT NULL,
    "nama" TEXT NOT NULL,
    "kategori" TEXT,
    "harga" DOUBLE PRECISION NOT NULL,
    "stok" INTEGER NOT NULL DEFAULT 0,
    "foto" TEXT,
    "isAvailable" BOOLEAN NOT NULL DEFAULT true,
    "kalori" INTEGER,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "kantin_menu_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "kantin_order" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "kantinId" TEXT NOT NULL,
    "pembeliId" TEXT NOT NULL,
    "totalHarga" DOUBLE PRECISION NOT NULL,
    "metodeBayar" TEXT NOT NULL,
    "status" TEXT NOT NULL DEFAULT 'BARU',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "kantin_order_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "kantin_order_item" (
    "id" TEXT NOT NULL,
    "orderId" TEXT NOT NULL,
    "menuId" TEXT NOT NULL,
    "jumlah" INTEGER NOT NULL,
    "subtotal" DOUBLE PRECISION NOT NULL,

    CONSTRAINT "kantin_order_item_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "kantin_stok" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "nama" TEXT NOT NULL,
    "kategori" TEXT,
    "stok" INTEGER NOT NULL DEFAULT 0,
    "stokMinimum" INTEGER NOT NULL DEFAULT 5,
    "satuan" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "kantin_stok_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "kantin_kebersihan" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "tanggal" DATE NOT NULL,
    "area" TEXT NOT NULL,
    "status" TEXT NOT NULL DEFAULT 'BELUM',
    "petugasId" TEXT,
    "foto" TEXT,
    "catatan" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "kantin_kebersihan_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "satpam_shift" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "petugasId" TEXT NOT NULL,
    "hari" TEXT NOT NULL,
    "jamMulai" TEXT NOT NULL,
    "jamSelesai" TEXT NOT NULL,
    "area" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "satpam_shift_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "satpam_visitor" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "nama" TEXT NOT NULL,
    "nik" TEXT,
    "instansi" TEXT,
    "keperluan" TEXT,
    "bertemu" TEXT,
    "bertemuUserId" TEXT,
    "foto" TEXT,
    "kartuVisitor" TEXT,
    "jamMasuk" TIMESTAMP(3) NOT NULL,
    "jamKeluar" TIMESTAMP(3),
    "petugasId" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "satpam_visitor_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "satpam_izin_keluar" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "siswaId" TEXT NOT NULL,
    "alasan" TEXT,
    "disetujuiOleh" TEXT,
    "jamKeluar" TIMESTAMP(3),
    "jamKembali" TIMESTAMP(3),
    "scanOleh" TEXT,
    "status" TEXT NOT NULL DEFAULT 'PENDING',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "satpam_izin_keluar_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "satpam_patroli" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "petugasId" TEXT NOT NULL,
    "tanggal" TIMESTAMP(3) NOT NULL,
    "pos" TEXT,
    "temuan" TEXT,
    "fotoTemuan" TEXT,
    "status" TEXT NOT NULL DEFAULT 'BERJALAN',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "satpam_patroli_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "satpam_insiden" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "tanggal" TIMESTAMP(3) NOT NULL,
    "jenis" TEXT NOT NULL,
    "lokasi" TEXT,
    "deskripsi" TEXT,
    "korban" TEXT,
    "saksi" TEXT,
    "tindakan" TEXT,
    "foto" TEXT,
    "eskalasi" TEXT,
    "pencatat" TEXT,
    "status" TEXT NOT NULL DEFAULT 'OPEN',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "satpam_insiden_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "satpam_cctv" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "nama" TEXT NOT NULL,
    "lokasi" TEXT NOT NULL,
    "ipAddress" TEXT,
    "status" TEXT NOT NULL DEFAULT 'AKTIF',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "satpam_cctv_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "uks_data_kesehatan" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "siswaId" TEXT NOT NULL,
    "golonganDarah" TEXT,
    "tinggi" DOUBLE PRECISION,
    "berat" DOUBLE PRECISION,
    "riwayatPenyakit" TEXT,
    "alergi" TEXT,
    "alergiObat" TEXT,
    "kondisiKhusus" TEXT,
    "vaksinasi" TEXT,
    "kontakDarurat" TEXT,
    "teleponDarurat" TEXT,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "uks_data_kesehatan_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "uks_kunjungan" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "siswaId" TEXT NOT NULL,
    "tanggal" TIMESTAMP(3) NOT NULL,
    "keluhan" TEXT,
    "suhu" DOUBLE PRECISION,
    "tekananDarah" TEXT,
    "pemeriksaan" TEXT,
    "tindakan" TEXT NOT NULL,
    "obatDiberikan" TEXT,
    "rujukKe" TEXT,
    "izinPulang" BOOLEAN NOT NULL DEFAULT false,
    "notifOrtu" BOOLEAN NOT NULL DEFAULT false,
    "petugasId" TEXT,
    "catatan" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "uks_kunjungan_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "uks_obat" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "nama" TEXT NOT NULL,
    "kategori" TEXT,
    "stok" INTEGER NOT NULL DEFAULT 0,
    "stokMinimum" INTEGER NOT NULL DEFAULT 5,
    "satuan" TEXT,
    "kadaluarsa" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "uks_obat_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "uks_screening" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "jenis" TEXT NOT NULL,
    "tanggal" TIMESTAMP(3) NOT NULL,
    "targetRombel" TEXT,
    "hasilRingkasan" TEXT,
    "jumlahPeserta" INTEGER,
    "temuanMasalah" INTEGER,
    "tindakLanjut" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "uks_screening_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "uks_rujukan" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "siswaId" TEXT NOT NULL,
    "tanggal" TIMESTAMP(3) NOT NULL,
    "tujuan" TEXT NOT NULL,
    "namaFasilitas" TEXT,
    "alasan" TEXT,
    "hasilRujukan" TEXT,
    "notifOrtu" BOOLEAN NOT NULL DEFAULT false,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "uks_rujukan_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "transportasi_kendaraan" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "namaKendaraan" TEXT NOT NULL,
    "jenisKendaraan" TEXT NOT NULL,
    "platNomor" TEXT,
    "merk" TEXT,
    "tahun" INTEGER,
    "kapasitas" INTEGER,
    "kondisi" TEXT NOT NULL DEFAULT 'BAIK',
    "asuransi" TEXT,
    "pajak" TIMESTAMP(3),
    "sopirId" TEXT,
    "foto" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "transportasi_kendaraan_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "transportasi_sopir" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "userId" TEXT,
    "nama" TEXT NOT NULL,
    "sim" TEXT,
    "jenisSim" TEXT,
    "telepon" TEXT,
    "alamat" TEXT,
    "foto" TEXT,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "transportasi_sopir_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "transportasi_rute" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "nama" TEXT NOT NULL,
    "kendaraanId" TEXT,
    "halte" TEXT,
    "estimasiWaktu" INTEGER,
    "biayaBulanan" DOUBLE PRECISION,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "transportasi_rute_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "transportasi_siswa" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "siswaId" TEXT NOT NULL,
    "ruteId" TEXT NOT NULL,
    "halteNaik" TEXT,
    "halteTurun" TEXT,
    "tahunAjaran" TEXT,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "transportasi_siswa_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "transportasi_trip" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "kendaraanId" TEXT NOT NULL,
    "sopirId" TEXT,
    "tanggal" DATE NOT NULL,
    "jenis" TEXT NOT NULL,
    "jamBerangkat" TIMESTAMP(3),
    "jamTiba" TIMESTAMP(3),
    "gpsLog" TEXT,
    "status" TEXT NOT NULL DEFAULT 'BELUM',
    "catatan" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "transportasi_trip_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "transportasi_maintenance" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "kendaraanId" TEXT NOT NULL,
    "tanggal" TIMESTAMP(3) NOT NULL,
    "jenis" TEXT NOT NULL,
    "deskripsi" TEXT,
    "biaya" DOUBLE PRECISION,
    "kmOdometer" INTEGER,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "transportasi_maintenance_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "alumni" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "tahunLulus" INTEGER NOT NULL,
    "jurusan" TEXT,
    "nisn" TEXT,
    "telepon" TEXT,
    "email" TEXT,
    "alamat" TEXT,
    "foto" TEXT,
    "statusKarier" TEXT,
    "namaPerusahaan" TEXT,
    "posisi" TEXT,
    "namaKampus" TEXT,
    "programStudi" TEXT,
    "penghasilan" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "alumni_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "alumni_tracer_study" (
    "id" TEXT NOT NULL,
    "alumniId" TEXT NOT NULL,
    "tahunSurvey" INTEGER NOT NULL,
    "status" TEXT NOT NULL,
    "detail" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "alumni_tracer_study_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "alumni_lowongan" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "dipostingOleh" TEXT,
    "perusahaan" TEXT NOT NULL,
    "posisi" TEXT NOT NULL,
    "deskripsi" TEXT,
    "syarat" TEXT,
    "lokasi" TEXT,
    "gaji" TEXT,
    "kontakEmail" TEXT,
    "deadline" TIMESTAMP(3),
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "alumni_lowongan_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "alumni_donasi" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "donaturId" TEXT,
    "nama" TEXT NOT NULL,
    "jumlah" DOUBLE PRECISION NOT NULL,
    "tanggal" TIMESTAMP(3) NOT NULL,
    "tujuan" TEXT,
    "bukti" TEXT,
    "status" TEXT NOT NULL DEFAULT 'PENDING',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "alumni_donasi_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "alumni_event" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "judul" TEXT NOT NULL,
    "deskripsi" TEXT,
    "tanggal" TIMESTAMP(3) NOT NULL,
    "tempat" TEXT,
    "jenis" TEXT,
    "peserta" TEXT,
    "foto" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "alumni_event_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "prakerin_perusahaan" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "nama" TEXT NOT NULL,
    "alamat" TEXT,
    "kota" TEXT,
    "telepon" TEXT,
    "email" TEXT,
    "bidang" TEXT,
    "kontakPerson" TEXT,
    "mouFile" TEXT,
    "mouMulai" TIMESTAMP(3),
    "mouSelesai" TIMESTAMP(3),
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "prakerin_perusahaan_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "prakerin_siswa" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "siswaId" TEXT NOT NULL,
    "perusahaanId" TEXT NOT NULL,
    "pembimbingSekolahId" TEXT,
    "pembimbingIndustri" TEXT,
    "tanggalMulai" TIMESTAMP(3) NOT NULL,
    "tanggalSelesai" TIMESTAMP(3),
    "status" TEXT NOT NULL DEFAULT 'AKTIF',
    "nilaiIndustri" DOUBLE PRECISION,
    "nilaiSekolah" DOUBLE PRECISION,
    "nilaiAkhir" DOUBLE PRECISION,
    "sertifikat" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "prakerin_siswa_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "prakerin_jurnal" (
    "id" TEXT NOT NULL,
    "prakerinId" TEXT NOT NULL,
    "tanggal" DATE NOT NULL,
    "kegiatan" TEXT NOT NULL,
    "hasil" TEXT,
    "foto" TEXT,
    "statusHadir" TEXT NOT NULL DEFAULT 'HADIR',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "prakerin_jurnal_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "industri_mitra" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "nama" TEXT NOT NULL,
    "alamat" TEXT,
    "bidang" TEXT,
    "kontakPerson" TEXT,
    "telepon" TEXT,
    "email" TEXT,
    "jenisMou" TEXT,
    "mouFile" TEXT,
    "mouTanggal" TIMESTAMP(3),
    "mouBerlaku" TIMESTAMP(3),
    "kerjaSama" TEXT,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "industri_mitra_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "sertifikasi_kompetensi" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "nama" TEXT NOT NULL,
    "lsp" TEXT,
    "skema" TEXT,
    "tanggal" TIMESTAMP(3),
    "peserta" TEXT,
    "jumlahLulus" INTEGER,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "sertifikasi_kompetensi_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "chat_rooms" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "nama" TEXT,
    "jenis" TEXT NOT NULL,
    "deskripsi" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "chat_rooms_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "chat_members" (
    "id" TEXT NOT NULL,
    "roomId" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "role" TEXT NOT NULL DEFAULT 'MEMBER',
    "joinedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "lastReadAt" TIMESTAMP(3),

    CONSTRAINT "chat_members_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "chat_messages" (
    "id" TEXT NOT NULL,
    "roomId" TEXT NOT NULL,
    "senderId" TEXT NOT NULL,
    "content" TEXT,
    "fileUrl" TEXT,
    "fileType" TEXT,
    "isDeleted" BOOLEAN NOT NULL DEFAULT false,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "chat_messages_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "pengumuman" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "judul" TEXT NOT NULL,
    "konten" TEXT NOT NULL,
    "jenis" TEXT NOT NULL DEFAULT 'INFO',
    "targetRole" TEXT,
    "targetRombel" TEXT,
    "lampiran" TEXT,
    "publishAt" TIMESTAMP(3),
    "isPublished" BOOLEAN NOT NULL DEFAULT false,
    "dibuatOleh" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "pengumuman_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "pengumuman_read" (
    "id" TEXT NOT NULL,
    "pengumumanId" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "readAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "pengumuman_read_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "survey" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "judul" TEXT NOT NULL,
    "deskripsi" TEXT,
    "jenis" TEXT,
    "targetRole" TEXT,
    "tanggalMulai" TIMESTAMP(3) NOT NULL,
    "tanggalSelesai" TIMESTAMP(3) NOT NULL,
    "isAnonymous" BOOLEAN NOT NULL DEFAULT false,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "dibuatOleh" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "survey_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "survey_pertanyaan" (
    "id" TEXT NOT NULL,
    "surveyId" TEXT NOT NULL,
    "pertanyaan" TEXT NOT NULL,
    "tipe" TEXT NOT NULL,
    "opsi" TEXT,
    "urutan" INTEGER NOT NULL DEFAULT 0,
    "wajib" BOOLEAN NOT NULL DEFAULT true,

    CONSTRAINT "survey_pertanyaan_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "survey_response" (
    "id" TEXT NOT NULL,
    "surveyId" TEXT NOT NULL,
    "responderId" TEXT,
    "jawaban" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "survey_response_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "galeri_album" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "judul" TEXT NOT NULL,
    "deskripsi" TEXT,
    "kategori" TEXT,
    "tanggal" TIMESTAMP(3),
    "cover" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "galeri_album_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "galeri_item" (
    "id" TEXT NOT NULL,
    "albumId" TEXT NOT NULL,
    "fileUrl" TEXT NOT NULL,
    "fileType" TEXT NOT NULL,
    "caption" TEXT,
    "uploadOleh" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "galeri_item_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "help_tickets" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "nomorTicket" TEXT,
    "judul" TEXT NOT NULL,
    "deskripsi" TEXT,
    "kategori" TEXT NOT NULL,
    "prioritas" TEXT NOT NULL DEFAULT 'NORMAL',
    "lokasi" TEXT,
    "foto" TEXT,
    "creatorId" TEXT NOT NULL,
    "assigneeId" TEXT,
    "status" TEXT NOT NULL DEFAULT 'OPEN',
    "rating" INTEGER,
    "resolvedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "help_tickets_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "help_ticket_comments" (
    "id" TEXT NOT NULL,
    "ticketId" TEXT NOT NULL,
    "authorId" TEXT NOT NULL,
    "konten" TEXT NOT NULL,
    "lampiran" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "help_ticket_comments_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ppdb_periode" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "tahunAjaran" TEXT NOT NULL,
    "nama" TEXT NOT NULL,
    "tanggalMulai" TIMESTAMP(3) NOT NULL,
    "tanggalSelesai" TIMESTAMP(3) NOT NULL,
    "kuotaTotal" INTEGER,
    "biayaPendaftaran" DOUBLE PRECISION,
    "persyaratan" TEXT,
    "isActive" BOOLEAN NOT NULL DEFAULT false,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "ppdb_periode_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ppdb_pendaftar" (
    "id" TEXT NOT NULL,
    "periodeId" TEXT NOT NULL,
    "nomorPendaftaran" TEXT,
    "namaLengkap" TEXT NOT NULL,
    "nik" TEXT,
    "nisn" TEXT,
    "tempatLahir" TEXT,
    "tanggalLahir" TIMESTAMP(3),
    "jenisKelamin" TEXT,
    "agama" TEXT,
    "alamat" TEXT,
    "telepon" TEXT,
    "email" TEXT,
    "asalSekolah" TEXT,
    "nilaiRapor" TEXT,
    "programKeahlianPilihan1" TEXT,
    "programKeahlianPilihan2" TEXT,
    "namaAyah" TEXT,
    "namaIbu" TEXT,
    "teleponOrtu" TEXT,
    "foto" TEXT,
    "status" TEXT NOT NULL DEFAULT 'MENDAFTAR',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "ppdb_pendaftar_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ppdb_dokumen" (
    "id" TEXT NOT NULL,
    "pendaftarId" TEXT NOT NULL,
    "jenis" TEXT NOT NULL,
    "fileUrl" TEXT NOT NULL,
    "isVerified" BOOLEAN NOT NULL DEFAULT false,
    "catatan" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "ppdb_dokumen_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ppdb_seleksi" (
    "id" TEXT NOT NULL,
    "pendaftarId" TEXT NOT NULL,
    "nilaiTes" DOUBLE PRECISION,
    "nilaiRapor" DOUBLE PRECISION,
    "nilaiTotal" DOUBLE PRECISION,
    "peringkat" INTEGER,
    "hasilSeleksi" TEXT,
    "catatan" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "ppdb_seleksi_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ppdb_daftar_ulang" (
    "id" TEXT NOT NULL,
    "pendaftarId" TEXT NOT NULL,
    "tanggal" TIMESTAMP(3) NOT NULL,
    "buktiPembayaran" TEXT,
    "nominalBayar" DOUBLE PRECISION,
    "status" TEXT NOT NULL DEFAULT 'PENDING',
    "petugasId" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "ppdb_daftar_ulang_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "dapodik_config" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "host" TEXT NOT NULL,
    "npsn" TEXT NOT NULL,
    "token" TEXT NOT NULL,
    "lastSync" TIMESTAMP(3),
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "dapodik_config_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "dapodik_sync_log" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "tanggal" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "jenis" TEXT NOT NULL,
    "jumlahData" INTEGER,
    "jumlahBaru" INTEGER,
    "jumlahUpdate" INTEGER,
    "jumlahSama" INTEGER,
    "status" TEXT NOT NULL,
    "detail" TEXT,
    "dijalankanOleh" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "dapodik_sync_log_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "mutu_standar" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "bidang" TEXT NOT NULL,
    "indikator" TEXT NOT NULL,
    "target" TEXT,
    "tahunAjaran" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "mutu_standar_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "mutu_evaluasi" (
    "id" TEXT NOT NULL,
    "standarId" TEXT NOT NULL,
    "periode" TEXT,
    "realisasi" TEXT,
    "persentase" DOUBLE PRECISION,
    "status" TEXT,
    "temuan" TEXT,
    "tindakanKorektif" TEXT,
    "rtl" TEXT,
    "picRtl" TEXT,
    "deadlineRtl" TIMESTAMP(3),
    "statusRtl" TEXT DEFAULT 'BELUM',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "mutu_evaluasi_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "kpi_sekolah" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "bidang" TEXT NOT NULL,
    "indikator" TEXT NOT NULL,
    "target" TEXT,
    "realisasi" TEXT,
    "persentase" DOUBLE PRECISION,
    "tahunAjaran" TEXT,
    "semester" INTEGER,
    "status" TEXT,
    "rtl" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "kpi_sekolah_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "program_kerja" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "tahunAjaran" TEXT NOT NULL,
    "bidang" TEXT NOT NULL,
    "program" TEXT NOT NULL,
    "kegiatan" TEXT,
    "sasaran" TEXT,
    "target" TEXT,
    "anggaran" DOUBLE PRECISION,
    "pelaksanaan" TEXT,
    "hasil" TEXT,
    "kendala" TEXT,
    "evaluasi" TEXT,
    "tindakLanjut" TEXT,
    "pic" TEXT,
    "deadline" TIMESTAMP(3),
    "status" TEXT NOT NULL DEFAULT 'RENCANA',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "program_kerja_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "pengaduan" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "pelapor" TEXT,
    "kategori" TEXT NOT NULL,
    "isi" TEXT NOT NULL,
    "bukti" TEXT,
    "status" TEXT NOT NULL DEFAULT 'BARU',
    "disposisiKe" TEXT,
    "penanganan" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "pengaduan_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "k3_lingkungan" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "jenis" TEXT NOT NULL,
    "tanggal" TIMESTAMP(3) NOT NULL,
    "lokasi" TEXT,
    "deskripsi" TEXT,
    "tindakan" TEXT,
    "pencatat" TEXT,
    "foto" TEXT,
    "status" TEXT NOT NULL DEFAULT 'OPEN',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "k3_lingkungan_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "tefa_unit" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "nama" TEXT NOT NULL,
    "bidang" TEXT,
    "deskripsi" TEXT,
    "penanggungJawab" TEXT,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "tefa_unit_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "tefa_produk_jasa" (
    "id" TEXT NOT NULL,
    "unitId" TEXT NOT NULL,
    "nama" TEXT NOT NULL,
    "jenis" TEXT NOT NULL,
    "harga" DOUBLE PRECISION,
    "deskripsi" TEXT,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "tefa_produk_jasa_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "tefa_pesanan" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "unitId" TEXT NOT NULL,
    "pelanggan" TEXT NOT NULL,
    "telepon" TEXT,
    "itemPesanan" TEXT,
    "totalBiaya" DOUBLE PRECISION,
    "siswaIds" TEXT,
    "guruId" TEXT,
    "status" TEXT NOT NULL DEFAULT 'BARU',
    "tanggalMasuk" TIMESTAMP(3) NOT NULL,
    "tanggalTarget" TIMESTAMP(3),
    "tanggalSelesai" TIMESTAMP(3),
    "catatan" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "tefa_pesanan_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "tugas_tambahan" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "tahunAjaran" TEXT NOT NULL DEFAULT '2026/2027',
    "semester" INTEGER NOT NULL DEFAULT 1,
    "roleJabatan" TEXT NOT NULL,
    "gtkId" TEXT,
    "urutan" INTEGER NOT NULL,
    "judulTugas" TEXT NOT NULL,
    "kategori" TEXT,
    "deskripsi" TEXT NOT NULL,
    "targetOutput" TEXT,
    "deadline" TIMESTAMP(3),
    "bobotKpi" DOUBLE PRECISION NOT NULL DEFAULT 10.0,
    "status" TEXT NOT NULL DEFAULT 'TERKUNCI',
    "tanggalMulai" TIMESTAMP(3),
    "tanggalSelesai" TIMESTAMP(3),
    "laporanHasil" TEXT,
    "buktiFisikUrl" TEXT,
    "buktiFisikType" TEXT,
    "buktiFisikVideoLink" TEXT,
    "namaFileBukti" TEXT,
    "catatanValidasi" TEXT,
    "nilaiSkor" DOUBLE PRECISION,
    "divalidasiOleh" TEXT,
    "tanggalValidasi" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "tugas_tambahan_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "tenants_kode_key" ON "tenants"("kode");

-- CreateIndex
CREATE UNIQUE INDEX "tenant_configs_tenantId_key_key" ON "tenant_configs"("tenantId", "key");

-- CreateIndex
CREATE UNIQUE INDEX "users_tenantId_username_key" ON "users"("tenantId", "username");

-- CreateIndex
CREATE INDEX "log_activities_tenantId_createdAt_idx" ON "log_activities"("tenantId", "createdAt");

-- CreateIndex
CREATE INDEX "log_activities_tenantId_module_createdAt_idx" ON "log_activities"("tenantId", "module", "createdAt");

-- CreateIndex
CREATE INDEX "notifications_userId_isRead_createdAt_idx" ON "notifications"("userId", "isRead", "createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "profil_sekolah_tenantId_key" ON "profil_sekolah"("tenantId");

-- CreateIndex
CREATE UNIQUE INDEX "program_keahlian_tenantId_kode_key" ON "program_keahlian"("tenantId", "kode");

-- CreateIndex
CREATE UNIQUE INDEX "tahun_ajaran_tenantId_nama_semester_key" ON "tahun_ajaran"("tenantId", "nama", "semester");

-- CreateIndex
CREATE UNIQUE INDEX "gtk_userId_key" ON "gtk"("userId");

-- CreateIndex
CREATE UNIQUE INDEX "siswa_userId_key" ON "siswa"("userId");

-- CreateIndex
CREATE UNIQUE INDEX "siswa_tenantId_nis_key" ON "siswa"("tenantId", "nis");

-- CreateIndex
CREATE UNIQUE INDEX "orang_tua_userId_key" ON "orang_tua"("userId");

-- CreateIndex
CREATE UNIQUE INDEX "orang_tua_siswa_orangTuaId_siswaId_key" ON "orang_tua_siswa"("orangTuaId", "siswaId");

-- CreateIndex
CREATE UNIQUE INDEX "rombel_tenantId_nama_tahunAjaranId_key" ON "rombel"("tenantId", "nama", "tahunAjaranId");

-- CreateIndex
CREATE UNIQUE INDEX "ekskul_anggota_ekskulId_siswaId_key" ON "ekskul_anggota"("ekskulId", "siswaId");

-- CreateIndex
CREATE UNIQUE INDEX "mata_pelajaran_tenantId_kode_key" ON "mata_pelajaran"("tenantId", "kode");

-- CreateIndex
CREATE INDEX "nilai_tenantId_siswaId_tahunAjaran_semester_idx" ON "nilai"("tenantId", "siswaId", "tahunAjaran", "semester");

-- CreateIndex
CREATE UNIQUE INDEX "rapor_tenantId_siswaId_tahunAjaran_semester_key" ON "rapor"("tenantId", "siswaId", "tahunAjaran", "semester");

-- CreateIndex
CREATE UNIQUE INDEX "lms_progress_materiId_siswaId_key" ON "lms_progress"("materiId", "siswaId");

-- CreateIndex
CREATE UNIQUE INDEX "lms_tugas_submission_tugasId_siswaId_key" ON "lms_tugas_submission"("tugasId", "siswaId");

-- CreateIndex
CREATE INDEX "ujian_hasil_ujianId_siswaId_idx" ON "ujian_hasil"("ujianId", "siswaId");

-- CreateIndex
CREATE UNIQUE INDEX "ujian_hasil_ujianId_siswaId_key" ON "ujian_hasil"("ujianId", "siswaId");

-- CreateIndex
CREATE INDEX "absensi_harian_siswa_tenantId_tanggal_idx" ON "absensi_harian_siswa"("tenantId", "tanggal");

-- CreateIndex
CREATE INDEX "absensi_harian_siswa_tenantId_siswaId_tanggal_idx" ON "absensi_harian_siswa"("tenantId", "siswaId", "tanggal");

-- CreateIndex
CREATE UNIQUE INDEX "absensi_harian_siswa_tenantId_userId_tanggal_key" ON "absensi_harian_siswa"("tenantId", "userId", "tanggal");

-- CreateIndex
CREATE INDEX "absensi_harian_gtk_tenantId_tanggal_idx" ON "absensi_harian_gtk"("tenantId", "tanggal");

-- CreateIndex
CREATE UNIQUE INDEX "absensi_harian_gtk_tenantId_userId_tanggal_key" ON "absensi_harian_gtk"("tenantId", "userId", "tanggal");

-- CreateIndex
CREATE UNIQUE INDEX "absensi_per_mapel_detail_absensiMapelId_siswaId_key" ON "absensi_per_mapel_detail"("absensiMapelId", "siswaId");

-- CreateIndex
CREATE UNIQUE INDEX "rfid_cards_tenantId_uid_key" ON "rfid_cards"("tenantId", "uid");

-- CreateIndex
CREATE INDEX "transaksi_tenantId_tanggal_idx" ON "transaksi"("tenantId", "tanggal");

-- CreateIndex
CREATE INDEX "pembayaran_spp_tenantId_siswaId_tahun_idx" ON "pembayaran_spp"("tenantId", "siswaId", "tahun");

-- CreateIndex
CREATE UNIQUE INDEX "pembayaran_spp_tenantId_siswaId_bulan_tahun_key" ON "pembayaran_spp"("tenantId", "siswaId", "bulan", "tahun");

-- CreateIndex
CREATE UNIQUE INDEX "nomor_surat_config_tenantId_kategori_tahun_key" ON "nomor_surat_config"("tenantId", "kategori", "tahun");

-- CreateIndex
CREATE UNIQUE INDEX "ruangan_tenantId_kode_key" ON "ruangan"("tenantId", "kode");

-- CreateIndex
CREATE UNIQUE INDEX "marketplace_pembayaran_orderId_key" ON "marketplace_pembayaran"("orderId");

-- CreateIndex
CREATE UNIQUE INDEX "marketplace_saldo_tokoId_key" ON "marketplace_saldo"("tokoId");

-- CreateIndex
CREATE UNIQUE INDEX "ewallet_akun_userId_key" ON "ewallet_akun"("userId");

-- CreateIndex
CREATE INDEX "ewallet_transaksi_akunId_createdAt_idx" ON "ewallet_transaksi"("akunId", "createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "uks_data_kesehatan_siswaId_key" ON "uks_data_kesehatan"("siswaId");

-- CreateIndex
CREATE UNIQUE INDEX "alumni_userId_key" ON "alumni"("userId");

-- CreateIndex
CREATE UNIQUE INDEX "chat_members_roomId_userId_key" ON "chat_members"("roomId", "userId");

-- CreateIndex
CREATE INDEX "chat_messages_roomId_createdAt_idx" ON "chat_messages"("roomId", "createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "pengumuman_read_pengumumanId_userId_key" ON "pengumuman_read"("pengumumanId", "userId");

-- CreateIndex
CREATE UNIQUE INDEX "ppdb_seleksi_pendaftarId_key" ON "ppdb_seleksi"("pendaftarId");

-- CreateIndex
CREATE UNIQUE INDEX "dapodik_config_tenantId_key" ON "dapodik_config"("tenantId");

-- CreateIndex
CREATE INDEX "tugas_tambahan_tenantId_roleJabatan_urutan_idx" ON "tugas_tambahan"("tenantId", "roleJabatan", "urutan");

-- AddForeignKey
ALTER TABLE "tenant_configs" ADD CONSTRAINT "tenant_configs_tenantId_fkey" FOREIGN KEY ("tenantId") REFERENCES "tenants"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "users" ADD CONSTRAINT "users_tenantId_fkey" FOREIGN KEY ("tenantId") REFERENCES "tenants"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "log_activities" ADD CONSTRAINT "log_activities_userId_fkey" FOREIGN KEY ("userId") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "notifications" ADD CONSTRAINT "notifications_userId_fkey" FOREIGN KEY ("userId") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "gtk" ADD CONSTRAINT "gtk_userId_fkey" FOREIGN KEY ("userId") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "gtk_kinerja" ADD CONSTRAINT "gtk_kinerja_gtkId_fkey" FOREIGN KEY ("gtkId") REFERENCES "gtk"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "gtk_pelatihan" ADD CONSTRAINT "gtk_pelatihan_gtkId_fkey" FOREIGN KEY ("gtkId") REFERENCES "gtk"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "beban_mengajar" ADD CONSTRAINT "beban_mengajar_gtkId_fkey" FOREIGN KEY ("gtkId") REFERENCES "gtk"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "beban_mengajar" ADD CONSTRAINT "beban_mengajar_mapelId_fkey" FOREIGN KEY ("mapelId") REFERENCES "mata_pelajaran"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "beban_mengajar" ADD CONSTRAINT "beban_mengajar_rombelId_fkey" FOREIGN KEY ("rombelId") REFERENCES "rombel"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "supervisi" ADD CONSTRAINT "supervisi_guruId_fkey" FOREIGN KEY ("guruId") REFERENCES "gtk"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "supervisi" ADD CONSTRAINT "supervisi_supervisorId_fkey" FOREIGN KEY ("supervisorId") REFERENCES "gtk"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "siswa" ADD CONSTRAINT "siswa_userId_fkey" FOREIGN KEY ("userId") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "siswa" ADD CONSTRAINT "siswa_rombelId_fkey" FOREIGN KEY ("rombelId") REFERENCES "rombel"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "orang_tua" ADD CONSTRAINT "orang_tua_userId_fkey" FOREIGN KEY ("userId") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "orang_tua_siswa" ADD CONSTRAINT "orang_tua_siswa_orangTuaId_fkey" FOREIGN KEY ("orangTuaId") REFERENCES "orang_tua"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "orang_tua_siswa" ADD CONSTRAINT "orang_tua_siswa_siswaId_fkey" FOREIGN KEY ("siswaId") REFERENCES "siswa"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "rombel" ADD CONSTRAINT "rombel_programKeahlianId_fkey" FOREIGN KEY ("programKeahlianId") REFERENCES "program_keahlian"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "rombel" ADD CONSTRAINT "rombel_tahunAjaranId_fkey" FOREIGN KEY ("tahunAjaranId") REFERENCES "tahun_ajaran"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "rombel" ADD CONSTRAINT "rombel_waliKelasId_fkey" FOREIGN KEY ("waliKelasId") REFERENCES "gtk"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pelanggaran" ADD CONSTRAINT "pelanggaran_siswaId_fkey" FOREIGN KEY ("siswaId") REFERENCES "siswa"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "prestasi" ADD CONSTRAINT "prestasi_siswaId_fkey" FOREIGN KEY ("siswaId") REFERENCES "siswa"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ekskul_anggota" ADD CONSTRAINT "ekskul_anggota_ekskulId_fkey" FOREIGN KEY ("ekskulId") REFERENCES "ekstrakurikuler"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ekskul_anggota" ADD CONSTRAINT "ekskul_anggota_siswaId_fkey" FOREIGN KEY ("siswaId") REFERENCES "siswa"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "beasiswa" ADD CONSTRAINT "beasiswa_siswaId_fkey" FOREIGN KEY ("siswaId") REFERENCES "siswa"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "jadwal_pelajaran" ADD CONSTRAINT "jadwal_pelajaran_mapelId_fkey" FOREIGN KEY ("mapelId") REFERENCES "mata_pelajaran"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "jadwal_pelajaran" ADD CONSTRAINT "jadwal_pelajaran_guruId_fkey" FOREIGN KEY ("guruId") REFERENCES "gtk"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "jadwal_pelajaran" ADD CONSTRAINT "jadwal_pelajaran_rombelId_fkey" FOREIGN KEY ("rombelId") REFERENCES "rombel"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "nilai" ADD CONSTRAINT "nilai_siswaId_fkey" FOREIGN KEY ("siswaId") REFERENCES "siswa"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "nilai" ADD CONSTRAINT "nilai_mapelId_fkey" FOREIGN KEY ("mapelId") REFERENCES "mata_pelajaran"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "lms_materi" ADD CONSTRAINT "lms_materi_mapelId_fkey" FOREIGN KEY ("mapelId") REFERENCES "mata_pelajaran"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "lms_progress" ADD CONSTRAINT "lms_progress_materiId_fkey" FOREIGN KEY ("materiId") REFERENCES "lms_materi"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "lms_tugas" ADD CONSTRAINT "lms_tugas_mapelId_fkey" FOREIGN KEY ("mapelId") REFERENCES "mata_pelajaran"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "lms_tugas_submission" ADD CONSTRAINT "lms_tugas_submission_tugasId_fkey" FOREIGN KEY ("tugasId") REFERENCES "lms_tugas"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "lms_forum" ADD CONSTRAINT "lms_forum_mapelId_fkey" FOREIGN KEY ("mapelId") REFERENCES "mata_pelajaran"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "lms_forum_reply" ADD CONSTRAINT "lms_forum_reply_forumId_fkey" FOREIGN KEY ("forumId") REFERENCES "lms_forum"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "bank_soal" ADD CONSTRAINT "bank_soal_mapelId_fkey" FOREIGN KEY ("mapelId") REFERENCES "mata_pelajaran"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ujian_soal" ADD CONSTRAINT "ujian_soal_ujianId_fkey" FOREIGN KEY ("ujianId") REFERENCES "ujian"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ujian_soal" ADD CONSTRAINT "ujian_soal_bankSoalId_fkey" FOREIGN KEY ("bankSoalId") REFERENCES "bank_soal"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ujian_hasil" ADD CONSTRAINT "ujian_hasil_ujianId_fkey" FOREIGN KEY ("ujianId") REFERENCES "ujian"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "absensi_harian_siswa" ADD CONSTRAINT "absensi_harian_siswa_userId_fkey" FOREIGN KEY ("userId") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "absensi_harian_siswa" ADD CONSTRAINT "absensi_harian_siswa_siswaId_fkey" FOREIGN KEY ("siswaId") REFERENCES "siswa"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "absensi_harian_gtk" ADD CONSTRAINT "absensi_harian_gtk_userId_fkey" FOREIGN KEY ("userId") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "absensi_per_mapel" ADD CONSTRAINT "absensi_per_mapel_guruId_fkey" FOREIGN KEY ("guruId") REFERENCES "gtk"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "absensi_per_mapel" ADD CONSTRAINT "absensi_per_mapel_rombelId_fkey" FOREIGN KEY ("rombelId") REFERENCES "rombel"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "absensi_per_mapel_detail" ADD CONSTRAINT "absensi_per_mapel_detail_absensiMapelId_fkey" FOREIGN KEY ("absensiMapelId") REFERENCES "absensi_per_mapel"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "absensi_per_mapel_detail" ADD CONSTRAINT "absensi_per_mapel_detail_siswaId_fkey" FOREIGN KEY ("siswaId") REFERENCES "siswa"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "rfid_cards" ADD CONSTRAINT "rfid_cards_userId_fkey" FOREIGN KEY ("userId") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "rfid_events" ADD CONSTRAINT "rfid_events_cardId_fkey" FOREIGN KEY ("cardId") REFERENCES "rfid_cards"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "rfid_events" ADD CONSTRAINT "rfid_events_readerId_fkey" FOREIGN KEY ("readerId") REFERENCES "rfid_readers"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "bk_konseling" ADD CONSTRAINT "bk_konseling_siswaId_fkey" FOREIGN KEY ("siswaId") REFERENCES "siswa"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "bk_kasus" ADD CONSTRAINT "bk_kasus_siswaId_fkey" FOREIGN KEY ("siswaId") REFERENCES "siswa"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "anggaran_item" ADD CONSTRAINT "anggaran_item_anggaranId_fkey" FOREIGN KEY ("anggaranId") REFERENCES "anggaran"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "kas_bank_mutasi" ADD CONSTRAINT "kas_bank_mutasi_kasBankId_fkey" FOREIGN KEY ("kasBankId") REFERENCES "kas_bank"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "surat" ADD CONSTRAINT "surat_dibuatOleh_fkey" FOREIGN KEY ("dibuatOleh") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "disposisi" ADD CONSTRAINT "disposisi_suratId_fkey" FOREIGN KEY ("suratId") REFERENCES "surat"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "inventaris" ADD CONSTRAINT "inventaris_ruanganId_fkey" FOREIGN KEY ("ruanganId") REFERENCES "ruangan"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pemeliharaan" ADD CONSTRAINT "pemeliharaan_inventarisId_fkey" FOREIGN KEY ("inventarisId") REFERENCES "inventaris"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pengadaan_item" ADD CONSTRAINT "pengadaan_item_pengadaanId_fkey" FOREIGN KEY ("pengadaanId") REFERENCES "pengadaan"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pengadaan_item" ADD CONSTRAINT "pengadaan_item_inventarisId_fkey" FOREIGN KEY ("inventarisId") REFERENCES "inventaris"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "bengkel_servis" ADD CONSTRAINT "bengkel_servis_motorId_fkey" FOREIGN KEY ("motorId") REFERENCES "bengkel_motor"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "perpus_peminjaman" ADD CONSTRAINT "perpus_peminjaman_bukuId_fkey" FOREIGN KEY ("bukuId") REFERENCES "perpus_buku"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "perpus_peminjaman" ADD CONSTRAINT "perpus_peminjaman_siswaId_fkey" FOREIGN KEY ("siswaId") REFERENCES "siswa"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "marketplace_toko" ADD CONSTRAINT "marketplace_toko_pemilikId_fkey" FOREIGN KEY ("pemilikId") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "marketplace_toko" ADD CONSTRAINT "marketplace_toko_siswaId_fkey" FOREIGN KEY ("siswaId") REFERENCES "siswa"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "marketplace_produk" ADD CONSTRAINT "marketplace_produk_tokoId_fkey" FOREIGN KEY ("tokoId") REFERENCES "marketplace_toko"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "marketplace_produk" ADD CONSTRAINT "marketplace_produk_kategoriId_fkey" FOREIGN KEY ("kategoriId") REFERENCES "marketplace_kategori"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "marketplace_produk_foto" ADD CONSTRAINT "marketplace_produk_foto_produkId_fkey" FOREIGN KEY ("produkId") REFERENCES "marketplace_produk"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "marketplace_order" ADD CONSTRAINT "marketplace_order_pembeliId_fkey" FOREIGN KEY ("pembeliId") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "marketplace_order_item" ADD CONSTRAINT "marketplace_order_item_orderId_fkey" FOREIGN KEY ("orderId") REFERENCES "marketplace_order"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "marketplace_order_item" ADD CONSTRAINT "marketplace_order_item_produkId_fkey" FOREIGN KEY ("produkId") REFERENCES "marketplace_produk"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "marketplace_pembayaran" ADD CONSTRAINT "marketplace_pembayaran_orderId_fkey" FOREIGN KEY ("orderId") REFERENCES "marketplace_order"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "marketplace_review" ADD CONSTRAINT "marketplace_review_produkId_fkey" FOREIGN KEY ("produkId") REFERENCES "marketplace_produk"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "marketplace_penarikan" ADD CONSTRAINT "marketplace_penarikan_saldoId_fkey" FOREIGN KEY ("saldoId") REFERENCES "marketplace_saldo"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ewallet_akun" ADD CONSTRAINT "ewallet_akun_userId_fkey" FOREIGN KEY ("userId") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ewallet_topup" ADD CONSTRAINT "ewallet_topup_akunId_fkey" FOREIGN KEY ("akunId") REFERENCES "ewallet_akun"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ewallet_transaksi" ADD CONSTRAINT "ewallet_transaksi_akunId_fkey" FOREIGN KEY ("akunId") REFERENCES "ewallet_akun"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "kantin_menu" ADD CONSTRAINT "kantin_menu_kantinId_fkey" FOREIGN KEY ("kantinId") REFERENCES "kantin"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "kantin_order" ADD CONSTRAINT "kantin_order_kantinId_fkey" FOREIGN KEY ("kantinId") REFERENCES "kantin"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "kantin_order_item" ADD CONSTRAINT "kantin_order_item_orderId_fkey" FOREIGN KEY ("orderId") REFERENCES "kantin_order"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "kantin_order_item" ADD CONSTRAINT "kantin_order_item_menuId_fkey" FOREIGN KEY ("menuId") REFERENCES "kantin_menu"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "uks_kunjungan" ADD CONSTRAINT "uks_kunjungan_siswaId_fkey" FOREIGN KEY ("siswaId") REFERENCES "siswa"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "transportasi_rute" ADD CONSTRAINT "transportasi_rute_kendaraanId_fkey" FOREIGN KEY ("kendaraanId") REFERENCES "transportasi_kendaraan"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "transportasi_siswa" ADD CONSTRAINT "transportasi_siswa_ruteId_fkey" FOREIGN KEY ("ruteId") REFERENCES "transportasi_rute"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "transportasi_trip" ADD CONSTRAINT "transportasi_trip_kendaraanId_fkey" FOREIGN KEY ("kendaraanId") REFERENCES "transportasi_kendaraan"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "alumni" ADD CONSTRAINT "alumni_userId_fkey" FOREIGN KEY ("userId") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "alumni_tracer_study" ADD CONSTRAINT "alumni_tracer_study_alumniId_fkey" FOREIGN KEY ("alumniId") REFERENCES "alumni"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "prakerin_siswa" ADD CONSTRAINT "prakerin_siswa_siswaId_fkey" FOREIGN KEY ("siswaId") REFERENCES "siswa"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "prakerin_siswa" ADD CONSTRAINT "prakerin_siswa_perusahaanId_fkey" FOREIGN KEY ("perusahaanId") REFERENCES "prakerin_perusahaan"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "prakerin_siswa" ADD CONSTRAINT "prakerin_siswa_pembimbingSekolahId_fkey" FOREIGN KEY ("pembimbingSekolahId") REFERENCES "gtk"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "prakerin_jurnal" ADD CONSTRAINT "prakerin_jurnal_prakerinId_fkey" FOREIGN KEY ("prakerinId") REFERENCES "prakerin_siswa"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "chat_members" ADD CONSTRAINT "chat_members_roomId_fkey" FOREIGN KEY ("roomId") REFERENCES "chat_rooms"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "chat_members" ADD CONSTRAINT "chat_members_userId_fkey" FOREIGN KEY ("userId") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "chat_messages" ADD CONSTRAINT "chat_messages_roomId_fkey" FOREIGN KEY ("roomId") REFERENCES "chat_rooms"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "chat_messages" ADD CONSTRAINT "chat_messages_senderId_fkey" FOREIGN KEY ("senderId") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pengumuman" ADD CONSTRAINT "pengumuman_dibuatOleh_fkey" FOREIGN KEY ("dibuatOleh") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pengumuman_read" ADD CONSTRAINT "pengumuman_read_pengumumanId_fkey" FOREIGN KEY ("pengumumanId") REFERENCES "pengumuman"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "survey_pertanyaan" ADD CONSTRAINT "survey_pertanyaan_surveyId_fkey" FOREIGN KEY ("surveyId") REFERENCES "survey"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "survey_response" ADD CONSTRAINT "survey_response_surveyId_fkey" FOREIGN KEY ("surveyId") REFERENCES "survey"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "survey_response" ADD CONSTRAINT "survey_response_responderId_fkey" FOREIGN KEY ("responderId") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "galeri_item" ADD CONSTRAINT "galeri_item_albumId_fkey" FOREIGN KEY ("albumId") REFERENCES "galeri_album"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "galeri_item" ADD CONSTRAINT "galeri_item_uploadOleh_fkey" FOREIGN KEY ("uploadOleh") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "help_tickets" ADD CONSTRAINT "help_tickets_creatorId_fkey" FOREIGN KEY ("creatorId") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "help_tickets" ADD CONSTRAINT "help_tickets_assigneeId_fkey" FOREIGN KEY ("assigneeId") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "help_ticket_comments" ADD CONSTRAINT "help_ticket_comments_ticketId_fkey" FOREIGN KEY ("ticketId") REFERENCES "help_tickets"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ppdb_pendaftar" ADD CONSTRAINT "ppdb_pendaftar_periodeId_fkey" FOREIGN KEY ("periodeId") REFERENCES "ppdb_periode"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ppdb_dokumen" ADD CONSTRAINT "ppdb_dokumen_pendaftarId_fkey" FOREIGN KEY ("pendaftarId") REFERENCES "ppdb_pendaftar"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ppdb_seleksi" ADD CONSTRAINT "ppdb_seleksi_pendaftarId_fkey" FOREIGN KEY ("pendaftarId") REFERENCES "ppdb_pendaftar"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "mutu_evaluasi" ADD CONSTRAINT "mutu_evaluasi_standarId_fkey" FOREIGN KEY ("standarId") REFERENCES "mutu_standar"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "tefa_produk_jasa" ADD CONSTRAINT "tefa_produk_jasa_unitId_fkey" FOREIGN KEY ("unitId") REFERENCES "tefa_unit"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "tefa_pesanan" ADD CONSTRAINT "tefa_pesanan_unitId_fkey" FOREIGN KEY ("unitId") REFERENCES "tefa_unit"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "tugas_tambahan" ADD CONSTRAINT "tugas_tambahan_gtkId_fkey" FOREIGN KEY ("gtkId") REFERENCES "gtk"("id") ON DELETE SET NULL ON UPDATE CASCADE;

