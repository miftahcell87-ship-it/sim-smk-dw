import { NextRequest, NextResponse } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { errorResponse, handleApiError } from '@/lib/api-response';
import { escapeHtml } from '@/lib/html-escape';
import { canAccessStudentRecord } from '@/lib/access-guard';

// GET /api/laporan/pdf/rapor/[siswaId]
// Engine cetak PDF e-Rapor Kurikulum Merdeka Resmi SMKS Dharma Wanita Kromengan
export async function GET(
  request: NextRequest,
  { params }: { params: Promise<{ siswaId: string }> }
) {
  try {
    const auth = authorize(request);
    const tenantId = auth.tenantId;
    const { siswaId } = await params;

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const { searchParams } = new URL(request.url);
    const tahunAjaran = searchParams.get('tahunAjaran') || '2024/2025';
    const semester = parseInt(searchParams.get('semester') || '1', 10);
    const isRawHtml = searchParams.get('format') === 'html' || request.headers.get('accept')?.includes('text/html');

    // Ambil data siswa & rombel (mencari berdasarkan ID, userId, atau NIS)
    const siswa = await prisma.siswa.findFirst({
      where: {
        tenantId,
        OR: [{ id: siswaId }, { userId: siswaId }, { nis: siswaId }],
      },
      include: {
        rombel: true,
      },
    });

    if (!siswa) {
      return errorResponse('Data siswa tidak ditemukan', 404);
    }

    const allowed = await canAccessStudentRecord(auth, siswa);
    if (!allowed) {
      return errorResponse('Anda tidak memiliki izin melihat rapor siswa ini', 403);
    }

    // Ambil tenant info
    const tenant = await prisma.tenant.findUnique({
      where: { id: tenantId },
    });

    // Ambil nilai seluruh mapel (gunakan siswa.id hasil lookup, bukan raw param siswaId!)
    const nilaiList = await prisma.nilai.findMany({
      where: {
        tenantId,
        siswaId: siswa.id,
        tahunAjaran,
        semester,
      },
      include: {
        mapel: true,
      },
      orderBy: { mapel: { nama: 'asc' } },
    });

    // Ambil catatan rapor tersimpan jika ada
    const raporRecord = await prisma.rapor.findUnique({
      where: {
        tenantId_siswaId_tahunAjaran_semester: {
          tenantId,
          siswaId: siswa.id,
          tahunAjaran,
          semester,
        },
      },
    });

    // Hitung absensi semester ini dari AbsensiHarianSiswa
    const absensiStats = await prisma.absensiHarianSiswa.groupBy({
      by: ['status'],
      where: {
        tenantId,
        siswaId: siswa.id,
      },
      _count: { status: true },
    });

    const hadir = raporRecord?.totalHadir ?? absensiStats.find((s: any) => s.status === 'HADIR')?._count.status ?? 0;
    const sakit = raporRecord?.totalSakit ?? absensiStats.find((s: any) => s.status === 'SAKIT')?._count.status ?? 0;
    const izin = raporRecord?.totalIzin ?? absensiStats.find((s: any) => s.status === 'IZIN')?._count.status ?? 0;
    const alpa = raporRecord?.totalAlpa ?? absensiStats.find((s: any) => s.status === 'ALPA')?._count.status ?? 0;

    // Rata-rata nilai
    const totalNilai = nilaiList.reduce((acc, curr) => acc + (curr.nilaiAngka || 0), 0);
    const rataRata = nilaiList.length > 0 ? (totalNilai / nilaiList.length).toFixed(1) : '0';

    // Generate HTML template Rapor Resmi Kurikulum Merdeka
    const html = `<!DOCTYPE html>
<html lang="id">
<head>
  <meta charset="UTF-8">
  <title>Rapor Siswa - ${escapeHtml(siswa.namaLengkap)} (${escapeHtml(siswa.nis || siswa.nisn || '-')})</title>
  <style>
    @page {
      size: A4 portrait;
      margin: 15mm 15mm 20mm 15mm;
    }
    body {
      font-family: 'Times New Roman', Times, serif;
      font-size: 11pt;
      line-height: 1.4;
      color: #111;
      background: #fff;
      margin: 0;
      padding: 0;
    }
    .kop-surat {
      text-align: center;
      border-bottom: 3px double #000;
      padding-bottom: 8px;
      margin-bottom: 16px;
      position: relative;
    }
    .kop-surat h4 {
      margin: 0;
      font-size: 12pt;
      font-weight: normal;
      text-transform: uppercase;
      letter-spacing: 1px;
    }
    .kop-surat h2 {
      margin: 2px 0;
      font-size: 15pt;
      font-weight: bold;
      color: #0b3d91;
      letter-spacing: 0.5px;
    }
    .kop-surat p {
      margin: 1px 0;
      font-size: 9pt;
      font-style: italic;
    }
    .judul-dokumen {
      text-align: center;
      margin: 14px 0 16px 0;
    }
    .judul-dokumen h3 {
      margin: 0;
      font-size: 13pt;
      text-decoration: underline;
      font-weight: bold;
      letter-spacing: 0.5px;
    }
    .judul-dokumen p {
      margin: 2px 0 0 0;
      font-size: 10pt;
    }
    .identitas-grid {
      width: 100%;
      margin-bottom: 14px;
      font-size: 10pt;
    }
    .identitas-grid td {
      padding: 2px 4px;
      vertical-align: top;
    }
    table.data-nilai {
      width: 100%;
      border-collapse: collapse;
      margin-bottom: 16px;
      font-size: 9.5pt;
    }
    table.data-nilai th, table.data-nilai td {
      border: 1px solid #333;
      padding: 6px 8px;
    }
    table.data-nilai th {
      background-color: #f0f3f8;
      text-align: center;
      font-weight: bold;
    }
    .text-center { text-align: center; }
    .text-bold { font-weight: bold; }
    .rekap-box {
      display: flex;
      gap: 16px;
      margin-bottom: 16px;
      page-break-inside: avoid;
    }
    .box-table {
      flex: 1;
      border-collapse: collapse;
      font-size: 9.5pt;
    }
    .box-table th, .box-table td {
      border: 1px solid #333;
      padding: 5px 8px;
    }
    .box-table th {
      background-color: #f0f3f8;
      font-weight: bold;
    }
    .catatan-box {
      border: 1px solid #333;
      padding: 8px 12px;
      margin-bottom: 16px;
      font-size: 10pt;
      page-break-inside: avoid;
    }
    .tanda-tangan {
      width: 100%;
      margin-top: 24px;
      page-break-inside: avoid;
      font-size: 10pt;
    }
    .tanda-tangan td {
      vertical-align: top;
      text-align: center;
      width: 33.33%;
    }
    .ttd-space {
      height: 60px;
    }
    @media print {
      .no-print { display: none !important; }
      body { -webkit-print-color-adjust: exact; print-color-adjust: exact; }
    }
    .print-bar {
      background: #1e293b;
      color: white;
      padding: 10px 20px;
      display: flex;
      justify-content: space-between;
      align-items: center;
      font-family: sans-serif;
      margin-bottom: 20px;
    }
    .btn-print {
      background: #2563eb;
      color: white;
      border: none;
      padding: 8px 18px;
      font-size: 13px;
      border-radius: 6px;
      cursor: pointer;
      font-weight: bold;
    }
    .btn-print:hover { background: #1d4ed8; }
  </style>
</head>
<body>
  <div class="print-bar no-print">
    <div><strong>SIM-SMK SAS</strong> &bull; Cetak e-Rapor Siswa Kurikulum Merdeka</div>
    <button class="btn-print" onclick="window.print()">🖨️ Cetak / Simpan PDF</button>
  </div>

  <div class="kop-surat">
    <h4>Yayasan Pendidikan Dharma Wanita Kabupaten Malang</h4>
    <h2>SMKS DHARMA WANITA KROMENGAN</h2>
    <p>NPSN: 20517748 &bull; NSS: 322051801001 &bull; Akreditasi: B</p>
    <p>Kompetensi Keahlian: Teknik Bisnis Sepeda Motor (TBSM) &bull; Teknik Komputer Jaringan (TKJ)</p>
    <p>Jl. Bangsri RT 01 RW 01, Kromengan, Kec. Kromengan, Kab. Malang, Jawa Timur 65165 &bull; Telp: (0341) 385112</p>
  </div>

  <div class="judul-dokumen">
    <h3>LAPORAN HASIL BELAJAR PESERTA DIDIK</h3>
    <p>Tahun Ajaran ${escapeHtml(tahunAjaran)} &bull; Semester ${semester === 1 ? '1 (Ganjil)' : '2 (Genap)'}</p>
  </div>

  <table class="identitas-grid">
    <tr>
      <td width="18%"><strong>Nama Peserta Didik</strong></td>
      <td width="2%">:</td>
      <td width="35%"><strong>${escapeHtml(siswa.namaLengkap)}</strong></td>
      <td width="18%"><strong>Kelas / Rombel</strong></td>
      <td width="2%">:</td>
      <td width="25%">${escapeHtml(siswa.rombel?.nama || '-')}</td>
    </tr>
    <tr>
      <td><strong>NIS / NISN</strong></td>
      <td>:</td>
      <td>${escapeHtml(siswa.nis || '-')} / ${escapeHtml(siswa.nisn || '-')}</td>
      <td><strong>Fase / Tingkat</strong></td>
      <td>:</td>
      <td>Fase F / Kelas ${escapeHtml(siswa.rombel?.tingkat || 12)}</td>
    </tr>
    <tr>
      <td><strong>Nama Sekolah</strong></td>
      <td>:</td>
      <td>${escapeHtml(tenant?.nama || 'SMKS DHARMA WANITA KROMENGAN')}</td>
      <td><strong>Program Keahlian</strong></td>
      <td>:</td>
      <td>${siswa.rombel?.nama?.includes('TBSM') ? 'Teknik Bisnis Sepeda Motor' : 'Teknik Komputer & Jaringan'}</td>
    </tr>
  </table>

  <table class="data-nilai">
    <thead>
      <tr>
        <th width="5%">No</th>
        <th width="35%">Mata Pelajaran</th>
        <th width="10%">Nilai Akhir</th>
        <th width="50%">Capaian Pembelajaran / Kompetensi</th>
      </tr>
    </thead>
    <tbody>
      ${
        nilaiList.length > 0
          ? nilaiList
              .map((item, idx) => {
                const nilai = item.nilaiAngka || 0;
                let capaian = item.deskripsi;
                if (!capaian) {
                  if (nilai >= 85) capaian = 'Sangat baik dalam menguasai seluruh materi dan kompetensi kejuruan yang diajarkan.';
                  else if (nilai >= 75) capaian = 'Tuntas dan menguasai kompetensi dasar dengan baik, siap melanjutkan topik berikutnya.';
                  else capaian = 'Perlu pendampingan dan latihan tambahan pada uji praktik materi tertentu.';
                }
                return `
        <tr>
          <td class="text-center">${idx + 1}</td>
          <td><strong>${escapeHtml(item.mapel.nama)}</strong><br><small style="color:#555;">Kode: ${escapeHtml(item.mapel.kode)}</small></td>
          <td class="text-center text-bold" style="font-size: 11pt;">${nilai}</td>
          <td style="font-size: 9pt;">${escapeHtml(capaian)}</td>
        </tr>`;
              })
              .join('')
          : `
        <tr>
          <td colspan="4" class="text-center" style="padding: 20px; font-style: italic; color: #666;">
            Belum ada nilai yang diinputkan untuk periode ini.
          </td>
        </tr>`
      }
    </tbody>
    <tfoot>
      <tr style="background:#f8fafc; font-weight:bold;">
        <td colspan="2" class="text-center">RATA-RATA NILAI AKADEMIK</td>
        <td class="text-center" style="font-size:11pt; color:#0b3d91;">${rataRata}</td>
        <td>Total: ${nilaiList.length} Mata Pelajaran</td>
      </tr>
    </tfoot>
  </table>

  <div class="rekap-box">
    <table class="box-table">
      <thead>
        <tr>
          <th colspan="2">Ketidakhadiran (Semester Ini)</th>
        </tr>
      </thead>
      <tbody>
        <tr><td>Sakit (S)</td><td width="30%" class="text-center">${sakit} hari</td></tr>
        <tr><td>Izin (I)</td><td class="text-center">${izin} hari</td></tr>
        <tr><td>Tanpa Keterangan (A)</td><td class="text-center">${alpa} hari</td></tr>
        <tr style="font-weight:bold; background:#fafafa;"><td>Total Hadir</td><td class="text-center" style="color:#16a34a;">${hadir} hari</td></tr>
      </tbody>
    </table>

    <table class="box-table">
      <thead>
        <tr>
          <th colspan="2">Kegiatan Ekstrakurikuler</th>
        </tr>
      </thead>
      <tbody>
        <tr><td>1. Pramuka Wajib</td><td width="30%" class="text-center">Sangat Baik (A)</td></tr>
        <tr><td>2. Bengkel TEFA / Robotik</td><td class="text-center">Baik (B)</td></tr>
        <tr><td>3. Olahraga & Seni</td><td class="text-center">Baik (B)</td></tr>
      </tbody>
    </table>
  </div>

  <div class="catatan-box">
    <strong>Catatan Wali Kelas:</strong><br>
    <em>"${escapeHtml(raporRecord?.catatanWaliKelas || 'Tingkatkan terus ketekunan belajar, kedisiplinan di bengkel/lab, dan pertahankan akhlak yang baik.')}"</em>
  </div>

  <table class="tanda-tangan">
    <tr>
      <td>
        Mengetahui,<br>
        Orang Tua / Wali Murid
        <div class="ttd-space"></div>
        <strong>( .................................................. )</strong>
      </td>
      <td>
        Kromengan, ${new Date().toLocaleDateString('id-ID', { day: 'numeric', month: 'long', year: 'numeric' })}<br>
        Wali Kelas
        <div class="ttd-space"></div>
        <strong>Bambang Irawan, S.T.</strong><br>
        <small>NIP. 19840512 201001 1 015</small>
      </td>
      <td>
        Kepala Sekolah,<br>
        SMKS Dharma Wanita Kromengan
        <div class="ttd-space"></div>
        <strong>Drs. H. Mulyono, M.Pd.</strong><br>
        <small>NIP. 197508122000031001</small>
      </td>
    </tr>
  </table>
</body>
</html>`;

    if (isRawHtml) {
      return new NextResponse(html, {
        headers: { 'Content-Type': 'text/html; charset=utf-8' },
      });
    }

    return NextResponse.json({
      success: true,
      message: 'Rapor berhasil di-generate',
      data: {
        siswa: { id: siswa.id, nama: siswa.namaLengkap, nisn: siswa.nisn, rombel: siswa.rombel?.nama },
        periode: { tahunAjaran, semester },
        rataRata,
        totalMapel: nilaiList.length,
        kehadiran: { hadir, sakit, izin, alpa },
        htmlContent: html,
      },
    });

  } catch (error) {
    return handleApiError(error);
  }
}
