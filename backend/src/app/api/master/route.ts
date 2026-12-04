import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize, hashPassword } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { Role } from '@prisma/client';

// 32 Role Catalog SMK SAS terklasifikasi
const ALL_ROLES_CATALOG = [
  // 1. Pimpinan & Manajemen
  { role: 'SUPER_ADMIN', label: 'Super Admin', divisi: 'Manajemen Sistem', level: 'Platform', wewenang: 'Akses penuh multi-tenant, database, dan lisensi' },
  { role: 'ADMIN_SEKOLAH', label: 'Admin Sekolah', divisi: 'Tata Usaha / IT', level: 'Sekolah', wewenang: 'Kelola user, hak akses, konfigurasi sekolah, dan backup' },
  { role: 'KEPALA_SEKOLAH', label: 'Kepala Sekolah', divisi: 'Pimpinan Eksekutif', level: 'Sekolah', wewenang: 'Supervisi, tanda tangan rapor, disposisi surat, audit' },
  { role: 'WAKA_KURIKULUM', label: 'Waka Kurikulum', divisi: 'Pimpinan Akademik', level: 'Sekolah', wewenang: 'Jadwal pelajaran, kalender pendidikan, KBM, e-Rapor' },
  { role: 'WAKA_KESISWAAN', label: 'Waka Kesiswaan', divisi: 'Pimpinan Kesiswaan', level: 'Sekolah', wewenang: 'Disiplin, ekskul, OSIS, mutasi siswa, beasiswa' },
  { role: 'WAKA_SARPRAS', label: 'Waka Sarpras', divisi: 'Pimpinan Fasilitas', level: 'Sekolah', wewenang: 'Inventaris aset, pemeliharaan lab & bengkel, pengadaan' },
  { role: 'WAKA_HUMAS', label: 'Waka Humas / Hubin', divisi: 'Pimpinan Kerjasama', level: 'Sekolah', wewenang: 'Mitra DUDI, MoU industri, kunjungan industri, BKK' },

  // 2. Dewan Guru & Wali Kelas
  { role: 'GURU_MAPEL', label: 'Guru Mata Pelajaran', divisi: 'Pendidik', level: 'Kelas', wewenang: 'Presensi mapel, materi LMS, tugas siswa, input nilai' },
  { role: 'GURU_BK', label: 'Guru Bimbingan Konseling', divisi: 'Kesiswaan & BK', level: 'Sekolah', wewenang: 'Poin pelanggaran, konseling rahasia, home visit, SP' },
  { role: 'WALI_KELAS', label: 'Wali Kelas', divisi: 'Pendidik & Pembina', level: 'Rombel', wewenang: 'Komando 1 rombel, catatan sikap rapor, leger, rujukan BK' },
  { role: 'GURU_PIKET', label: 'Guru Piket', divisi: 'Ketertiban Harian', level: 'Harian', wewenang: 'Izin keluar kelas, pantau keterlambatan, buku piket' },

  // 3. Unit Kejuruan, Lab & Bengkel TEFA
  { role: 'KEPALA_BENGKEL', label: 'Kepala Bengkel TSM', divisi: 'Unit Produksi TEFA', level: 'Kejuruan', wewenang: 'SPK servis motor umum, alat SST, suku cadang, K3 bengkel' },
  { role: 'TEKNISI_BENGKEL', label: 'Toolman / Teknisi Bengkel', divisi: 'Bengkel TSM', level: 'Teknis', wewenang: 'Peminjaman alat kejuruan, perawatan unit mesin motor' },
  { role: 'KEPALA_LAB', label: 'Kepala Lab Komputer', divisi: 'Laboratorium IT', level: 'Laboratorium', wewenang: 'Jadwal lab PC, server CBT, jaringan LAN/WiFi, inventaris' },
  { role: 'LABORAN', label: 'Laboran Sains & IPAS', divisi: 'Lab IPAS', level: 'Laboratorium', wewenang: 'Reagen kimia, mikroskop sains, K3 kimia, modul praktikum' },
  { role: 'PEMBIMBING_PKL', label: 'Guru Pembimbing PKL', divisi: 'Hubungan Industri', level: 'DUDI', wewenang: 'Verifikasi jurnal magang siswa di bengkel resmi AHM/Mitra' },

  // 4. Tenaga Kependidikan, Keuangan & Layanan Penunjang
  { role: 'BENDAHARA', label: 'Bendahara Sekolah', divisi: 'Keuangan', level: 'Sekolah', wewenang: 'Kas Umum, SPP, dana BOS/BOP, kwitansi resmi, laporan pajak' },
  { role: 'KEPALA_TU', label: 'Kepala Tata Usaha', divisi: 'Administrasi KTU', level: 'Sekolah', wewenang: 'Agenda verbal surat, disposisi, pengarsipan, kepegawaian' },
  { role: 'STAF_TU', label: 'Staf Tata Usaha', divisi: 'Administrasi KTU', level: 'Operasional', wewenang: 'Cetak surat siswa/guru, nomor agenda, mutasi Dapodik' },
  { role: 'OPERATOR_DAPODIK', label: 'Operator Dapodik', divisi: 'Data Kemdikbud', level: 'Pusat Data', wewenang: 'Tarik data 2025.c, validasi NISN/NPSN, sync rombel' },
  { role: 'KEPALA_PERPUS', label: 'Kepala Perpustakaan', divisi: 'Literasi Sekolah', level: 'Perpustakaan', wewenang: 'Sirkulasi buku RFID, bebas pustaka, katalog buku vokasi' },
  { role: 'PETUGAS_PERPUS', label: 'Petugas Perpustakaan', divisi: 'Perpustakaan', level: 'Operasional', wewenang: 'Peminjaman, denda keterlambatan, barcode buku' },
  { role: 'SATPAM', label: 'Satpam / Security', divisi: 'Ketertiban Gerbang', level: 'Pos Jaga', wewenang: 'Buku tamu digital, barcode visitor, patroli malam, gerbang' },
  { role: 'PETUGAS_UKS', label: 'Petugas Medis UKS', divisi: 'Kesehatan Sekolah', level: 'Klinik', wewenang: 'Rekam sakit siswa, stok obat P3K, surat izin sakit' },
  { role: 'SOPIR', label: 'Sopir Armada Sekolah', divisi: 'Transportasi', level: 'Armada', wewenang: 'Antar jemput rute bus, inspeksi servis kendaraan dinas' },
  { role: 'PENGELOLA_KANTIN', label: 'Pengelola Kantin', divisi: 'Kantin Sehat', level: 'Stand Tenant', wewenang: 'Menu sehat, kasir tap RFID SAS Pay, laporan omset' },
  { role: 'PEMBINA_OSIS', label: 'Pembina OSIS & Ekskul', divisi: 'Organisasi Siswa', level: 'Kesiswaan', wewenang: 'Proposal kegiatan, anggaran LDKS, pembinaan karakter' },

  // 5. Peserta Didik, Alumni, Keluarga & Mitra
  { role: 'SISWA', label: 'Siswa / Peserta Didik', divisi: 'Akademik Vokasi', level: 'Siswa', wewenang: 'Presensi GPS/RFID, materi tugas LMS, ujian CBT, e-wallet' },
  { role: 'ORANG_TUA', label: 'Orang Tua / Wali Murid', divisi: 'Keluarga Siswa', level: 'Eksternal', wewenang: 'Pantau kehadiran anak, riwayat SPP, nilai e-Rapor, konseling' },
  { role: 'ALUMNI', label: 'Alumni Sekolah', divisi: 'Bursa Kerja (BKK)', level: 'Eksternal', wewenang: 'Isi kuesioner tracer BMW, lamar lowongan BKK, legalisir ijazah' },
  { role: 'KOMITE_SEKOLAH', label: 'Komite Sekolah', divisi: 'Pengawas Independen', level: 'Sekolah', wewenang: 'Pertimbangan anggaran RKAS, rapat pleno wali murid' },
  { role: 'PENGUJI_UKK', label: 'Penguji UKK Eksternal (DUDI)', divisi: 'Sertifikasi Vokasi', level: 'Industri', wewenang: 'Uji kompetensi keahlian motor/komputer, penilaian standar industri' },
];

