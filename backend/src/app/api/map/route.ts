import { NextRequest } from 'next/server';
import { successResponse, handleApiError } from '@/lib/api-response';

// GET /api/map
export async function GET(request: NextRequest) {
  try {
    const campusMapData = {
      schoolInfo: {
        nama: 'SMK SAS 1 Jakarta',
        npsn: '20109988',
        alamat: 'Jl. Pendidikan Kejuruan Terpadu No. 10, Jakarta Timur',
        luasTanah: '18.500 m²',
        totalGedung: 8,
        totalRuangan: 42,
        koordinatPusat: {
          latitude: -6.229728,
          longitude: 106.928169,
          radiusPresensiMeter: 150,
        },
      },
      zones: [
        {
          id: 'zone-rektorat',
          nama: 'Zona A - Gedung Manajemen & Rektorat',
          warna: '#1E3A8A',
          lokasi: 'Sayap Depan Utara',
          lantai: 3,
          ruangan: [
            { id: 'r-kepsek', kode: 'A.101', nama: 'Ruang Kepala Sekolah', lantai: 1, pic: 'Drs. H. Ahmad Dahlan, M.Pd.', kapasitas: 15, status: 'BUKA' },
            { id: 'r-ktu', kode: 'A.102', nama: 'Kantor Tata Usaha (KTU)', lantai: 1, pic: 'Dra. Hj. Ratnaningsih', kapasitas: 20, status: 'BUKA' },
            { id: 'r-keuangan', kode: 'A.103', nama: 'Loket Keuangan & Kasir BKU', lantai: 1, pic: 'Ratna Dewi, S.E., M.M.', kapasitas: 10, status: 'BUKA' },
            { id: 'r-waka', kode: 'A.201', nama: 'Ruang Rapat Waka Kurikulum & Kesiswaan', lantai: 2, pic: 'Hendra Wijaya, S.Pd.', kapasitas: 30, status: 'BUKA' },
            { id: 'r-server', kode: 'A.301', nama: 'Pusat Server CBT & NOC Jaringan', lantai: 3, pic: 'Dimas Setiawan, S.Kom.', kapasitas: 8, status: 'TERBATAS' },
          ],
        },
        {
          id: 'zone-guru-bk',
          nama: 'Zona B - Akademik, Dewan Guru & BK',
          warna: '#7C3AED',
          lokasi: 'Sayap Timur',
          lantai: 2,
          ruangan: [
            { id: 'r-guru', kode: 'B.101', nama: 'Ruang Dewan Guru Terpadu', lantai: 1, pic: 'Eko Prasetyo, S.Pd.', kapasitas: 60, status: 'BUKA' },
            { id: 'r-bk-konseling', kode: 'B.102', nama: 'Ruang Bimbingan Konseling (BK Privat)', lantai: 1, pic: 'Dewi Kartika, S.Psi., M.Pd.', kapasitas: 12, status: 'BUKA' },
            { id: 'r-mediasi', kode: 'B.103', nama: 'Ruang Mediasi Kasus Siswa & Ortu', lantai: 1, pic: 'Hj. Endang Sulastri, M.Psi.', kapasitas: 10, status: 'BUKA' },
            { id: 'r-kelas-x', kode: 'B.201', nama: 'Ruang Teori X TSM & TKJ', lantai: 2, pic: 'M. Fadli, S.Pd.', kapasitas: 36, status: 'KBM BERLANGSUNG' },
            { id: 'r-kelas-xi', kode: 'B.202', nama: 'Ruang Teori XI TSM & TKJ', lantai: 2, pic: 'Siti Rahmawati, S.Pd.', kapasitas: 36, status: 'KBM BERLANGSUNG' },
          ],
        },
        {
          id: 'zone-tefa-tsm',
          nama: 'Zona C - Pusat Kejuruan Vokasi Bengkel TSM TEFA',
          warna: '#EA580C',
          lokasi: 'Sayap Barat Daya',
          lantai: 1,
          ruangan: [
            { id: 'r-bengkel-1', kode: 'C.01', nama: 'Bengkel Mesin Sepeda Motor 01', lantai: 1, pic: 'Joko Purnomo, A.Md.T.', kapasitas: 40, status: 'PRAKTIK TEFA' },
            { id: 'r-bengkel-2', kode: 'C.02', nama: 'Bengkel Kelistrikan & Injeksi 02', lantai: 1, pic: 'Agus Supriyanto, S.T.', kapasitas: 35, status: 'PRAKTIK TEFA' },
            { id: 'r-pitstop', kode: 'C.03', nama: 'Unit Layanan Servis Cepat TEFA Motor', lantai: 1, pic: 'Tim Vokasi TSM', kapasitas: 8, status: 'MELAYANI UMUM' },
            { id: 'r-toolman', kode: 'C.04', nama: 'Ruang SST & Gudang Suku Cadang', lantai: 1, pic: 'Teknisi Joko', kapasitas: 10, status: 'BUKA' },
          ],
        },
        {
          id: 'zone-lab-it-ipas',
          nama: 'Zona D - Laboratorium Komputer TKJ & Sains IPAS',
          warna: '#0284C7',
          lokasi: 'Sayap Barat Laut',
          lantai: 2,
          ruangan: [
            { id: 'r-lab-cisco', kode: 'D.101', nama: 'Lab Komputer Cisco & Jaringan TKJ 1', lantai: 1, pic: 'Rahmat Hidayat, S.T.', kapasitas: 36, status: 'LAB AKTIF' },
            { id: 'r-lab-tkj2', kode: 'D.102', nama: 'Lab Komputer Pemrograman & IoT TKJ 2', lantai: 1, pic: 'Fajar Pratama, S.Kom.', kapasitas: 36, status: 'LAB AKTIF' },
            { id: 'r-lab-ipas', kode: 'D.201', nama: 'Lab Sains, Kimia Terapan & Fisika IPAS', lantai: 2, pic: 'Dr. Rina Agustina, M.Si.', kapasitas: 32, status: 'SIAP PRAKTIK' },
            { id: 'r-laboran', kode: 'D.202', nama: 'Ruang Teknisi Laboran & Bahan Kimia', lantai: 2, pic: 'Arif Maulana, A.Md.', kapasitas: 6, status: 'TERBATAS' },
          ],
        },
        {
          id: 'zone-fasilitas',
          nama: 'Zona E - Perpustakaan Digital, Aula & Ibadah',
          warna: '#059669',
          lokasi: 'Pusat Kampus',
          lantai: 2,
          ruangan: [
            { id: 'r-perpus', kode: 'E.101', nama: 'Perpustakaan Digital RFID & Audio Visual', lantai: 1, pic: 'Nurul Aini, S.I.Pust.', kapasitas: 80, status: 'BUKA' },
            { id: 'r-aula', kode: 'E.201', nama: 'Auditorium Graha Sasana Sas', lantai: 2, pic: 'Staf Sarpras', kapasitas: 500, status: 'STANDBY' },
            { id: 'r-masjid', kode: 'E.01', nama: 'Masjid Al-Ikhlas SMK SAS', lantai: 1, pic: 'Rohis Sekolah', kapasitas: 400, status: 'TERBUKA 24 JAM' },
          ],
        },
        {
          id: 'zone-layanan',
          nama: 'Zona F - Fasilitas Pendukung, Kantin, UKS & Keamanan',
          warna: '#D97706',
          lokasi: 'Gerbang & Koridor',
          lantai: 1,
          ruangan: [
            { id: 'r-pos-satpam', kode: 'F.01', nama: 'Pos Keamanan Gerbang Utama & Barrier RFID', lantai: 1, pic: 'Supriyadi (Danru Satpam)', kapasitas: 6, status: 'JAGA 24 JAM' },
            { id: 'r-uks', kode: 'F.02', nama: 'Klinik Medis UKS & Ruang Rawat Darurat', lantai: 1, pic: 'Ns. Fitri Handayani, S.Kep.', kapasitas: 8, status: 'SIAGA MEDIS' },
            { id: 'r-kantin', kode: 'F.03', nama: 'Kantin Sehat SAS & Kasir Tap SAS Pay', lantai: 1, pic: 'Bu Sumarsih', kapasitas: 120, status: 'BUKA' },
            { id: 'r-store', kode: 'F.04', nama: 'SAS Mart & Toko Karya Produk TEFA', lantai: 1, pic: 'Reza Pratama', kapasitas: 20, status: 'BUKA' },
          ],
        },
      ],
      evacuation: {
        titikKumpulUtama: {
          nama: 'Titik Kumpul 1 (Assembly Point Lapangan Utama)',
          latitude: -6.229710,
          longitude: 106.928180,
          kapasitas: 1200,
          keterangan: 'Area terbuka bebas kabel tegangan tinggi & pohon rapuh',
        },
        titikKumpulCadangan: {
          nama: 'Titik Kumpul 2 (Assembly Point Parkir Timur Vokasi)',
          latitude: -6.229600,
          longitude: 106.928350,
          kapasitas: 600,
          keterangan: 'Akses keluar cepat menuju Jl. Pendidikan Utama',
        },
        aparCount: 24,
        hydrantCount: 4,
        jalurEvakuasiStatus: 'JALUR BEBAS HAMBATAN & STERIL',
      },
      shuttleBuses: [
        {
          id: 'bus-01',
          nama: 'Bus Sekolah 01 (Isuzu Elf Long)',
          plat: 'B 7102 SAS',
          sopir: 'Pak Tarjo / Pak Joko Susilo',
          kontak: '0812-8899-7711',
          kapasitas: 19,
          terisi: 17,
          kecepatanKmH: 34,
          rute: 'Rute A (Kepanjen - Sumberpucung - Kampus)',
          status: 'BERJALAN DI JALUR',
          posisiLive: {
            latitude: -6.228500,
            longitude: 106.927100,
            jarakKeSekolahKm: 1.2,
            etaMenit: 4,
          },
        },
        {
          id: 'bus-02',
          nama: 'Minibus Sekolah 02 (Toyota HiAce)',
          plat: 'B 7103 SAS',
          sopir: 'Pak Agus Waluyo',
          kontak: '0813-7722-3344',
          kapasitas: 15,
          terisi: 14,
          kecepatanKmH: 28,
          rute: 'Rute B (Wagir - Ngajum - Kromengan - Kampus)',
          status: 'BERJALAN DI JALUR',
          posisiLive: {
            latitude: -6.231200,
            longitude: 106.929800,
            jarakKeSekolahKm: 2.1,
            etaMenit: 7,
          },
        },
      ],
    };

    return successResponse(campusMapData, 'Data Sistem Peta Kampus & GIS Lengkap berhasil dimuat');
  } catch (error) {
    return handleApiError(error);
  }
}
