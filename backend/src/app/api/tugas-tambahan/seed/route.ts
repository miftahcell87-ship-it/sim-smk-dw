import { NextRequest, NextResponse } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { Role } from '@prisma/client';

export const DEFAULT_JOBDESK_TEMPLATES = [
  // 1. WAKA KURIKULUM
  {
    roleJabatan: 'WAKA_KURIKULUM',
    urutan: 1,
    judulTugas: 'Supervisi Perangkat Ajar & Modul Ajar Kurikulum Merdeka (Bulan 1-2)',
    kategori: 'SUPERVISI',
    deskripsi: 'Memeriksa kelengkapan Alur Tujuan Pembelajaran (ATP), Modul Ajar, Asesmen Diagnostik, dan Kriteria Ketercapaian Tujuan Pembelajaran (KKTP) seluruh guru mata pelajaran umum dan kejuruan.',
    targetOutput: '36 Berkas Perangkat Ajar Tervalidasi & Rekapitulasi Supervisi Administrasi Guru',
    bobotKpi: 15.0,
    status: 'TERBUKA',
  },
  {
    roleJabatan: 'WAKA_KURIKULUM',
    urutan: 2,
    judulTugas: 'Validasi Bank Soal Asesmen Sumatif Tengah Semester (ASTS)',
    kategori: 'VALIDASI',
    deskripsi: 'Melakukan telaah kisi-kisi dan butir soal standar HOTS (Higher Order Thinking Skills), kunci jawaban, serta rubrik penilaian sebelum diunggah ke server Lab CBT.',
    targetOutput: 'Bank Soal 24 Mata Pelajaran Terverifikasi Bebas Plagiasi & Siap CBT',
    bobotKpi: 15.0,
    status: 'TERKUNCI',
  },
  {
    roleJabatan: 'WAKA_KURIKULUM',
    urutan: 3,
    judulTugas: 'Observasi Klinis KBM Guru di Ruang Kelas & Bengkel TEFA',
    kategori: 'SUPERVISI',
    deskripsi: 'Melakukan kunjungan supervisi proses pembelajaran langsung di kelas teori dan bengkel praktik untuk menilai pedagogik serta diferensiasi pembelajaran.',
    targetOutput: 'Lembar Skor Observasi Kelas, Dokumentasi Foto KBM, & RTL Pembinaan Guru',
    bobotKpi: 20.0,
    status: 'TERKUNCI',
  },
  {
    roleJabatan: 'WAKA_KURIKULUM',
    urutan: 4,
    judulTugas: 'Sinkronisasi Kurikulum Berbasis Industri Mitra (PT Astra Honda Motor)',
    kategori: 'SINKRONISASI_INDUSTRI',
    deskripsi: 'Penyelarasan kompetensi keahlian Teknik Sepeda Motor dengan kurikulum standar bengkel resmi AHASS agar lulusan siap kerja bersertifikasi.',
    targetOutput: 'Dokumen Kurikulum Industri Bersama & Berita Acara Sinkronisasi',
    bobotKpi: 20.0,
    status: 'TERKUNCI',
  },
  {
    roleJabatan: 'WAKA_KURIKULUM',
    urutan: 5,
    judulTugas: 'Penyusunan Jadwal & Prosedur Operasional Asesmen Sumatif Akhir Semester (ASAS)',
    kategori: 'EVALUASI',
    deskripsi: 'Membuat jadwal pengawasan ruang ujian, pakta integritas pengawas, dan memastikan kelancaran koneksi aplikasi CBT di smartphone dan komputer.',
    targetOutput: 'POS Pelaksanaan ASAS, Jadwal Bebas Bentrok, & SK Panitia Ujian',
    bobotKpi: 15.0,
    status: 'TERKUNCI',
  },
  {
    roleJabatan: 'WAKA_KURIKULUM',
    urutan: 6,
    judulTugas: 'Verifikasi Nilai Rapor & Rapat Pleno Kenaikan / Kelulusan Siswa',
    kategori: 'PELAPORAN',
    deskripsi: 'Merekapitulasi seluruh nilai capaian pembelajaran, kehadiran, dan ekstrakurikuler serta memimpin rapat pleno penetapan kelulusan bersama Kepala Sekolah.',
    targetOutput: 'Buku Leger Nilai Terpadu, Rapor Digital SAS 100% Sah, & Berita Acara Pleno',
    bobotKpi: 15.0,
    status: 'TERKUNCI',
  },

  // 2. WAKA KESISWAAN
  {
    roleJabatan: 'WAKA_KESISWAAN',
    urutan: 1,
    judulTugas: 'Operasi Penertiban Disiplin, Atribut Seragam, & Kehadiran Gerbang RFID',
    kategori: 'KEDISIPLINAN',
    deskripsi: 'Memantau kedisiplinan pagi di gerbang sekolah, ketepatan waktu presensi tap kartu RFID, kerapian rambut dan seragam kejuruan.',
    targetOutput: 'Rekap Presensi Harian Siswa & Berita Acara Tindak Lanjut Siswa Terlambat',
    bobotKpi: 20.0,
    status: 'TERBUKA',
  },
  {
    roleJabatan: 'WAKA_KESISWAAN',
    urutan: 2,
    judulTugas: 'Latihan Dasar Kepemimpinan Siswa (LDKS) Pengurus OSIS & MPK',
    kategori: 'PEMBINAAN_OSIS',
    deskripsi: 'Menyelenggarakan pembekalan manajemen organisasi, kepemimpinan karakter, dan penyusunan program kerja tahunan OSIS SMK SAS.',
    targetOutput: '45 Pengurus OSIS Terlantik, AD/ART OSIS, & Dokumentasi Foto/Video LDKS',
    bobotKpi: 20.0,
    status: 'TERKUNCI',
  },
  {
    roleJabatan: 'WAKA_KESISWAAN',
    urutan: 3,
    judulTugas: 'Program Pembinaan Karakter & Penanganan Khusus Kolaboratif BK',
    kategori: 'PEMBINAAN_KARAKTER',
    deskripsi: 'Mengoordinasikan guru BK dan wali kelas dalam menangani kasus pelanggaran kedisiplinan, absensi kronis, serta pencegahan bullying.',
    targetOutput: 'Buku Rekap Poin Pelanggaran, Surat Kesepakatan Orang Tua, & Laporan Kasus Selesai',
    bobotKpi: 20.0,
    status: 'TERKUNCI',
  },
  {
    roleJabatan: 'WAKA_KESISWAAN',
    urutan: 4,
    judulTugas: 'Pekan Olahraga & Seni Antar Kelas (Classmeeting Semester)',
    kategori: 'EKSTRAKURIKULER',
    deskripsi: 'Mengorganisasi turnamen futsal, bola voli, e-sport, dan kreasi seni antar rombel pasca ujian semester untuk meningkatkan solidaritas kesiswaan.',
    targetOutput: 'Laporan Pertanggungjawaban (LPJ) Classmeeting & Piagam Penghargaan Juara',
    bobotKpi: 20.0,
    status: 'TERKUNCI',
  },
  {
    roleJabatan: 'WAKA_KESISWAAN',
    urutan: 5,
    judulTugas: 'Penerimaan Peserta Didik Baru (PPDB) Jalur Prestasi & Reguler',
    kategori: 'PPDB',
    deskripsi: 'Mengkoordinir tim sosialisasi ke SMP/MTs mitra, verifikasi berkas pendaftar, tes seleksi minat bakat, dan daftar ulang.',
    targetOutput: 'Rekapitulasi 100% Kuota Rombel Terpenuhi & Sinkronisasi Calon Siswa Dapodik',
    bobotKpi: 20.0,
    status: 'TERKUNCI',
  },

  // 3. WAKA SARPRAS
  {
    roleJabatan: 'WAKA_SARPRAS',
    urutan: 1,
    judulTugas: 'Pengecekan & Inventarisasi Sarana Gedung Lantai 1 (Ruang Kelas & Lab)',
    kategori: 'INVENTARISASI',
    deskripsi: 'Melakukan inspeksi menyeluruh ke setiap ruang kelas di Gedung Lantai 1, memeriksa kondisi kursi, meja, papan tulis, lampu, stop kontak, dan kipas/AC.',
    targetOutput: 'Kartu Inventaris Ruangan (KIR) Terbaru Terpasang di Dinding Ruang & Foto Cek Fisik',
    bobotKpi: 20.0,
    status: 'TERBUKA',
  },
  {
    roleJabatan: 'WAKA_SARPRAS',
    urutan: 2,
    judulTugas: 'Audit & Kalibrasi Alat Praktik Bengkel Motor TEFA TBSM',
    kategori: 'AUDIT_BENGKEL',
    deskripsi: 'Pemeriksaan kelayakan kompresor, bike lift, toolkit mekanik, tire changer, dan gas analyzer sesuai standar bengkel resmi Astra Honda Motor.',
    targetOutput: 'Checklist Standar K3 Bengkel, Berita Acara Kalibrasi Alat, & Bukti Foto',
    bobotKpi: 20.0,
    status: 'TERKUNCI',
  },
  {
    roleJabatan: 'WAKA_SARPRAS',
    urutan: 3,
    judulTugas: 'Pemeliharaan Berkala Kelistrikan, AC, dan Jaringan Internet Sekolah',
    kategori: 'MAINTENANCE',
    deskripsi: 'Mengoordinasikan teknisi untuk pembersihan filter AC seluruh ruangan, penataan kabel LAN server, dan peremajaan panel daya listrik sekolah.',
    targetOutput: 'Laporan Servis AC Bulanan & Dokumentasi Hasil Perbaikan Fasilitas',
    bobotKpi: 20.0,
    status: 'TERKUNCI',
  },
  {
    roleJabatan: 'WAKA_SARPRAS',
    urutan: 4,
    judulTugas: 'Pengadaan Bahan Praktik Kejuruan TSM & TKJ Semester Berjalan',
    kategori: 'PENGADAAN',
    deskripsi: 'Memproses pengajuan belanja bahan habis pakai bengkel (oli mesin, kampas rem, kabel UTP, konektor RJ45) sesuai anggaran RAPBS.',
    targetOutput: 'Surat Pesanan, Faktur Pembelian, & Berita Acara Serah Terima Barang',
    bobotKpi: 20.0,
    status: 'TERKUNCI',
  },
  {
    roleJabatan: 'WAKA_SARPRAS',
    urutan: 5,
    judulTugas: 'Audit Akhir Tahun Sarana Prasarana & Pelaporan SIM-Aset',
    kategori: 'PELAPORAN_ASET',
    deskripsi: 'Rekonsiliasi fisik barang inventaris milik yayasan dan sekolah dengan data di aplikasi, pencatatan penyusutan aset serta usulan lelang barang rusak berat.',
    targetOutput: 'Buku Induk Barang Inventaris 100% Selaras & Laporan Tahunan Sarpras',
    bobotKpi: 20.0,
    status: 'TERKUNCI',
  },

  // 4. WAKA HUMAS
  {
    roleJabatan: 'WAKA_HUMAS',
    urutan: 1,
    judulTugas: 'Pemetaan & Penjajakan MoU Kemitraan Dunia Usaha / Dunia Industri (DU/DI)',
    kategori: 'MOU_INDUSTRI',
    deskripsi: 'Kunjungan kerja ke bengkel resmi AHASS, PT industri otomotif, ISP jaringan komputer untuk penandatanganan nota kesepahaman (MoU) kerjasama sekolah.',
    targetOutput: 'Minimal 5 Naskah MoU Kemitraan Baru Bertandatangan Direksi Industri',
    bobotKpi: 20.0,
    status: 'TERBUKA',
  },
  {
    roleJabatan: 'WAKA_HUMAS',
    urutan: 2,
    judulTugas: 'Sosialisasi & Penempatan Siswa Praktik Kerja Lapangan (PKL) Periode I',
    kategori: 'PENEMPATAN_PKL',
    deskripsi: 'Pembekalan budaya kerja industri kepada siswa kelas XI, pembuatan surat jalan pengantar, dan serah terima siswa ke pimpinan bengkel mitra.',
    targetOutput: '100% Siswa Kelas XI Terdistribusi di Industri Mitra & Berita Acara Penyerahan',
    bobotKpi: 20.0,
    status: 'TERKUNCI',
  },
  {
    roleJabatan: 'WAKA_HUMAS',
    urutan: 3,
    judulTugas: 'Monitoring & Evaluasi Lapangan Siswa PKL Bersama Pembimbing Sekolah',
    kategori: 'MONITORING_PKL',
    deskripsi: 'Kunjungan berkala ke tempat magang siswa untuk memeriksa jurnal harian, kedisiplinan kerja, serta masukan dari pembimbing industri.',
    targetOutput: 'Lembar Nilai Pembimbing Industri, Form Evaluasi Lapangan, & Foto Kunjungan',
    bobotKpi: 20.0,
    status: 'TERKUNCI',
  },
  {
    roleJabatan: 'WAKA_HUMAS',
    urutan: 4,
    judulTugas: 'Program Magang Guru Produktif di Bengkel Training Center Industri',
    kategori: 'UPGRADE_GURU',
    deskripsi: 'Mengirimkan 2 guru kejuruan TSM dan TKJ untuk mengikuti magang industri 1 bulan guna menyerap teknologi injeksi terbaru.',
    targetOutput: 'Sertifikat Kompetensi Industri Guru & Laporan Diseminasi ke Rekan Sejawat',
    bobotKpi: 20.0,
    status: 'TERKUNCI',
  },
  {
    roleJabatan: 'WAKA_HUMAS',
    urutan: 5,
    judulTugas: 'Job Fair Vokasi & Pelaksanaan Tracer Study Keterserapan Alumni (BKK)',
    kategori: 'BURSA_KERJA',
    deskripsi: 'Menyelenggarakan rekrutmen kerja langsung di sekolah oleh mitra industri serta melacak status bekerja, wirausaha, atau kuliah alumni.',
    targetOutput: 'Rekapitulasi 85% Keterserapan Kerja Lulusan & Laporan BKK Kemendikbud',
    bobotKpi: 20.0,
    status: 'TERKUNCI',
  },

  // 5. KAPRODI (KEPALA PROGRAM KEAHLIAN)
  {
    roleJabatan: 'KAPRODI',
    urutan: 1,
    judulTugas: 'Sinkronisasi Modul Praktikum Kejuruan Berbasis Standar Kualifikasi Kerja (SKKNI)',
    kategori: 'KURIKULUM_KEJURUAN',
    deskripsi: 'Menyusun job sheet lembar kerja praktik bengkel dan lab yang terintegrasi dengan kebutuhan industri modern.',
    targetOutput: 'Buku Pedoman Praktik Siswa Lengkap Berstandar Industri',
    bobotKpi: 25.0,
    status: 'TERBUKA',
  },
  {
    roleJabatan: 'KAPRODI',
    urutan: 2,
    judulTugas: 'Uji Kesiapan Alat, K3, dan Tata Kelola SOP Bengkel Praktik',
    kategori: 'SOP_BENGKEL',
    deskripsi: 'Pemasangan jalur evakuasi, penyediaan APD (helm, kacamata, wearpack), dan pengujian fungsi instrumen diagnosis kelistrikan.',
    targetOutput: 'Surat Kelayakan Bengkel Siap Praktik & Foto Papan SOP/K3',
    bobotKpi: 25.0,
    status: 'TERKUNCI',
  },
  {
    roleJabatan: 'KAPRODI',
    urutan: 3,
    judulTugas: 'Pelaksanaan Uji Kompetensi Keahlian (UKK) Bersama Asesor Eksternal',
    kategori: 'UKK_ASOSIASI',
    deskripsi: 'Mengorganisasikan ujian praktik kompetensi akhir bagi siswa tingkat XII yang dinilai langsung oleh asesor bengkel resmi.',
    targetOutput: 'Sertifikat Kompetensi Keahlian Siswa & Daftar Nilai Uji Praktik',
    bobotKpi: 25.0,
    status: 'TERKUNCI',
  },
  {
    roleJabatan: 'KAPRODI',
    urutan: 4,
    judulTugas: 'Pengembangan Layanan Unit Produksi / Teaching Factory (TEFA)',
    kategori: 'TEFA',
    deskripsi: 'Membuka layanan servis motor berkala untuk masyarakat umum yang dikerjakan oleh siswa di bawah bimbingan teknisi ahli.',
    targetOutput: 'Buku Catatan Servis Konsumen, Omset TEFA, & Bukti Foto Layanan Konsumen',
    bobotKpi: 25.0,
    status: 'TERKUNCI',
  },

  // 6. WALI KELAS
  {
    roleJabatan: 'WALI_KELAS',
    urutan: 1,
    judulTugas: 'Pembentukan Pengurus Kelas & Penyusunan Tata Tertib Kelas',
    kategori: 'MANAJEMEN_KELAS',
    deskripsi: 'Memfasilitasi musyawarah kelas untuk memilih ketua kelas, sekretaris, bendahara, serta menetapkan jadwal piket dan aturan kebersihan ruang.',
    targetOutput: 'Bagan Struktur Kelas, Jadwal Piket, & Pakta Integritas Kelas',
    bobotKpi: 25.0,
    status: 'TERBUKA',
  },
  {
    roleJabatan: 'WALI_KELAS',
    urutan: 2,
    judulTugas: 'Kunjungan Rumah (Home Visit) ke Siswa yang Membutuhkan Pendampingan Khusus',
    kategori: 'HOME_VISIT',
    deskripsi: 'Melakukan kunjungan silaturahmi ke rumah siswa (contoh: Siswa Abid / siswa yang sering alfa) untuk berdiskusi dengan orang tua dan mencari solusi bersama.',
    targetOutput: 'Surat Tugas Home Visit, Notulen Diskusi Orang Tua, & Foto Kunjungan di Rumah Siswa',
    bobotKpi: 25.0,
    status: 'TERKUNCI',
  },
  {
    roleJabatan: 'WALI_KELAS',
    urutan: 3,
    judulTugas: 'Rekapitulasi Kehadiran Bulanan & Koordinasi WhatsApp ke Seluruh Orang Tua Murid',
    kategori: 'KOMUNIKASI_ORTU',
    deskripsi: 'Mengirimkan rekap absensi dan catatan kedisiplinan bulanan melalui broadcast WhatsApp gateway resmi sekolah ke kontak wali murid.',
    targetOutput: 'Laporan Rekap Presensi Rombel & Log Bukti Broadcast WhatsApp Terkirim',
    bobotKpi: 25.0,
    status: 'TERKUNCI',
  },
  {
    roleJabatan: 'WALI_KELAS',
    urutan: 4,
    judulTugas: 'Penerbitan & Penyerahan Buku Rapor Hasil Belajar ke Wali Murid',
    kategori: 'PENYERAHAN_RAPOR',
    deskripsi: 'Mencetak dan menandatangani rapor semester, memberikan bimbingan evaluasi belajar kepada orang tua secara tatap muka saat pembagian rapor.',
    targetOutput: 'Daftar Hadir Pengambilan Rapor & Buku Rapor Digital SAS 100% Terdistribusi',
    bobotKpi: 25.0,
    status: 'TERKUNCI',
  },

  // 7. GURU MATA PELAJARAN (SEMUA GURU)
  {
    roleJabatan: 'GURU',
    urutan: 1,
    judulTugas: 'Penyusunan Perangkat Ajar & Modul Ajar Kurikulum Merdeka (ATP & KKTP)',
    kategori: 'PERANGKAT_AJAR',
    deskripsi: 'Menyusun Alur Tujuan Pembelajaran (ATP), Modul Ajar berbasis Pembelajaran Berdiferensiasi, serta rubrik Kriteria Ketercapaian Tujuan Pembelajaran.',
    targetOutput: 'Dokumen Modul Ajar Lengkap 1 Semester & Instrumen Asesmen Awal',
    bobotKpi: 20.0,
    status: 'TERBUKA',
  },
  {
    roleJabatan: 'GURU',
    urutan: 2,
    judulTugas: 'Penyusunan Kisi-Kisi & Bank Soal Asesmen Sumatif (CBT SAS)',
    kategori: 'EVALUASI_BELAJAR',
    deskripsi: 'Menulis naskah soal asesmen pilihan ganda dan studi kasus berbasis HOTS lengkap dengan kunci jawaban untuk diimpor ke sistem CBT sekolah.',
    targetOutput: 'Naskah Bank Soal Minimal 40 Butir Terverifikasi Waka Kurikulum',
    bobotKpi: 20.0,
    status: 'TERKUNCI',
  },
  {
    roleJabatan: 'GURU',
    urutan: 3,
    judulTugas: 'Pelaksanaan KBM Terjadwal & Pengisian Jurnal Mengajar Harian',
    kategori: 'PELAKSANAAN_KBM',
    deskripsi: 'Melaksanakan tatap muka kelas/bengkel sesuai jadwal resmi, mempresensi siswa per mapel, dan mengisi jurnal refleksi mengajar harian.',
    targetOutput: 'Jurnal Mengajar Digital 100% Terisi & Rekap Presensi Mapel Siswa',
    bobotKpi: 20.0,
    status: 'TERKUNCI',
  },
  {
    roleJabatan: 'GURU',
    urutan: 4,
    judulTugas: 'Analisis Hasil Evaluasi Belajar & Pelaksanaan Program Remedial / Pengayaan',
    kategori: 'REMEDIAL_PENGAYAAN',
    deskripsi: 'Menganalisis daya serap materi siswa, menyelenggarakan bimbingan remedial bagi siswa di bawah KKTP, dan materi pengayaan bagi siswa berprestasi.',
    targetOutput: 'Daftar Nilai Remedial/Pengayaan & Berita Acara Pelaksanaan',
    bobotKpi: 20.0,
    status: 'TERKUNCI',
  },
  {
    roleJabatan: 'GURU',
    urutan: 5,
    judulTugas: 'Finalisasi Leger Nilai Mata Pelajaran & Input e-Rapor SAS',
    kategori: 'INPUT_RAPOR',
    deskripsi: 'Mengolah seluruh nilai formatif, sumatif tengah semester, dan sumatif akhir menjadi nilai akhir rapor beserta deskripsi capaian kompetensi.',
    targetOutput: 'Leger Nilai Lengkap Ditandatangani & Nilai Rapor Terkunci di Sistem',
    bobotKpi: 20.0,
    status: 'TERKUNCI',
  },

  // 8. BIMBINGAN KONSELING (GURU BK)
  {
    roleJabatan: 'GURU_BK',
    urutan: 1,
    judulTugas: 'Asesmen Diagnostik Non-Kognitif & Pemetaan Karakter Siswa Baru',
    kategori: 'PEMETAAN_SISWA',
    deskripsi: 'Melakukan pemetaan profil gaya belajar, kondisi psikososial, latar belakang keluarga, dan minat bakat seluruh siswa baru.',
    targetOutput: 'Buku Peta Karakter Siswa & Database Profil Minat Bakat Siswa',
    bobotKpi: 30.0,
    status: 'TERBUKA',
  },
  {
    roleJabatan: 'GURU_BK',
    urutan: 2,
    judulTugas: 'Layanan Konseling Individual, Bimbingan Kelompok & Mediasi Kasus Siswa',
    kategori: 'LAYANAN_KONSELING',
    deskripsi: 'Memberikan sesi konseling terstruktur bagi siswa yang mengalami hambatan belajar, masalah kedisiplinan, atau konflik sosial.',
    targetOutput: 'Buku Catatan Kasus / Notulen Konseling Rahasia & Berita Acara Penanganan',
    bobotKpi: 35.0,
    status: 'TERKUNCI',
  },
  {
    roleJabatan: 'GURU_BK',
    urutan: 3,
    judulTugas: 'Bimbingan Karir, Kesiapan Kerja DUDI & Studi Lanjut Perguruan Tinggi',
    kategori: 'BIMBINGAN_KARIR',
    deskripsi: 'Menyelenggarakan workshop penulisan CV, simulasi wawancara kerja, dan sosialisasi beasiswa kuliah bagi siswa tingkat akhir.',
    targetOutput: 'Data Pilihan Karir Siswa Tingkat XII & Portofolio Kesiapan Kerja Siswa',
    bobotKpi: 35.0,
    status: 'TERKUNCI',
  },

  // 9. TATA USAHA & ADMINISTRASI (KTU)
  {
    roleJabatan: 'KTU',
    urutan: 1,
    judulTugas: 'Sinkronisasi Data Pokok Pendidikan (Dapodik) & Validasi Master GTK/Siswa',
    kategori: 'DAPODIK_DATA',
    deskripsi: 'Melakukan sinkronisasi berkala data siswa, guru, sarpras, dan rombel ke server pusat Kemendikbudristek tanpa status invalid.',
    targetOutput: 'Berita Acara Sinkronisasi Dapodik Sukses & Bebas Data Residu',
    bobotKpi: 35.0,
    status: 'TERBUKA',
  },
  {
    roleJabatan: 'KTU',
    urutan: 2,
    judulTugas: 'Rekonsiliasi Pembukuan Kas Sekolah & Penyusunan Dokumen SPJ Bulanan',
    kategori: 'ADMIN_KEUANGAN',
    deskripsi: 'Memverifikasi bukti kuitansi belanja operasional sekolah, menyusun SPJ dana BOS/komite, dan merekonsiliasi saldo rekening bank sekolah.',
    targetOutput: 'Buku Kas Umum (BKU) Tervalidasi & Berkas SPJ Lengkap',
    bobotKpi: 35.0,
    status: 'TERKUNCI',
  },
  {
    roleJabatan: 'KTU',
    urutan: 3,
    judulTugas: 'Pengelolaan Kearsipan Persuratan Dinas & Agenda Disposisi Kepala Sekolah',
    kategori: 'PERSURATAN_ARSIP',
    deskripsi: 'Mencatat seluruh surat masuk, menerbitkan nomor agenda verbal surat keluar dinas, serta mengarsipkan berkas kepegawaian GTK.',
    targetOutput: 'Buku Agenda Surat Masuk/Keluar Digital & Arsip Dokumen Tertata',
    bobotKpi: 30.0,
    status: 'TERKUNCI',
  },

  // 10. LABORATORIUM & BENGKEL
  {
    roleJabatan: 'KEPALA_LAB',
    urutan: 1,
    judulTugas: 'Inventarisasi & Kalibrasi Perangkat Komputer Lab / Toolset Bengkel TEFA',
    kategori: 'INVENTARIS_LAB',
    deskripsi: 'Mengecek kondisi fisik PC, instalasi sistem operasi, kelengkapan alat kerja mekanik bengkel motor, dan memberi barcode inventaris.',
    targetOutput: 'Kartu Inventaris Ruangan (KIR) Lab/Bengkel & Daftar Kondisi Alat (Baik/Rusak)',
    bobotKpi: 35.0,
    status: 'TERBUKA',
  },
  {
    roleJabatan: 'KEPALA_LAB',
    urutan: 2,
    judulTugas: 'Penerapan Standar Keselamatan & Kesehatan Kerja (K3) Lingkungan Praktik',
    kategori: 'STANDAR_K3',
    deskripsi: 'Memasang rambu K3, memastikan kesiapan tabung APAR pemadam api, kotak P3K, dan SOP penanganan limbah oli bekas bengkel.',
    targetOutput: 'Checklist Inspeksi K3 Ruang Praktik & Dokumentasi Kesiapan Alat Keselamatan',
    bobotKpi: 35.0,
    status: 'TERKUNCI',
  },
  {
    roleJabatan: 'KEPALA_LAB',
    urutan: 3,
    judulTugas: 'Penyusunan Jadwal Praktik Terintegrasi & Laporan Perawatan Berkala (Maintenance)',
    kategori: 'MAINTENANCE_RUTIN',
    deskripsi: 'Menyusun alokasi waktu penggunaan lab/bengkel untuk seluruh rombel serta melakukan perawatan rutin PC jaringan dan mesin perkakas.',
    targetOutput: 'Matriks Jadwal Pemakaian Lab & Logbook Perawatan Alat Praktik',
    bobotKpi: 30.0,
    status: 'TERKUNCI',
  },
];