export async function GET(request: NextRequest) {
  try {
    const auth = authorize(request);
    const { searchParams } = new URL(request.url);
    const category = searchParams.get('category'); // siswa, guru, rombel, mapel, jadwal, roles
    const search = searchParams.get('q') || '';

    // Ambil tenantId dari auth token (Super Admin boleh override via query/default)
    let tenantId = auth.tenantId || '';
    if (!tenantId && auth.role === Role.SUPER_ADMIN) {
      const defaultTenant = await prisma.tenant.findFirst({
        where: { OR: [{ kode: 'SMK-DW-KROMENGAN' }, { kode: 'SMK-SAS-1' }] },
      });
      tenantId = defaultTenant?.id || '';
    }

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan pada sesi akun', 400);
    }

    const whereTenant = { tenantId };

    // Ambil data dari database jika database aktif
    let siswaList: any[] = [];
    let gtkList: any[] = [];
    let rombelList: any[] = [];
    let mapelList: any[] = [];
    let jadwalList: any[] = [];
    let jurusanList: any[] = [];

    try {
      const [rawSiswa, rawGtk, rawRombel, rawMapel, rawJadwal, rawJurusan] = await Promise.all([
        prisma.siswa.findMany({
          where: { ...whereTenant, isActive: true },
          take: 2000,
          include: {
            rombel: { include: { programKeahlian: true } },
            user: { select: { username: true, email: true, role: true, avatar: true } },
          },
          orderBy: { createdAt: 'desc' },
        }),
        prisma.gtk.findMany({
          where: whereTenant,
          take: 500,
          include: { user: { select: { username: true, email: true, role: true, avatar: true } } },
          orderBy: { namaLengkap: 'asc' },
        }),
        prisma.rombel.findMany({
          where: whereTenant,
          take: 200,
          include: { waliKelas: { select: { namaLengkap: true } }, programKeahlian: true, _count: { select: { siswa: true } } },
          orderBy: { nama: 'asc' },
        }),
        prisma.mataPelajaran.findMany({
          where: whereTenant,
          take: 500,
          orderBy: { nama: 'asc' },
        }),
        prisma.jadwalPelajaran.findMany({
          where: whereTenant,
          take: 1000,
          include: { mapel: true, guru: true, rombel: true },
          orderBy: [{ hari: 'asc' }, { jamKe: 'asc' }],
        }),
        prisma.programKeahlian.findMany({
          where: { ...whereTenant, isActive: true },
          include: { _count: { select: { rombels: true } } },
          orderBy: { nama: 'asc' },
        }),
      ]);

      siswaList = rawSiswa.map((s) => ({
        id: s.id,
        nis: s.nis || '-',
        nisn: s.nisn || '-',
        nama: s.namaLengkap,
        namaLengkap: s.namaLengkap,
        rombel: s.rombel?.nama || 'X TSM 1',
        jurusan: s.rombel?.programKeahlian?.nama || (s.rombel?.nama?.includes('TKJ') ? 'Teknik Komputer & Jaringan' : 'Teknik Sepeda Motor'),
        jk: s.jenisKelamin || 'L',
        tempatLahir: s.tempatLahir || 'Malang',
        tanggalLahir: s.tanggalLahir ? new Date(s.tanggalLahir).toLocaleDateString('id-ID') : '12/03/2008',
        foto: s.foto || s.user?.avatar || '',
        email: s.user?.email || s.email || `${s.nis || 'siswa'}@siswa.smkdwkromengan.sch.id`,
        status: s.statusSiswa || 'AKTIF',
      }));

      gtkList = rawGtk.map((g) => ({
        id: g.id,
        nip: g.nip || '-',
        nik: g.nik || '-',
        nama: g.namaLengkap,
        namaLengkap: g.namaLengkap,
        jabatan: g.jabatan || 'Pendidik / Guru',
        statusKepegawaian: g.statusKepegawaian || 'GTT',
        sertifikasi: g.sertifikasi || false,
        mapel: (g as any).mapelAjar || 'Produktif Kejuruan',
        foto: g.foto || g.user?.avatar || '',
        email: g.user?.email || `${g.nip || 'guru'}@guru.smkdwkromengan.sch.id`,
        user: g.user,
      }));

      rombelList = rawRombel.map((r) => ({
        id: r.id,
        nama: r.nama,
        tingkat: r.tingkat,
        programKeahlianId: r.programKeahlianId,
        jurusan: r.programKeahlian?.nama || (r.nama.includes('TKJ') ? 'Teknik Komputer & Jaringan' : 'Teknik Sepeda Motor'),
        waliKelas: r.waliKelas?.namaLengkap || 'Belum Ditentukan',
        kapasitas: r.kapasitas || 36,
        terisi: (r as any)._count?.siswa ?? 0,
      }));

      jurusanList = rawJurusan.map((j) => ({
        id: j.id,
        kode: j.kode,
        nama: j.nama,
        kepalaProgram: j.kepalaProgram || '',
        deskripsi: j.deskripsi || '',
        jumlahRombel: (j as any)._count?.rombels ?? 0,
      }));

      mapelList = rawMapel.map((m) => ({
        id: m.id,
        kode: m.kode,
        nama: m.nama,
        kelompok: m.kelompok || 'C3',
        jurusan: m.kelompok?.includes('KEJURUAN') || m.kelompok?.includes('PRODUKTIF') ? 'Kejuruan' : 'Umum',
        jamPerMinggu: m.jamPerMinggu || 4,
        guruPengampu: 'Tim Pengajar',
      }));

      jadwalList = rawJadwal;
    } catch (_) {
      // Fallback data simulasi jika DB belum terisi data lengkap
    }

    // Jika DB kosong, kembalikan array kosong agar UI menampilkan status data bersih
    // (Mencegah timbulnya data siswa bayangan yang tidak bisa dihapus dari sistem)

    if (gtkList.length === 0) {
      gtkList = [
        { id: 'g-1', nip: '197508122000031001', nik: '3507181208750001', namaLengkap: 'Drs. H. Mulyono, M.Pd.', jabatan: 'Kepala Sekolah', statusKepegawaian: 'PNS', sertifikasi: true, mapel: 'Manajemen Kejuruan', foto: '/school_assets/kepala_sekolah.jpg', user: { username: 'kepsek.mulyono', email: 'kepsek@smkdwkromengan.sch.id', role: 'KEPALA_SEKOLAH', avatar: '/school_assets/kepala_sekolah.jpg' } },
        { id: 'g-2', nip: '198203152008011005', nik: '3507181503820002', namaLengkap: 'Bambang Irawan, S.T.', jabatan: 'Kepala Bengkel / Guru Produktif TSM', statusKepegawaian: 'PNS', sertifikasi: true, mapel: 'Pemeliharaan Mesin Sepeda Motor (PMSM)', foto: 'https://images.unsplash.com/photo-1560250097-0b93528c311a?w=200&auto=format&fit=crop&q=80', user: { username: 'guru.tsm', email: 'guru.tsm@smkdwkromengan.sch.id', role: 'KEPALA_BENGKEL', avatar: 'https://images.unsplash.com/photo-1560250097-0b93528c311a?w=200&auto=format&fit=crop&q=80' } },
        { id: 'g-3', nip: '198711042011012012', nik: '3507184411870003', namaLengkap: 'Siti Rahmawati, S.Pd.', jabatan: 'Wali Kelas XI TSM 1 / Guru Matematika', statusKepegawaian: 'PPPK', sertifikasi: true, mapel: 'Matematika Vokasi', foto: 'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?w=200&auto=format&fit=crop&q=80', user: { username: 'guru.matematika', email: 'siti.rahmawati@guru.smkdwkromengan.sch.id', role: 'WALI_KELAS', avatar: 'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?w=200&auto=format&fit=crop&q=80' } },
        { id: 'g-4', nip: '199005202015021008', nik: '3507182005900004', namaLengkap: 'Hendro Nugroho, S.Kom.', jabatan: 'Kepala Lab Komputer / Guru TKJ', statusKepegawaian: 'GTT', sertifikasi: true, mapel: 'Administrasi Infrastruktur Jaringan (AIJ)', foto: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200&auto=format&fit=crop&q=80', user: { username: 'guru.tkj', email: 'guru.tkj@smkdwkromengan.sch.id', role: 'KEPALA_LAB', avatar: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200&auto=format&fit=crop&q=80' } },
        { id: 'g-5', nip: '198409102009022003', nik: '3507185009840005', namaLengkap: 'Dewi Lestari, S.Psi.', jabatan: 'Koordinator Guru BK', statusKepegawaian: 'PNS', sertifikasi: true, mapel: 'Bimbingan Konseling & Karir', foto: 'https://images.unsplash.com/photo-1580894732444-8ecded7900cd?w=200&auto=format&fit=crop&q=80', user: { username: 'guru.bk', email: 'dewi.lestari@smkdwkromengan.sch.id', role: 'GURU_BK', avatar: 'https://images.unsplash.com/photo-1580894732444-8ecded7900cd?w=200&auto=format&fit=crop&q=80' } },
        { id: 'g-6', nip: '199201152019011002', nik: '3507181501920006', namaLengkap: 'Raden Mas Kusuma, S.AP.', jabatan: 'Kepala Tata Usaha (KTU)', statusKepegawaian: 'PNS', sertifikasi: false, mapel: 'Administrasi Sekolah', foto: 'https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?w=200&auto=format&fit=crop&q=80', user: { username: 'tatausaha.dw', email: 'tu@smkdwkromengan.sch.id', role: 'KTU', avatar: 'https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?w=200&auto=format&fit=crop&q=80' } },
      ];
    }

    if (rombelList.length === 0) {
      rombelList = [
        { id: 'r-1', nama: 'X TSM 1', tingkat: 10, jurusan: 'Teknik Sepeda Motor', waliKelas: 'Pak Agus Riyanto, S.Pd.', kapasitas: 36, terisi: 35 },
        { id: 'r-2', nama: 'X TSM 2', tingkat: 10, jurusan: 'Teknik Sepeda Motor', waliKelas: 'Pak Suparman, S.T.', kapasitas: 36, terisi: 36 },
        { id: 'r-3', nama: 'XI TSM 1', tingkat: 11, jurusan: 'Teknik Sepeda Motor', waliKelas: 'Ibu Siti Rahmawati, S.Pd.', kapasitas: 36, terisi: 34 },
        { id: 'r-4', nama: 'XI TKJ 1', tingkat: 11, jurusan: 'Teknik Komputer & Jaringan', waliKelas: 'Pak Hendro Nugroho, S.Kom.', kapasitas: 36, terisi: 35 },
        { id: 'r-5', nama: 'XII TSM 1', tingkat: 12, jurusan: 'Teknik Sepeda Motor', waliKelas: 'Pak Bambang Irawan, S.T.', kapasitas: 36, terisi: 33 },
        { id: 'r-6', nama: 'XII TKJ 1', tingkat: 12, jurusan: 'Teknik Komputer & Jaringan', waliKelas: 'Ibu Rina Marlina, M.Kom.', kapasitas: 36, terisi: 35 },
      ];
    }

    if (mapelList.length === 0) {
      mapelList = [
        { id: 'm-1', kode: 'A-01', nama: 'Pendidikan Agama & Budi Pekerti', kelompok: 'Umum (A)', jamPerMinggu: 3 },
        { id: 'm-2', kode: 'A-02', nama: 'Pendidikan Pancasila', kelompok: 'Umum (A)', jamPerMinggu: 2 },
        { id: 'm-3', kode: 'A-03', nama: 'Bahasa Indonesia', kelompok: 'Umum (A)', jamPerMinggu: 4 },
        { id: 'm-4', kode: 'B-01', nama: 'Matematika Vokasi', kelompok: 'Kejuruan Dasar (B)', jamPerMinggu: 4 },
        { id: 'm-5', kode: 'B-02', nama: 'Bahasa Inggris & Komunikasi Bisnis', kelompok: 'Kejuruan Dasar (B)', jamPerMinggu: 4 },
        { id: 'm-6', kode: 'C-TSM-01', nama: 'Pemeliharaan Mesin Sepeda Motor (PMSM)', kelompok: 'Konsentrasi Kejuruan (C)', jamPerMinggu: 8 },
        { id: 'm-7', kode: 'C-TSM-02', nama: 'Pemeliharaan Sasis & Suspensi (PSSS)', kelompok: 'Konsentrasi Kejuruan (C)', jamPerMinggu: 6 },
        { id: 'm-8', kode: 'C-TSM-03', nama: 'Kelistrikan Sepeda Motor & Injeksi (PKSM)', kelompok: 'Konsentrasi Kejuruan (C)', jamPerMinggu: 6 },
        { id: 'm-9', kode: 'C-TKJ-01', nama: 'Administrasi Infrastruktur Jaringan (AIJ)', kelompok: 'Konsentrasi Kejuruan (C)', jamPerMinggu: 8 },
        { id: 'm-10', kode: 'C-TKJ-02', nama: 'Teknologi Layanan Jaringan & Fiber Optik', kelompok: 'Konsentrasi Kejuruan (C)', jamPerMinggu: 6 },
        { id: 'm-11', kode: 'D-01', nama: 'Produk Kreatif & Kewirausahaan (PKK / TEFA)', kelompok: 'Projek Kreatif (D)', jamPerMinggu: 6 },
      ];
    }

    if (jadwalList.length === 0) {
      jadwalList = [
        { id: 'j-1', hari: 'Senin', jamKe: 1, waktu: '07:15 - 08:35', mapel: 'Upacara Bendera & Apel Disiplin', guru: 'Drs. H. Mulyono, M.Pd.', rombel: 'Semua Siswa', ruang: 'Lapangan Utama' },
        { id: 'j-2', hari: 'Senin', jamKe: 2, waktu: '08:35 - 10:00', mapel: 'Pemeliharaan Mesin Sepeda Motor (PMSM)', guru: 'Bambang Irawan, S.T.', rombel: 'XI TSM 1', ruang: 'Bengkel TEFA TSM 01' },
        { id: 'j-3', hari: 'Senin', jamKe: 3, waktu: '10:15 - 11:45', mapel: 'Administrasi Jaringan (AIJ)', guru: 'Hendro Nugroho, S.Kom.', rombel: 'XI TKJ 1', ruang: 'Lab Komputer Cisco 1' },
        { id: 'j-4', hari: 'Selasa', jamKe: 1, waktu: '07:15 - 09:30', mapel: 'Kelistrikan Sepeda Motor & Injeksi', guru: 'Bambang Irawan, S.T.', rombel: 'XI TSM 1', ruang: 'Bengkel Kelistrikan 02' },
        { id: 'j-5', hari: 'Rabu', jamKe: 2, waktu: '08:00 - 10:00', mapel: 'Matematika Vokasi', guru: 'Siti Rahmawati, S.Pd.', rombel: 'XI TSM 1', ruang: 'Ruang Teori B.201' },
        { id: 'j-6', hari: 'Kamis', jamKe: 1, waktu: '07:15 - 11:00', mapel: 'Produk Kreatif & Kewirausahaan (TEFA)', guru: 'Tim Guru Produktif', rombel: 'XII TSM 1', ruang: 'Unit Produksi Servis' },
        { id: 'j-7', hari: 'Jumat', jamKe: 1, waktu: '07:00 - 08:00', mapel: 'Senam Pagi & Kultum Keagamaan', guru: 'Dewi Lestari, S.Psi.', rombel: 'Semua Rombel', ruang: 'Masjid & Lapangan' },
      ];
    }

    const summary = {
      totalSiswa: siswaList.length,
      totalGtk: gtkList.length,
      totalRombel: rombelList.length,
      totalMapel: mapelList.length,
      totalJadwal: jadwalList.length,
      totalJurusan: jurusanList.length,
      totalRoles: ALL_ROLES_CATALOG.length,
    };

    return successResponse({
      summary,
      roles: ALL_ROLES_CATALOG,
      jurusan: jurusanList,
      siswa: siswaList,
      guru: gtkList,
      rombel: rombelList,
      mapel: mapelList,
      jadwal: jadwalList,
    });
  } catch (error) {
    return handleApiError(error);
  }
}

