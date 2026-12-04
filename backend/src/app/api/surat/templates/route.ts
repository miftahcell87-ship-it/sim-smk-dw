import { NextRequest } from 'next/server';
import { authorize } from '@/lib/auth';
import { successResponse, handleApiError } from '@/lib/api-response';

export const OFFICIAL_TEMPLATES = [
  // A. Kategori Siswa & Akademik (1 - 15)
  { id: 'SK-01', nama: 'Surat Keterangan Siswa Aktif', kategori: 'SISWA', kode: '421.5/SK-AKTIF' },
  { id: 'SK-02', nama: 'Surat Keterangan Lulus (SKL) Sementara', kategori: 'SISWA', kode: '421.5/SKL' },
  { id: 'SK-03', nama: 'Surat Keterangan Berkelakuan Baik (SKBB)', kategori: 'SISWA', kode: '421.5/SKBB' },
  { id: 'SK-04', nama: 'Surat Keterangan Pindah / Mutasi Keluar', kategori: 'SISWA', kode: '421.5/MUTASI-KELUAR' },
  { id: 'SK-05', nama: 'Surat Keterangan Diterima Mutasi Masuk', kategori: 'SISWA', kode: '421.5/MUTASI-MASUK' },
  { id: 'SK-06', nama: 'Surat Pengantar PKL / Prakerin Industri', kategori: 'PRAKERIN', kode: '421.5/PENGANTAR-PKL' },
  { id: 'SK-07', nama: 'Surat Keterangan Selesai PKL / Praktik Kerja', kategori: 'PRAKERIN', kode: '421.5/SELESAI-PKL' },
  { id: 'SK-08', nama: 'Surat Keterangan Bebas Perpustakaan', kategori: 'PERPUS', kode: '421.5/BEBAS-PERPUS' },
  { id: 'SK-09', nama: 'Surat Keterangan Bebas Keuangan & Kas Komite', kategori: 'KEUANGAN', kode: '421.5/BEBAS-KAS' },
  { id: 'SK-10', nama: 'Surat Keterangan Bebas Alat Lab & Bengkel', kategori: 'SARPRAS', kode: '421.5/BEBAS-LAB' },
  { id: 'SK-11', nama: 'Surat Izin Keluar Lingkungan Sekolah (Dispensasi)', kategori: 'KESISWAAN', kode: '421.5/IZIN-KELUAR' },
  { id: 'SK-12', nama: 'Surat Rekomendasi Siswa Berprestasi / Lomba LKS', kategori: 'KESISWAAN', kode: '421.5/REK-LKS' },
  { id: 'SK-13', nama: 'Surat Rekomendasi Beasiswa (PIP / BAZNAS / Yayasan)', kategori: 'KESISWAAN', kode: '421.5/REK-BEASISWA' },
  { id: 'SK-14', nama: 'Surat Keterangan Pengganti Ijazah / Rapor Hilang', kategori: 'SISWA', kode: '421.5/PENGGANTI-IJAZAH' },
  { id: 'SK-15', nama: 'Surat Permohonan & Bukti Legalisir Dokumen', kategori: 'SISWA', kode: '421.5/LEGALISIR' },

  // B. Kategori BK & Bimbingan Kesiswaan (16 - 25)
  { id: 'SK-16', nama: 'Surat Panggilan Orang Tua / Wali Siswa (BK Tahap 1)', kategori: 'BK', kode: '421.5/BK-PANGGILAN-1' },
  { id: 'SK-17', nama: 'Surat Panggilan Orang Tua / Wali Siswa (BK Tahap 2)', kategori: 'BK', kode: '421.5/BK-PANGGILAN-2' },
  { id: 'SK-18', nama: 'Surat Panggilan Konferensi Kasus (Case Conference)', kategori: 'BK', kode: '421.5/BK-KONFERENSI' },
  { id: 'SK-19', nama: 'Surat Pernyataan & Kontrak Perilaku Siswa', kategori: 'BK', kode: '421.5/BK-KONTRAK' },
  { id: 'SK-20', nama: 'Surat Peringatan Kedisiplinan Siswa (SP-1)', kategori: 'BK', kode: '421.5/SP1' },
  { id: 'SK-21', nama: 'Surat Peringatan Kedisiplinan Siswa (SP-2)', kategori: 'BK', kode: '421.5/SP2' },
  { id: 'SK-22', nama: 'Surat Peringatan Terakhir (SP-3 / Pengembalian ke Ortu)', kategori: 'BK', kode: '421.5/SP3' },
  { id: 'SK-23', nama: 'Surat Tugas Home Visit (Kunjungan Rumah)', kategori: 'BK', kode: '090/ST-HOMEVISIT' },
  { id: 'SK-24', nama: 'Berita Acara Pelaksanaan Home Visit Siswa', kategori: 'BK', kode: '421.5/BA-HOMEVISIT' },
  { id: 'SK-25', nama: 'Surat Rujukan Penanganan Psikolog / Pihak Luar', kategori: 'BK', kode: '421.5/BK-RUJUKAN' },

  // C. Kategori Kepegawaian GTK & SK Kepala Sekolah (26 - 40)
  { id: 'SK-26', nama: 'SK Pembagian Tugas Mengajar & Beban Kerja Guru', kategori: 'SK_KEPSEK', kode: '800/SK-MENGAJAR' },
  { id: 'SK-27', nama: 'SK Pengangkatan Wali Kelas', kategori: 'SK_KEPSEK', kode: '800/SK-WALIKELAS' },
  { id: 'SK-28', nama: 'SK Pengangkatan Guru BK / Konselor Sekolah', kategori: 'SK_KEPSEK', kode: '800/SK-BK' },
  { id: 'SK-29', nama: 'SK Kepala Bengkel TSM & Kepala Lab Komputer / IPAS', kategori: 'SK_KEPSEK', kode: '800/SK-KEPALALAB' },
  { id: 'SK-30', nama: 'SK Kepala Perpustakaan & Petugas Pustaka', kategori: 'SK_KEPSEK', kode: '800/SK-PERPUS' },
  { id: 'SK-31', nama: 'SK Panitia Asesmen / Sumatif / Ujian Sekolah', kategori: 'SK_KEPSEK', kode: '800/SK-PANITIA-UJIAN' },
  { id: 'SK-32', nama: 'SK Tim Pelaksana UKK (Uji Kompetensi Keahlian)', kategori: 'SK_KEPSEK', kode: '800/SK-UKK' },
  { id: 'SK-33', nama: 'SK Tim Pengembang Kurikulum (TPK) Satuan Pendidikan', kategori: 'SK_KEPSEK', kode: '800/SK-KURIKULUM' },
  { id: 'SK-34', nama: 'SK Penetapan Pengurus OSIS / MPK Sekolah', kategori: 'SK_KEPSEK', kode: '800/SK-OSIS' },
  { id: 'SK-35', nama: 'SK Pembina & Pelatih Ekstrakurikuler', kategori: 'SK_KEPSEK', kode: '800/SK-EKSTRA' },
  { id: 'SK-36', nama: 'Surat Perintah Tugas (SPT) Guru / Tenaga Kependidikan', kategori: 'GTK', kode: '090/SPT' },
  { id: 'SK-37', nama: 'Surat Perintah Perjalanan Dinas (SPPD) Sekolah', kategori: 'GTK', kode: '094/SPPD' },
  { id: 'SK-38', nama: 'Surat Izin Cuti Tahunan / Melahirkan GTK', kategori: 'GTK', kode: '850/IZIN-CUTI' },
  { id: 'SK-39', nama: 'Surat Keterangan Aktif Mengajar (NUPTK / Sertifikasi)', kategori: 'GTK', kode: '421.5/KET-MENGAJAR' },
  { id: 'SK-40', nama: 'Surat Rekomendasi Kenaikan Pangkat / Studi Lanjut Guru', kategori: 'GTK', kode: '800/REK-GURU' },

  // D. Kategori Sarpras, Bengkel, Keuangan & Kemitraan DUDI (41 - 50)
  { id: 'SK-41', nama: 'Berita Acara Serah Terima Barang / Sarpras (BAST)', kategori: 'SARPRAS', kode: '028/BAST' },
  { id: 'SK-42', nama: 'Berita Acara Kerusakan Fasilitas / Sarana Sekolah', kategori: 'SARPRAS', kode: '028/BA-RUSAK' },
  { id: 'SK-43', nama: 'Berita Acara Penghapusan Aset / Barang Afkir', kategori: 'SARPRAS', kode: '028/BA-PENGHAPUSAN' },
  { id: 'SK-44', nama: 'Berita Acara Stock Opname Bengkel TSM & Lab IPAS', kategori: 'BENGKEL', kode: '028/BA-STOCK' },
  { id: 'SK-45', nama: 'Formulir Peminjaman Ruang Lab / Aula / Bus Sekolah', kategori: 'SARPRAS', kode: '028/FORM-PINJAM' },
  { id: 'SK-46', nama: 'Kuitansi Resmi Pembayaran Biaya Pendidikan Sekolah', kategori: 'KEUANGAN', kode: '900/KUITANSI' },
  { id: 'SK-47', nama: 'Bukti Kas Keluar (BKK) Operasional Dana Sekolah', kategori: 'KEUANGAN', kode: '900/BKK' },
  { id: 'SK-48', nama: 'Surat Perjanjian Kerja Sama (MoU) dengan Industri (DUDI)', kategori: 'HUMAS', kode: '119/MOU-DUDI' },
  { id: 'SK-49', nama: 'Surat Undangan Rapat Komite / Pertemuan Orang Tua Siswa', kategori: 'TATA_USAHA', kode: '005/UND-KOMITE' },
  { id: 'SK-50', nama: 'Berita Acara Rapat Pleno Kelulusan / Kenaikan Kelas', kategori: 'KURIKULUM', kode: '421.5/BA-PLENO' },
];

// GET /api/surat/templates
export async function GET(request: NextRequest) {
  try {
    authorize(request);
    return successResponse(OFFICIAL_TEMPLATES, '50 template dokumen resmi sekolah berhasil diambil');
  } catch (error) {
    return handleApiError(error);
  }
}