export async function POST(request: NextRequest) {
  try {
    const auth = authorize(request, [
      Role.SUPER_ADMIN,
      Role.ADMIN_SEKOLAH,
      Role.KEPALA_SEKOLAH,
    ]);

    const { searchParams } = new URL(request.url);
    const tenantKode = searchParams.get('tenant') || 'SMK-DW-KROMENGAN';

    let tenant = auth.tenantId
      ? await prisma.tenant.findUnique({ where: { id: auth.tenantId } })
      : await prisma.tenant.findFirst({
          where: {
            OR: [{ kode: tenantKode }, { kode: 'SMK-SAS-1' }],
          },
        });

    if (!tenant && auth.role === Role.SUPER_ADMIN) {
      tenant = await prisma.tenant.findFirst();
    }

    if (!tenant) {
      return errorResponse('Tenant sekolah tidak ditemukan di database', 404);
    }

    const tenantId = tenant.id;

    // Check if tasks already exist
    const existingCount = await prisma.tugasTambahan.count({
      where: { tenantId },
    });

    if (existingCount > 0 && searchParams.get('force') !== 'true') {
      return successResponse({
        count: existingCount,
        message: `Database sudah memiliki ${existingCount} daftar tugas tambahan. Gunakan ?force=true jika ingin me-reset.`,
      });
    }

    if (searchParams.get('force') === 'true') {
      await prisma.tugasTambahan.deleteMany({ where: { tenantId } });
    }

    let createdCount = 0;
    for (const item of DEFAULT_JOBDESK_TEMPLATES) {
      await prisma.tugasTambahan.create({
        data: {
          tenantId,
          tahunAjaran: '2026/2027',
          semester: 1,
          roleJabatan: item.roleJabatan,
          urutan: item.urutan,
          judulTugas: item.judulTugas,
          kategori: item.kategori,
          deskripsi: item.deskripsi,
          targetOutput: item.targetOutput,
          bobotKpi: item.bobotKpi,
          status: item.status,
        },
      });
      createdCount++;
    }

    return successResponse({
      createdCount,
      tenant: tenant.nama,
      message: `Berhasil menginisialisasi ${createdCount} daftar tugas tambahan terstruktur (4 Waka, Kaprodi, Wali Kelas)`,
    });
  } catch (error) {
    return handleApiError(error);
  }
}