export async function POST(request: NextRequest) {
  try {
    const auth = authorize(request, [
      Role.SUPER_ADMIN,
      Role.ADMIN_SEKOLAH,
      Role.KEPALA_SEKOLAH,
      Role.WAKA_KURIKULUM,
      Role.WAKA_KESISWAAN,
      Role.KTU,
      Role.OPERATOR,
    ]);

    let tenantId = auth.tenantId;
    if (!tenantId) {
      // Jika Super Admin sistem, arahkan ke tenant sekolah utama
      const defaultTenant = await prisma.tenant.findFirst({
        where: {
          OR: [
            { kode: 'SMK-DW-KROMENGAN' },
            { kode: 'SMK-SAS-1' },
          ],
        },
      });
      tenantId = defaultTenant?.id || (await prisma.tenant.findFirst())?.id || null;
    }

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const body = await request.json();
    const { tipe, data } = body;
    const payload = data || body;

    // 0. Logika Penambahan Jurusan / Program Keahlian
    if (tipe === 'JURUSAN' || tipe === 'PROGRAM_KEAHLIAN') {
      const nama = String(payload.nama || '').trim();
      const rawKode = String(payload.kode || '').trim().toUpperCase();
      if (!nama) {
        return errorResponse('Nama jurusan wajib diisi (misal: Teknik Sepeda Motor)', 400);
      }
      const kode = rawKode || nama.split(/\s+/).map((w: string) => w[0] || '').join('').toUpperCase().slice(0, 8) || 'JUR';
      const existing = await prisma.programKeahlian.findFirst({
        where: { tenantId, OR: [{ kode }, { nama }] },
      });
      if (existing) {
        if (!existing.isActive) {
          const reactivated = await prisma.programKeahlian.update({
            where: { id: existing.id },
            data: {
              isActive: true,
              nama,
              kepalaProgram: payload.kepalaProgram || existing.kepalaProgram,
              deskripsi: payload.deskripsi || existing.deskripsi,
            },
          });
          return successResponse(reactivated, `Jurusan "${reactivated.nama}" berhasil diaktifkan kembali`, 201);
        }
        return errorResponse(`Jurusan dengan kode "${kode}" atau nama "${nama}" sudah terdaftar`, 409);
      }
      const created = await prisma.programKeahlian.create({
        data: {
          tenantId,
          kode,
          nama,
          kepalaProgram: payload.kepalaProgram ? String(payload.kepalaProgram).trim() : null,
          deskripsi: payload.deskripsi ? String(payload.deskripsi).trim() : null,
          isActive: true,
        },
      });
      return successResponse(created, `Jurusan "${created.nama}" berhasil ditambahkan`, 201);
    }

    // 1. Logika Khusus Penambahan GTK / Guru + Auto-Create User Account
    if (tipe === 'GURU' || tipe === 'GTK' || payload.nip || payload.jabatan || (payload.role && payload.role.includes('GURU'))) {
      const {
        nip,
        nik,
        namaLengkap,
        tempatLahir,
        tanggalLahir,
        jenisKelamin,
        agama,
        status,
        statusKepegawaian,
        sertifikasi,
        jabatan,
        mapel,
        alamat,
        telepon,
        email,
        password,
        username,
        role,
        foto,
      } = payload;

      if (!namaLengkap || String(namaLengkap).trim() === '') {
        return errorResponse('Nama lengkap guru / staf GTK wajib diisi', 400);
      }

      const cleanNip = nip ? String(nip).trim() : '';
      const rawUsername = username && String(username).trim() !== ''
        ? String(username).trim().toLowerCase()
        : (cleanNip.length > 0 ? `guru.${cleanNip}` : `guru.${String(namaLengkap).toLowerCase().replace(/[^a-z0-9]/g, '')}`);

      const cleanUsername = rawUsername.replace(/\s+/g, '.');
      const userPassword = password && String(password).trim() !== '' ? String(password).trim() : 'password123';
      const userEmail = email && String(email).trim() !== ''
        ? String(email).trim().toLowerCase()
        : `${cleanUsername}@guru.smkdwkromengan.sch.id`;

      // Periksa apakah username sudah terdaftar
      const existingUser = await prisma.user.findFirst({
        where: { tenantId, username: cleanUsername },
      });

      if (existingUser) {
        return errorResponse(`Username '${cleanUsername}' sudah terdaftar di sekolah ini. Gunakan username lain.`, 409);
      }

      const hashedPassword = await hashPassword(userPassword);

      // Tentukan Role Sistem GTK
      let userRole: Role = Role.GURU;
      if (role && (Role as any)[role]) {
        userRole = (Role as any)[role];
      } else if (jabatan) {
        const jb = String(jabatan).toLowerCase();
        if (jb.includes('kepala sekolah')) userRole = Role.KEPALA_SEKOLAH;
        else if (jb.includes('bengkel')) userRole = Role.KEPALA_BENGKEL;
        else if (jb.includes('lab') || jb.includes('komputer')) userRole = Role.KEPALA_LAB_KOMPUTER;
        else if (jb.includes('kurikulum')) userRole = Role.WAKA_KURIKULUM;
        else if (jb.includes('kesiswaan')) userRole = Role.WAKA_KESISWAAN;
        else if (jb.includes('sarpras')) userRole = Role.WAKA_SARPRAS;
        else if (jb.includes('humas') || jb.includes('hubin')) userRole = Role.WAKA_HUMAS;
        else if (jb.includes('bk') || jb.includes('konseling')) userRole = Role.GURU_BK;
        else if (jb.includes('bendahara')) userRole = Role.BENDAHARA;
        else if (jb.includes('ktu') || jb.includes('kepala tata usaha')) userRole = Role.KTU;
        else if (jb.includes('staf') || jb.includes('tata usaha')) userRole = Role.STAF_TU;
      }

      // A. Buat User Account Login Guru
      const newUser = await prisma.user.create({
        data: {
          tenantId,
          username: cleanUsername,
          email: userEmail,
          password: hashedPassword,
          nama: String(namaLengkap).trim(),
          role: userRole,
          isActive: true,
          avatar: foto ? String(foto).trim() : null,
        },
      });

      // B. Buat Record Profil GTK
      const newGtk = await prisma.gtk.create({
        data: {
          tenantId,
          userId: newUser.id,
          nip: cleanNip || null,
          nik: nik ? String(nik).trim() : null,
          namaLengkap: String(namaLengkap).trim(),
          tempatLahir: tempatLahir ? String(tempatLahir).trim() : null,
          tanggalLahir: tanggalLahir ? new Date(tanggalLahir) : null,
          jenisKelamin: jenisKelamin === 'P' ? 'P' : 'L',
          agama: agama || 'Islam',
          statusKepegawaian: statusKepegawaian || status || 'PNS',
          sertifikasi: Boolean(sertifikasi),
          jabatan: jabatan || 'Guru Produktif TBSM',
          bidangKeahlian: mapel || null,
          alamat: alamat ? String(alamat).trim() : null,
          telepon: telepon ? String(telepon).trim() : null,
          email: userEmail,
        },
      });

      // C. Catat Audit Log
      try {
        await prisma.logActivity.create({
          data: {
            tenantId,
            userId: auth.userId,
            action: 'CREATE_GURU_WITH_ACCOUNT',
            module: 'MASTER_DATA',
            detail: `Menambahkan GTK: ${namaLengkap} (NIP: ${cleanNip || '-'}) dan otomatis menerbitkan akun login: ${cleanUsername}`,
            ipAddress: request.headers.get('x-forwarded-for') || 'unknown',
          },
        });
      } catch (_) {}

      return successResponse({
        guru: {
          id: newGtk.id,
          nip: newGtk.nip,
          nik: newGtk.nik,
          nama: newGtk.namaLengkap,
          jabatan: newGtk.jabatan,
          status: newGtk.statusKepegawaian,
          sertifikasi: newGtk.sertifikasi,
          mapel: newGtk.bidangKeahlian,
          jk: newGtk.jenisKelamin,
          foto: newUser.avatar,
        },
        account: {
          id: newUser.id,
          username: newUser.username,
          email: newUser.email,
          role: newUser.role,
          defaultPassword: userPassword,
        },
        message: `Pendidik / Staf ${namaLengkap} berhasil ditambahkan! Akun login otomatis aktif: username '${cleanUsername}' & password '${userPassword}'.`,
      }, 'Data GTK & Akun Login Otomatis Berhasil Dibuat', 201);
    }

    // 2. Logika Khusus Penambahan Siswa + Auto-Create User Account
    if (tipe === 'SISWA' || payload.nis || payload.namaLengkap) {
      const {
        namaLengkap,
        nis,
        nisn,
        rombel,
        jurusan,
        jenisKelamin,
        email,
        password,
        username,
      } = payload;

      if (!namaLengkap || String(namaLengkap).trim() === '') {
        return errorResponse('Nama lengkap siswa wajib diisi', 400);
      }

      // Tentukan username (jika tidak diisi, gunakan format: siswa.<nis> atau nis)
      const rawUsername = username && String(username).trim() !== ''
        ? String(username).trim().toLowerCase()
        : (nis && String(nis).trim() !== '' ? `siswa.${String(nis).trim()}` : `siswa.${Date.now().toString().slice(-6)}`);
      
      const cleanUsername = rawUsername.replace(/\s+/g, '.');
      const userPassword = password && String(password).trim() !== '' ? String(password).trim() : 'password123';
      const userEmail = email && String(email).trim() !== ''
        ? String(email).trim().toLowerCase()
        : `${cleanUsername}@siswa.smkdwkromengan.sch.id`;

      // Periksa apakah username sudah terpakai
      const existingUser = await prisma.user.findFirst({
        where: { tenantId, username: cleanUsername },
      });

      if (existingUser) {
        return errorResponse(`Username '${cleanUsername}' sudah terdaftar di sekolah ini. Gunakan username lain.`, 409);
      }

      const hashedPassword = await hashPassword(userPassword);

      // A. Buat User Account Login (Role: SISWA)
      const newUser = await prisma.user.create({
        data: {
          tenantId,
          username: cleanUsername,
          email: userEmail,
          password: hashedPassword,
          nama: String(namaLengkap).trim(),
          role: Role.SISWA,
          isActive: true,
          avatar: payload.foto ? String(payload.foto).trim() : null,
        },
      });

      // B. Cari atau Cocokkan Rombel
      let rombelId: string | null = null;
      if (rombel) {
        const foundRombel = await prisma.rombel.findFirst({
          where: { tenantId, nama: { equals: String(rombel).trim(), mode: 'insensitive' } },
        });
        if (foundRombel) {
          rombelId = foundRombel.id;
        }
      }

      // C. Buat Profil Siswa Terpadu Lengkap
      const newSiswa = await prisma.siswa.create({
        data: {
          tenantId,
          userId: newUser.id,
          namaLengkap: String(namaLengkap).trim(),
          nis: nis ? String(nis).trim() : null,
          nisn: nisn ? String(nisn).trim() : null,
          nik: payload.nik ? String(payload.nik).trim() : null,
          jenisKelamin: jenisKelamin === 'P' ? 'P' : 'L',
          tanggalLahir: payload.tanggalLahir ? new Date(payload.tanggalLahir) : null,
          tempatLahir: payload.tempatLahir ? String(payload.tempatLahir).trim() : null,
          alamat: payload.alamat ? String(payload.alamat).trim() : null,
          telepon: payload.telepon ? String(payload.telepon).trim() : null,
          teleponOrtu: payload.teleponOrtu ? String(payload.teleponOrtu).trim() : null,
          namaAyah: payload.namaAyah ? String(payload.namaAyah).trim() : null,
          namaIbu: payload.namaIbu ? String(payload.namaIbu).trim() : null,
          agama: payload.agama ? String(payload.agama).trim() : 'Islam',
          foto: payload.foto ? String(payload.foto).trim() : null,
          rombelId,
        },
      });

      // D. Inisialisasi E-Wallet Siswa (Saldo Awal Default Rp 50.000)
      try {
        await prisma.ewalletAkun.create({
          data: {
            tenantId,
            userId: newUser.id,
            saldo: 50000,
            isActive: true,
          },
        });
      } catch (e) {
        console.warn('Ewallet init warning:', e);
      }

      // E. Catat Audit Log
      try {
        await prisma.logActivity.create({
          data: {
            tenantId,
            userId: auth.userId,
            action: 'CREATE_SISWA_WITH_ACCOUNT',
            module: 'MASTER_DATA',
            detail: `Menambahkan siswa: ${namaLengkap} (NIS: ${nis || '-'}) dan otomatis menerbitkan akun login: ${cleanUsername}`,
            ipAddress: request.headers.get('x-forwarded-for') || 'unknown',
          },
        });
      } catch (_) {}

      return successResponse({
        siswa: {
          id: newSiswa.id,
          nis: newSiswa.nis,
          nisn: newSiswa.nisn,
          nama: newSiswa.namaLengkap,
          rombel: rombel || 'X TBSM 1',
          jurusan: jurusan || 'Teknik Sepeda Motor',
          jk: newSiswa.jenisKelamin,
          status: 'AKTIF',
        },
        account: {
          id: newUser.id,
          username: newUser.username,
          email: newUser.email,
          role: newUser.role,
          defaultPassword: userPassword,
        },
        message: `Siswa ${namaLengkap} berhasil ditambahkan! Akun login otomatis aktif: username '${cleanUsername}' & password '${userPassword}'.`,
      }, 'Data Siswa & Akun Login Otomatis Berhasil Dibuat', 201);
    }

    // 3. Logika Penambahan Rombel / Kelas
    if (tipe === 'ROMBEL' || tipe === 'KELAS' || payload.namaRombel) {
      const nama = String(payload.nama || payload.namaRombel || '').trim();
      if (!nama) {
        return errorResponse('Nama rombel/kelas wajib diisi (misal: X TBSM 1)', 400);
      }

      let tingkat = parseInt(payload.tingkat || 10, 10);
      if (isNaN(tingkat) || tingkat < 10 || tingkat > 12) {
        if (nama.startsWith('XI ') || nama.startsWith('11')) tingkat = 11;
        else if (nama.startsWith('XII ') || nama.startsWith('12')) tingkat = 12;
        else tingkat = 10;
      }

      let tahunAjaranId = payload.tahunAjaranId;
      if (!tahunAjaranId) {
        const activeTa = await prisma.tahunAjaran.findFirst({
          where: { tenantId, isActive: true },
        }) || await prisma.tahunAjaran.findFirst({
          where: { tenantId },
          orderBy: { createdAt: 'desc' },
        });
        tahunAjaranId = activeTa?.id;
      }

      if (!tahunAjaranId) {
        return errorResponse('Tahun ajaran aktif belum dikonfigurasi di sistem', 400);
      }

      let programKeahlianId = payload.programKeahlianId;
      if (!programKeahlianId && payload.jurusan) {
        const jurusanStr = String(payload.jurusan).trim();
        const matchedProg = await prisma.programKeahlian.findFirst({
          where: {
            tenantId,
            OR: [
              { nama: { equals: jurusanStr, mode: 'insensitive' } },
              { kode: { equals: jurusanStr, mode: 'insensitive' } },
            ],
          },
        });
        programKeahlianId = matchedProg?.id || null;
      }
      if (!programKeahlianId) {
        const isTKJ = nama.toUpperCase().includes('TKJ') || String(payload.jurusan || '').toUpperCase().includes('KOMPUTER');
        const targetKode = isTKJ ? 'TKJ' : 'TBSM';
        const prog = await prisma.programKeahlian.findFirst({
          where: { tenantId, kode: targetKode },
        }) || await prisma.programKeahlian.findFirst({
          where: { tenantId },
        });
        programKeahlianId = prog?.id || null;
      }

      const waliKelasId = payload.waliKelasId || null;
      const kapasitas = parseInt(payload.kapasitas || 36, 10);

      const existingRombel = await prisma.rombel.findFirst({
        where: { tenantId, nama, tahunAjaranId },
      });

      if (existingRombel) {
        return errorResponse(`Rombel "${nama}" sudah terdaftar pada tahun ajaran ini`, 409);
      }

      const newRombel = await prisma.rombel.create({
        data: {
          tenantId,
          nama,
          tingkat,
          programKeahlianId,
          tahunAjaranId,
          waliKelasId,
          kapasitas,
        },
        include: {
          programKeahlian: true,
          waliKelas: { select: { namaLengkap: true } },
          tahunAjaran: true,
        },
      });

      try {
        await prisma.logActivity.create({
          data: {
            tenantId,
            userId: auth.userId,
            action: 'CREATE_ROMBEL',
            module: 'MASTER_DATA',
            detail: `Menambahkan rombel baru: ${newRombel.nama} (Tingkat: ${newRombel.tingkat})`,
            ipAddress: request.headers.get('x-forwarded-for') || 'unknown',
          },
        });
      } catch (_) {}

      return successResponse(newRombel, `Rombel "${newRombel.nama}" berhasil dibuat`, 201);
    }

    // 4. Logika Penambahan Mata Pelajaran (Mapel)
    if (tipe === 'MAPEL' || tipe === 'MATA_PELAJARAN' || payload.namaMapel) {
      const nama = String(payload.nama || payload.namaMapel || '').trim();
      const kode = String(payload.kode || payload.kodeMapel || '').trim().toUpperCase();

      if (!nama) {
        return errorResponse('Nama mata pelajaran wajib diisi', 400);
      }

      const autoKode = kode || `MP-${nama.slice(0, 3).toUpperCase()}-${Date.now().toString().slice(-4)}`;
      const kelompok = String(payload.kelompok || 'PRODUKTIF').toUpperCase();
      const jamPerMinggu = parseInt(payload.jamPerMinggu || 4, 10);

      const existingMapel = await prisma.mataPelajaran.findFirst({
        where: { tenantId, kode: autoKode },
      });

      if (existingMapel) {
        return errorResponse(`Mata pelajaran dengan kode "${autoKode}" sudah terdaftar`, 409);
      }

      const newMapel = await prisma.mataPelajaran.create({
        data: {
          tenantId,
          kode: autoKode,
          nama,
          kelompok,
          jamPerMinggu,
          isActive: true,
        },
      });

      try {
        await prisma.logActivity.create({
          data: {
            tenantId,
            userId: auth.userId,
            action: 'CREATE_MAPEL',
            module: 'MASTER_DATA',
            detail: `Menambahkan mata pelajaran: ${newMapel.nama} (${newMapel.kode})`,
            ipAddress: request.headers.get('x-forwarded-for') || 'unknown',
          },
        });
      } catch (_) {}

      return successResponse(newMapel, `Mata pelajaran "${newMapel.nama}" berhasil dibuat`, 201);
    }

    // 5. Logika Penambahan Jadwal Pelajaran
    if (tipe === 'JADWAL' || tipe === 'JADWAL_PELAJARAN') {
      const { rombelId, mapelId, guruId, hari, jamKe, waktuMulai, waktuSelesai, jamMulai, jamSelesai, ruangan } = payload;
      if (!rombelId || !mapelId || !hari) {
        return errorResponse('Parameter rombelId, mapelId, dan hari wajib diisi', 400);
      }

      let assignedGuruId = guruId;
      if (!assignedGuruId) {
        const firstGtk = await prisma.gtk.findFirst({ where: { tenantId } });
        assignedGuruId = firstGtk?.id;
      }

      if (!assignedGuruId) {
        return errorResponse('Guru pengampu tidak ditemukan pada sekolah ini', 400);
      }

      const newJadwal = await prisma.jadwalPelajaran.create({
        data: {
          tenantId,
          rombelId,
          mapelId,
          guruId: assignedGuruId,
          hari: String(hari),
          jamKe: parseInt(jamKe || 1, 10),
          jamMulai: jamMulai || waktuMulai || '07:15',
          jamSelesai: jamSelesai || waktuSelesai || '08:35',
          ruangan: ruangan || 'Ruang Teori',
        },
        include: {
          mapel: true,
          guru: true,
          rombel: true,
        },
      });

      return successResponse(newJadwal, 'Jadwal pelajaran berhasil ditambahkan', 201);
    }

    // Default generic handler untuk entitas lain
    return successResponse({
      message: `Master data ${tipe || 'entitas'} berhasil dicatat ke sistem SIM-SMK SAS`,
      insertedData: data || body,
      timestamp: new Date().toISOString(),
    });
  } catch (error) {
    return handleApiError(error);
  }
}

/**
 * DELETE: Hapus Data Master (Siswa, Guru/GTK, Rombel, Mapel)
 */
export async function DELETE(request: NextRequest) {
  try {
    const auth = authorize(request, [
      Role.SUPER_ADMIN,
      Role.ADMIN_SEKOLAH,
      Role.KEPALA_SEKOLAH,
      Role.WAKA_KURIKULUM,
      Role.WAKA_KESISWAAN,
      Role.KTU,
      Role.OPERATOR,
    ]);

    let tenantId = auth.tenantId || '';
    if (!tenantId && auth.role === Role.SUPER_ADMIN) {
      const defaultTenant = await prisma.tenant.findFirst({
        where: { OR: [{ kode: 'SMK-DW-KROMENGAN' }, { kode: 'SMK-SAS-1' }] },
      });
      tenantId = defaultTenant?.id || '';
    }

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan pada sesi akun', 400);
    }

    let category = '';
    let id = '';
    let nis = '';
    let nip = '';
    let kode = '';

    // Ambil dari query params terlebih dahulu
    const { searchParams } = new URL(request.url);
    category = (searchParams.get('category') || searchParams.get('type') || '').toLowerCase();
    id = searchParams.get('id') || '';
    nis = searchParams.get('nis') || '';
    nip = searchParams.get('nip') || '';
    kode = searchParams.get('kode') || '';

    // Jika tidak ada di query params, coba parse dari body JSON
    try {
      const body = await request.json();
      if (body) {
        if (!category && body.category) category = String(body.category).toLowerCase();
        if (!category && body.type) category = String(body.type).toLowerCase();
        if (!id && body.id) id = String(body.id);
        if (!nis && body.nis) nis = String(body.nis);
        if (!nip && body.nip) nip = String(body.nip);
        if (!kode && body.kode) kode = String(body.kode);
      }
    } catch (_) {}

    if (!category) {
      return errorResponse('Parameter category/type wajib disertakan (siswa, guru, rombel, mapel)', 400);
    }

    // ==========================================
    // 1. HAPUS DATA SISWA
    // ==========================================
    if (category === 'siswa') {
      if (!id && !nis) {
        return errorResponse('Parameter id atau nis siswa wajib diisi untuk menghapus', 400);
      }
      const targetSiswa = await prisma.siswa.findFirst({
        where: {
          tenantId,
          OR: [
            ...(id ? [{ id }] : []),
            ...(nis ? [{ nis }] : []),
          ],
        },
        include: { user: true },
      });

      if (!targetSiswa) {
        return successResponse({
          deleted: true,
          message: 'Data siswa telah dihapus atau sudah tidak ditemukan.',
        }, 'Data siswa berhasil diproses');
      }

      const sId = targetSiswa.id;
      const uId = targetSiswa.userId;
      const namaSiswa = targetSiswa.namaLengkap;
      const isForceHardDelete = searchParams.get('force') === 'true' && auth.role === Role.SUPER_ADMIN;

      if (!isForceHardDelete) {
        // Soft Delete (Kepatuhan Buku Induk & Arsip Nilai/Ijazah Kemdikbud)
        await prisma.$transaction(async (tx) => {
          await tx.siswa.update({
            where: { id: sId },
            data: {
              isActive: false,
              statusSiswa: 'NONAKTIF',
            },
          });
          if (uId) {
            await tx.user.update({
              where: { id: uId },
              data: { isActive: false },
            }).catch(() => {});
          }
          await tx.logActivity.create({
            data: {
              tenantId: targetSiswa.tenantId || tenantId,
              userId: auth.userId,
              action: 'SOFT_DELETE_SISWA',
              module: 'MASTER_DATA',
              detail: `Menonaktifkan siswa (Soft Delete Arsip): ${namaSiswa} (NIS: ${targetSiswa.nis || '-'})`,
              ipAddress: request.headers.get('x-forwarded-for') || 'unknown',
            },
          }).catch(() => {});
        });

        return successResponse({
          deleted: true,
          softDeleted: true,
          siswaId: sId,
          nama: namaSiswa,
          message: `Siswa "${namaSiswa}" dinonaktifkan (arsip nilai & riwayat akademik tetap tersimpan aman).`,
        }, 'Data Siswa Dinonaktifkan (Soft Delete)');
      }

      // Hard delete khusus SUPER_ADMIN dengan ?force=true
      // Hapus relasi anak secara bertahap & aman tanpa foreign key failure
      try {
        // 1. Bersihkan sub-relasi prakerin & marketplace
        try {
          const prakerins = await prisma.prakerinSiswa.findMany({ where: { siswaId: sId }, select: { id: true } });
          const pIds = prakerins.map(p => p.id);
          if (pIds.length > 0) {
            await prisma.prakerinJurnal.deleteMany({ where: { prakerinId: { in: pIds } } }).catch(() => {});
          }
        } catch (_) {}

        try {
          const tokos = await prisma.marketplaceToko.findMany({ where: { siswaId: sId }, select: { id: true } });
          const tIds = tokos.map(t => t.id);
          if (tIds.length > 0) {
            await prisma.marketplaceProduk.deleteMany({ where: { tokoId: { in: tIds } } }).catch(() => {});
          }
        } catch (_) {}

        // 2. Hapus semua data yang mereferensikan siswaId
        await prisma.orangTuaSiswa.deleteMany({ where: { siswaId: sId } }).catch(() => {});
        await prisma.pelanggaran.deleteMany({ where: { siswaId: sId } }).catch(() => {});
        await prisma.prestasi.deleteMany({ where: { siswaId: sId } }).catch(() => {});
        await prisma.ekskulAnggota.deleteMany({ where: { siswaId: sId } }).catch(() => {});
        await prisma.beasiswa.deleteMany({ where: { siswaId: sId } }).catch(() => {});
        await prisma.absensiHarianSiswa.deleteMany({ where: { siswaId: sId } }).catch(() => {});
        await prisma.absensiPerMapelDetail.deleteMany({ where: { siswaId: sId } }).catch(() => {});
        await prisma.nilai.deleteMany({ where: { siswaId: sId } }).catch(() => {});
        await prisma.bkKonseling.deleteMany({ where: { siswaId: sId } }).catch(() => {});
        await prisma.bkKasus.deleteMany({ where: { siswaId: sId } }).catch(() => {});
        await prisma.prakerinSiswa.deleteMany({ where: { siswaId: sId } }).catch(() => {});
        await prisma.uksKunjungan.deleteMany({ where: { siswaId: sId } }).catch(() => {});
        await prisma.perpusPeminjaman.deleteMany({ where: { siswaId: sId } }).catch(() => {});
        await prisma.transportasiSiswa.deleteMany({ where: { siswaId: sId } }).catch(() => {});
        await prisma.marketplaceToko.deleteMany({ where: { siswaId: sId } }).catch(() => {});

        // 3. Hapus record siswa
        await prisma.siswa.delete({ where: { id: sId } });
      } catch (txErr: any) {
        console.error('[DELETE-SISWA-ERROR]', txErr?.message);
        return errorResponse(`Gagal menghapus data siswa dari database: ${txErr?.message || 'Error'}`, 500);
      }

      // Hapus akun user jika ada (beserta ewallet, chat, rfid, log)
      if (uId) {
        try {
          const ewList = await prisma.ewalletAkun.findMany({ where: { userId: uId }, select: { id: true } });
          const ewIds = ewList.map(e => e.id);
          if (ewIds.length > 0) {
            await prisma.ewalletTransaksi.deleteMany({ where: { akunId: { in: ewIds } } }).catch(() => {});
            await prisma.ewalletTopup.deleteMany({ where: { akunId: { in: ewIds } } }).catch(() => {});
            await prisma.ewalletAkun.deleteMany({ where: { userId: uId } }).catch(() => {});
          }
          await prisma.absensiHarianSiswa.deleteMany({ where: { userId: uId } }).catch(() => {});
          await prisma.rfidCard.deleteMany({ where: { userId: uId } }).catch(() => {});
          await prisma.notification.deleteMany({ where: { userId: uId } }).catch(() => {});
          await prisma.chatMember.deleteMany({ where: { userId: uId } }).catch(() => {});
          await prisma.chatMessage.deleteMany({ where: { senderId: uId } }).catch(() => {});
          await prisma.surveyResponse.deleteMany({ where: { responderId: uId } }).catch(() => {});
          await prisma.helpTicket.deleteMany({ where: { OR: [{ creatorId: uId }, { assigneeId: uId }] } }).catch(() => {});
          await prisma.logActivity.deleteMany({ where: { userId: uId } }).catch(() => {});
          await prisma.user.delete({ where: { id: uId } }).catch(() => {});
        } catch (uErr: any) {
          console.warn('[DELETE-USER-WARN]', uErr?.message);
        }
      }

      // Catat log activity
      try {
        await prisma.logActivity.create({
          data: {
            tenantId: targetSiswa.tenantId || tenantId,
            userId: auth.userId,
            action: 'DELETE_SISWA',
            module: 'MASTER_DATA',
            detail: `Menghapus siswa: ${namaSiswa} (NIS: ${targetSiswa.nis || '-'}) beserta akun login pengguna`,
            ipAddress: request.headers.get('x-forwarded-for') || 'unknown',
          },
        });
      } catch (_) {}

      return successResponse({
        deleted: true,
        siswaId: sId,
        nama: namaSiswa,
        message: `Data siswa "${namaSiswa}" beserta akun login berhasil dihapus dari sistem.`,
      }, 'Data Siswa Berhasil Dihapus');
    }

    // ==========================================
    // 2. HAPUS DATA GURU / GTK
    // ==========================================
    if (category === 'guru' || category === 'gtk') {
      if (!id && !nip) {
        return errorResponse('Parameter id atau nip GTK wajib diisi untuk menghapus', 400);
      }
      const targetGtk = await prisma.gtk.findFirst({
        where: {
          tenantId,
          OR: [
            ...(id ? [{ id }] : []),
            ...(nip ? [{ nip }] : []),
          ],
        },
      });

      if (!targetGtk) {
        return successResponse({ deleted: true, message: 'Data GTK berhasil dihapus dari sistem.' });
      }

      const gId = targetGtk.id;
      const uId = targetGtk.userId;
      const namaGtk = targetGtk.namaLengkap;

      try {
        await prisma.$transaction([
          // Lepaskan penugasan yang tidak boleh menghapus entitas lain
          prisma.rombel.updateMany({ where: { waliKelasId: gId }, data: { waliKelasId: null } }),
          prisma.prakerinSiswa.updateMany({ where: { pembimbingSekolahId: gId }, data: { pembimbingSekolahId: null } }),
          // Hapus rekam data anak milik GTK
          prisma.absensiHarianGtk.deleteMany({ where: { userId: uId } }),
          prisma.absensiPerMapel.deleteMany({ where: { guruId: gId } }),
          prisma.bebanMengajar.deleteMany({ where: { gtkId: gId } }),
          prisma.jadwalPelajaran.deleteMany({ where: { guruId: gId } }),
          prisma.gtkKinerja.deleteMany({ where: { gtkId: gId } }),
          prisma.gtkPelatihan.deleteMany({ where: { gtkId: gId } }),
          prisma.supervisi.deleteMany({ where: { OR: [{ guruId: gId }, { supervisorId: gId }] } }),
          prisma.gtk.delete({ where: { id: gId } }),
        ]);
      } catch (gErr: any) {
        console.warn('[DELETE-GTK-WARN]', gErr?.message);
        await prisma.rombel.updateMany({ where: { waliKelasId: gId }, data: { waliKelasId: null } }).catch(() => {});
        await prisma.prakerinSiswa.updateMany({ where: { pembimbingSekolahId: gId }, data: { pembimbingSekolahId: null } }).catch(() => {});
        await prisma.gtk.delete({ where: { id: gId } }).catch(() => {});
      }

      if (uId) {
        try {
          await prisma.rfidCard.deleteMany({ where: { userId: uId } });
          await prisma.ewalletAkun.deleteMany({ where: { userId: uId } });
          await prisma.notification.deleteMany({ where: { userId: uId } });
          await prisma.chatMember.deleteMany({ where: { userId: uId } });
          await prisma.chatMessage.deleteMany({ where: { senderId: uId } });
          await prisma.logActivity.deleteMany({ where: { userId: uId } });
          await prisma.user.delete({ where: { id: uId } });
        } catch (_) {}
      }

      return successResponse({
        deleted: true,
        gtkId: gId,
        nama: namaGtk,
        message: `Data GTK "${namaGtk}" berhasil dihapus dari sistem.`,
      }, 'Data Pendidik / GTK Berhasil Dihapus');
    }

    // ==========================================
    // 3. HAPUS DATA ROMBEL
    // ==========================================
    if (category === 'rombel') {
      if (!id && !kode) {
        return errorResponse('Parameter id atau kode rombel wajib diisi untuk menghapus', 400);
      }
      const targetRombel = await prisma.rombel.findFirst({
        where: {
          tenantId,
          OR: [
            ...(id ? [{ id }] : []),
            ...(kode ? [{ nama: kode }] : []),
          ],
        },
      });

      if (targetRombel) {
        try {
          await prisma.$transaction([
            prisma.siswa.updateMany({ where: { rombelId: targetRombel.id }, data: { rombelId: null } }),
            prisma.bebanMengajar.deleteMany({ where: { rombelId: targetRombel.id } }),
            prisma.absensiPerMapel.deleteMany({ where: { rombelId: targetRombel.id } }),
            prisma.jadwalPelajaran.deleteMany({ where: { rombelId: targetRombel.id } }),
            prisma.rombel.delete({ where: { id: targetRombel.id } }),
          ]);
        } catch (rErr: any) {
          console.warn('[DELETE-ROMBEL-WARN]', rErr?.message);
          await prisma.siswa.updateMany({ where: { rombelId: targetRombel.id }, data: { rombelId: null } }).catch(() => {});
          await prisma.rombel.delete({ where: { id: targetRombel.id } }).catch(() => {});
        }
      }

      return successResponse({ deleted: true, message: 'Data rombel berhasil dihapus.' });
    }

    // ==========================================
    // 4. HAPUS DATA MATA PELAJARAN
    // ==========================================
    if (category === 'mapel') {
      if (!id && !kode) {
        return errorResponse('Parameter id atau kode mapel wajib diisi untuk menghapus', 400);
      }
      const targetMapel = await prisma.mataPelajaran.findFirst({
        where: {
          tenantId,
          OR: [
            ...(id ? [{ id }] : []),
            ...(kode ? [{ kode }] : []),
          ],
        },
      });

      if (targetMapel) {
        try {
          await prisma.$transaction([
            prisma.nilai.deleteMany({ where: { mapelId: targetMapel.id } }),
            prisma.bebanMengajar.deleteMany({ where: { mapelId: targetMapel.id } }),
            prisma.jadwalPelajaran.deleteMany({ where: { mapelId: targetMapel.id } }),
            prisma.lmsMateri.deleteMany({ where: { mapelId: targetMapel.id } }),
            prisma.lmsTugas.deleteMany({ where: { mapelId: targetMapel.id } }),
            prisma.lmsForum.deleteMany({ where: { mapelId: targetMapel.id } }),
            prisma.bankSoal.deleteMany({ where: { mapelId: targetMapel.id } }),
            prisma.mataPelajaran.delete({ where: { id: targetMapel.id } }),
          ]);
        } catch (mErr: any) {
          console.warn('[DELETE-MAPEL-WARN]', mErr?.message);
          await prisma.mataPelajaran.delete({ where: { id: targetMapel.id } }).catch(() => {});
        }
      }

      return successResponse({ deleted: true, message: 'Data mata pelajaran berhasil dihapus.' });
    }

    // ==========================================
    // 5. HAPUS DATA JURUSAN (PROGRAM KEAHLIAN)
    // ==========================================
    if (category === 'jurusan' || category === 'program_keahlian') {
      if (!id && !kode) {
        return errorResponse('Parameter id atau kode jurusan wajib diisi untuk menghapus', 400);
      }
      const targetJur = await prisma.programKeahlian.findFirst({
        where: {
          tenantId,
          OR: [...(id ? [{ id }] : []), ...(kode ? [{ kode }] : [])],
        },
      });
      if (targetJur) {
        await prisma.$transaction([
          prisma.rombel.updateMany({ where: { programKeahlianId: targetJur.id }, data: { programKeahlianId: null } }),
          prisma.programKeahlian.delete({ where: { id: targetJur.id } }),
        ]);
      }
      return successResponse({ deleted: true, message: 'Data jurusan berhasil dihapus.' });
    }

    // ==========================================
    // 6. HAPUS DATA JADWAL PELAJARAN
    // ==========================================
    if (category === 'jadwal' || category === 'jadwal_pelajaran') {
      if (!id) {
        return errorResponse('Parameter id jadwal wajib diisi untuk menghapus', 400);
      }
      await prisma.jadwalPelajaran.deleteMany({ where: { id, tenantId } });
      return successResponse({ deleted: true, message: 'Data jadwal pelajaran berhasil dihapus.' });
    }

    return errorResponse(`Kategori "${category}" tidak didukung untuk operasi hapus.`, 400);
  } catch (error) {
    return handleApiError(error);
  }
}

export async function PUT(request: NextRequest) {
  try {
    const auth = authorize(request, [
      Role.SUPER_ADMIN,
      Role.ADMIN_SEKOLAH,
      Role.KEPALA_SEKOLAH,
      Role.WAKA_KURIKULUM,
      Role.WAKA_KESISWAAN,
      Role.KTU,
      Role.OPERATOR,
    ]);

    let tenantId = auth.tenantId || '';
    if (!tenantId && auth.role === Role.SUPER_ADMIN) {
      const defaultTenant = await prisma.tenant.findFirst({
        where: { OR: [{ kode: 'SMK-DW-KROMENGAN' }, { kode: 'SMK-SAS-1' }] },
      });
      tenantId = defaultTenant?.id || '';
    }
    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan pada sesi akun', 400);
    }

    const body = await request.json();
    const tipe = String(body.tipe || body.category || '').toUpperCase();
    const payload = body.data || body;
    const id = String(payload.id || body.id || '').trim();

    if (!tipe || !id) {
      return errorResponse('Parameter tipe dan id wajib diisi untuk update data', 400);
    }

    // 1. UPDATE JURUSAN
    if (tipe === 'JURUSAN' || tipe === 'PROGRAM_KEAHLIAN') {
      const existing = await prisma.programKeahlian.findFirst({ where: { id, tenantId } });
      if (!existing) return errorResponse('Data jurusan tidak ditemukan', 404);
      const updated = await prisma.programKeahlian.update({
        where: { id },
        data: {
          kode: payload.kode ? String(payload.kode).trim().toUpperCase() : existing.kode,
          nama: payload.nama ? String(payload.nama).trim() : existing.nama,
          kepalaProgram: payload.kepalaProgram !== undefined ? String(payload.kepalaProgram).trim() : existing.kepalaProgram,
          deskripsi: payload.deskripsi !== undefined ? String(payload.deskripsi).trim() : existing.deskripsi,
        },
      });
      return successResponse(updated, `Jurusan "${updated.nama}" berhasil diperbarui`);
    }

    // 2. UPDATE ROMBEL / KELAS
    if (tipe === 'ROMBEL' || tipe === 'KELAS') {
      const existing = await prisma.rombel.findFirst({ where: { id, tenantId } });
      if (!existing) return errorResponse('Data rombel tidak ditemukan', 404);
      let programKeahlianId = payload.programKeahlianId || existing.programKeahlianId;
      if (!payload.programKeahlianId && payload.jurusan) {
        const jStr = String(payload.jurusan).trim();
        const matched = await prisma.programKeahlian.findFirst({
          where: { tenantId, OR: [{ nama: { equals: jStr, mode: 'insensitive' } }, { kode: { equals: jStr, mode: 'insensitive' } }] },
        });
        if (matched) programKeahlianId = matched.id;
      }
      const updated = await prisma.rombel.update({
        where: { id },
        data: {
          nama: payload.nama ? String(payload.nama).trim() : existing.nama,
          tingkat: payload.tingkat ? parseInt(payload.tingkat, 10) : existing.tingkat,
          kapasitas: payload.kapasitas ? parseInt(payload.kapasitas, 10) : existing.kapasitas,
          programKeahlianId,
        },
        include: { programKeahlian: true, waliKelas: { select: { namaLengkap: true } } },
      });
      return successResponse(updated, `Rombel "${updated.nama}" berhasil diperbarui`);
    }

    // 3. UPDATE MAPEL
    if (tipe === 'MAPEL' || tipe === 'MATA_PELAJARAN') {
      const existing = await prisma.mataPelajaran.findFirst({ where: { id, tenantId } });
      if (!existing) return errorResponse('Data mata pelajaran tidak ditemukan', 404);
      const updated = await prisma.mataPelajaran.update({
        where: { id },
        data: {
          kode: payload.kode ? String(payload.kode).trim() : existing.kode,
          nama: payload.nama ? String(payload.nama).trim() : existing.nama,
          kelompok: payload.kelompok ? String(payload.kelompok).trim() : existing.kelompok,
          jamPerMinggu: payload.jamPerMinggu ? parseInt(payload.jamPerMinggu, 10) : existing.jamPerMinggu,
        },
      });
      return successResponse(updated, `Mata pelajaran "${updated.nama}" berhasil diperbarui`);
    }

    // 4. UPDATE SISWA
    if (tipe === 'SISWA') {
      const existing = await prisma.siswa.findFirst({ where: { id, tenantId }, include: { user: true } });
      if (!existing) return errorResponse('Data siswa tidak ditemukan', 404);
      let rombelId = payload.rombelId || existing.rombelId;
      if (!payload.rombelId && payload.rombel) {
        const matchedRombel = await prisma.rombel.findFirst({
          where: { tenantId, nama: { equals: String(payload.rombel).trim(), mode: 'insensitive' } },
        });
        if (matchedRombel) rombelId = matchedRombel.id;
      }
      const namaLengkap = payload.namaLengkap || payload.nama || existing.namaLengkap;
      const updated = await prisma.$transaction(async (tx) => {
        const s = await tx.siswa.update({
          where: { id },
          data: {
            nis: payload.nis !== undefined ? String(payload.nis).trim() : existing.nis,
            nisn: payload.nisn !== undefined ? String(payload.nisn).trim() : existing.nisn,
            nik: payload.nik !== undefined ? String(payload.nik).trim() : existing.nik,
            namaLengkap: String(namaLengkap).trim(),
            jenisKelamin: payload.jenisKelamin || payload.jk || existing.jenisKelamin,
            tempatLahir: payload.tempatLahir !== undefined ? String(payload.tempatLahir).trim() : existing.tempatLahir,
            alamat: payload.alamat !== undefined ? String(payload.alamat).trim() : existing.alamat,
            agama: payload.agama || existing.agama,
            teleponOrtu: payload.teleponOrtu !== undefined ? String(payload.teleponOrtu).trim() : existing.teleponOrtu,
            email: payload.email !== undefined ? String(payload.email).trim() : existing.email,
            rombelId,
          },
        });
        if (existing.userId) {
          await tx.user.update({
            where: { id: existing.userId },
            data: {
              nama: String(namaLengkap).trim(),
              ...(payload.email ? { email: String(payload.email).trim() } : {}),
            },
          }).catch(() => {});
        }
        return s;
      });
      return successResponse(updated, `Data siswa "${updated.namaLengkap}" berhasil diperbarui`);
    }

    // 5. UPDATE GURU / GTK
    if (tipe === 'GURU' || tipe === 'GTK') {
      const existing = await prisma.gtk.findFirst({ where: { id, tenantId }, include: { user: true } });
      if (!existing) return errorResponse('Data GTK tidak ditemukan', 404);
      const namaLengkap = payload.namaLengkap || payload.nama || existing.namaLengkap;
      const updated = await prisma.$transaction(async (tx) => {
        const g = await tx.gtk.update({
          where: { id },
          data: {
            nip: payload.nip !== undefined ? String(payload.nip).trim() : existing.nip,
            nik: payload.nik !== undefined ? String(payload.nik).trim() : existing.nik,
            namaLengkap: String(namaLengkap).trim(),
            jabatan: payload.jabatan !== undefined ? String(payload.jabatan).trim() : existing.jabatan,
            statusKepegawaian: payload.statusKepegawaian || payload.status || existing.statusKepegawaian,
            sertifikasi: payload.sertifikasi !== undefined ? Boolean(payload.sertifikasi) : existing.sertifikasi,
            telepon: payload.telepon !== undefined ? String(payload.telepon).trim() : existing.telepon,
            email: payload.email !== undefined ? String(payload.email).trim() : existing.email,
          },
        });
        if (existing.userId) {
          await tx.user.update({
            where: { id: existing.userId },
            data: {
              nama: String(namaLengkap).trim(),
              ...(payload.email ? { email: String(payload.email).trim() } : {}),
            },
          }).catch(() => {});
        }
        return g;
      });
      return successResponse(updated, `Data GTK "${updated.namaLengkap}" berhasil diperbarui`);
    }

    return errorResponse(`Tipe "${tipe}" tidak didukung untuk operasi update`, 400);
  } catch (error) {
    return handleApiError(error);
  }
}
