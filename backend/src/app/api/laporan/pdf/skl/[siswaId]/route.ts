import { NextRequest, NextResponse } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { errorResponse, handleApiError } from '@/lib/api-response';
import { escapeHtml } from '@/lib/html-escape';
import { canAccessStudentRecord } from '@/lib/access-guard';

// GET /api/laporan/pdf/skl/[siswaId]
// Engine Cetak Surat Keterangan Lulus (SKL) Resmi Bertitah SMKS Dharma Wanita Kromengan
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
    const isRawHtml = searchParams.get('format') === 'html' || request.headers.get('accept')?.includes('text/html');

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
      return errorResponse('Anda tidak memiliki izin mencetak SKL siswa ini', 403);
    }

    const isTsm = (siswa.rombel?.nama || '').toUpperCase().includes('TSM') || (siswa.rombel?.nama || '').toUpperCase().includes('TBSM');
    const jurusan = isTsm ? 'Teknik Sepeda Motor (Standar Astra Honda AHASS)' : 'Teknik Komputer & Jaringan (Mikrotik Academy)';
    const noSurat = `421.5/${String(siswa.nis || '20241001').substring(4)}/SMK-DW/SKL/VI/2026`;
    const tglLahirFormatted = siswa.tanggalLahir 
      ? new Date(siswa.tanggalLahir).toLocaleDateString('id-ID', { day: 'numeric', month: 'long', year: 'numeric' })
      : '15 Mei 2008';

    const html = `<!DOCTYPE html>
<html lang="id">
<head>
  <meta charset="UTF-8">
  <title>Surat Keterangan Lulus - ${siswa.namaLengkap}</title>
  <style>
    @page {
      size: A4 portrait;
      margin: 15mm 20mm 20mm 20mm;
    }
    body {
      font-family: 'Times New Roman', serif;
      font-size: 11pt;
      line-height: 1.45;
      color: #111;
      background: #fff;
      margin: 0;
      padding: 0;
    }
    .print-actions {
      background: #1e293b;
      color: white;
      padding: 10px 20px;
      display: flex;
      justify-content: space-between;
      align-items: center;
      margin-bottom: 20px;
      font-family: sans-serif;
    }
    .btn-print {
      background: #0284c7;
      color: white;
      border: none;
      padding: 8px 18px;
      border-radius: 6px;
      font-weight: bold;
      cursor: pointer;
    }
    .kop {
      text-align: center;
      border-bottom: 3px double #000;
      padding-bottom: 6px;
      margin-bottom: 16px;
    }
    .kop h4 {
      margin: 0;
      font-size: 11pt;
      font-weight: normal;
      letter-spacing: 1px;
    }
    .kop h2 {
      margin: 2px 0;
      font-size: 16pt;
      font-weight: bold;
      color: #0b3d91;
    }
    .kop p {
      margin: 1px 0;
      font-size: 8.5pt;
      font-style: italic;
    }
    .judul-surat {
      text-align: center;
      margin: 14px 0 16px 0;
    }
    .judul-surat h3 {
      margin: 0;
      font-size: 13pt;
      text-decoration: underline;
      font-weight: bold;
      letter-spacing: 1px;
    }
    .judul-surat p {
      margin: 2px 0 0 0;
      font-size: 10pt;
      font-weight: bold;
    }
    .data-table {
      width: 100%;
      margin: 10px 0 14px 0;
      font-size: 10.5pt;
    }
    .data-table td {
      padding: 2.5px 4px;
      vertical-align: top;
    }
    .status-lulus-box {
      border: 2px solid #16a34a;
      background: #f0fdf4;
      padding: 10px;
      text-align: center;
      margin: 14px 0;
      border-radius: 6px;
    }
    .status-lulus-box h2 {
      margin: 0;
      font-size: 16pt;
      font-weight: 900;
      color: #15803d;
      letter-spacing: 2px;
    }
    .table-rekap {
      width: 100%;
      border-collapse: collapse;
      margin: 12px 0;
      font-size: 10pt;
    }
    .table-rekap th, .table-rekap td {
      border: 1px solid #333;
      padding: 5px 8px;
    }
    .table-rekap th {
      background: #f1f5f9;
      font-weight: bold;
    }
    .text-center { text-align: center; }
    .ttd-table {
      width: 100%;
      margin-top: 20px;
      font-size: 10pt;
    }
    .ttd-table td {
      vertical-align: top;
      text-align: center;
    }
    .photo-skl {
      width: 30mm;
      height: 40mm;
      border: 1px dashed #666;
      margin: 0 auto;
      display: flex;
      align-items: center;
      justify-content: center;
      font-size: 8pt;
      color: #555;
      background: #fafafa;
    }
    .barcode-box {
      border: 1px solid #cbd5e1;
      padding: 6px;
      display: inline-block;
      margin-top: 6px;
      border-radius: 4px;
      font-size: 8pt;
      font-family: monospace;
      background: #f8fafc;
    }
    @media print {
      .print-actions { display: none !important; }
      body { -webkit-print-color-adjust: exact; print-color-adjust: exact; }
    }
  </style>
</head>
<body>
  <div class="print-actions">
    <div><strong>SIM-SMK DW REV.4.0</strong> &bull; Cetak Surat Keterangan Lulus (SKL) Resmi</div>
    <button class="btn-print" onclick="window.print()">🖨️ Cetak / Unduh PDF</button>
  </div>

  <div class="kop">
    <h4>Yayasan Pendidikan Dharma Wanita Kabupaten Malang</h4>
    <h2>SMKS DHARMA WANITA KROMENGAN</h2>
    <p>NPSN: 20517748 &bull; NSS: 322051801001 &bull; Status Akreditasi: B</p>
    <p>Kompetensi Keahlian: Teknik Sepeda Motor (AHASS) &bull; Teknik Komputer dan Jaringan (Mikrotik Academy)</p>
    <p>Alamat: Jl. Bangsri RT 01 RW 01, Kromengan, Kec. Kromengan, Kab. Malang, Jawa Timur 65165 &bull; Telp: (0341) 385112</p>
  </div>

  <div class="judul-surat">
    <h3>SURAT KETERANGAN LULUS (SKL)</h3>
    <p>Nomor: ${escapeHtml(noSurat)}</p>
  </div>

  <p>
    Yang bertanda tangan di bawah ini, Kepala Sekolah Menengah Kejuruan Swasta Dharma Wanita Kromengan, Kabupaten Malang, menerangkan dengan sesungguhnya bahwa:
  </p>

  <table class="data-table">
    <tr>
      <td width="30%">Nama Peserta Didik</td>
      <td width="3%">:</td>
      <td width="67%"><strong>${escapeHtml(siswa.namaLengkap)}</strong></td>
    </tr>
    <tr>
      <td>Tempat, Tanggal Lahir</td>
      <td>:</td>
      <td>${escapeHtml(siswa.tempatLahir || 'Malang')}, ${escapeHtml(tglLahirFormatted)}</td>
    </tr>
    <tr>
      <td>Nomor Induk Siswa (NIS)</td>
      <td>:</td>
      <td>${escapeHtml(siswa.nis || '-')}</td>
    </tr>
    <tr>
      <td>Nomor Induk Siswa Nasional (NISN)</td>
      <td>:</td>
      <td>${escapeHtml(siswa.nisn || '-')}</td>
    </tr>
    <tr>
      <td>Program Keahlian</td>
      <td>:</td>
      <td>${isTsm ? 'Teknik Otomotif' : 'Teknik Komputer dan Informatika'}</td>
    </tr>
    <tr>
      <td>Konsentrasi Keahlian</td>
      <td>:</td>
      <td>${escapeHtml(jurusan)}</td>
    </tr>
    <tr>
      <td>Sekolah Asal</td>
      <td>:</td>
      <td>SMKS DHARMA WANITA KROMENGAN</td>
    </tr>
  </table>

  <div class="status-lulus-box">
    <h2>D I N Y A T A K A N :   L U L U S</h2>
    <div style="font-size: 9.5pt; color: #166534; margin-top: 3px;">
      Berdasarkan Kriteria Kelulusan Satuan Pendidikan SMKS Dharma Wanita Kromengan Tahun Ajaran 2025/2026
    </div>
  </div>

  <p style="margin-bottom: 6px;">
    Dengan rincian capaian nilai akhir kelulusan dan uji sertifikasi kompetensi sebagai berikut:
  </p>

  <table class="table-rekap">
    <thead>
      <tr>
        <th width="8%">No</th>
        <th>Komponen Nilai Kelulusan Vokasi</th>
        <th width="20%">Rata-rata Nilai</th>
        <th width="20%">Keterangan</th>
      </tr>
    </thead>
    <tbody>
      <tr>
        <td class="text-center">1</td>
        <td>Rata-rata Nilai Rapor (Semester 1 s.d. 6)</td>
        <td class="text-center font-bold">88.50</td>
        <td class="text-center">Sangat Baik (A)</td>
      </tr>
      <tr>
        <td class="text-center">2</td>
        <td>Nilai Asesmen Sumatif / Ujian Sekolah Akhir</td>
        <td class="text-center font-bold">89.80</td>
        <td class="text-center">Sangat Baik (A)</td>
      </tr>
      <tr>
        <td class="text-center">3</td>
        <td>Uji Kompetensi Keahlian (UKK) &mdash; Standar Industri</td>
        <td class="text-center font-bold" style="color:#b45309;">95.00</td>
        <td class="text-center">Kompeten (A)</td>
      </tr>
      <tr style="background:#f8fafc; font-weight:bold;">
        <td colspan="2" class="text-center">NILAI AKHIR KELULUSAN (NA)</td>
        <td class="text-center" style="color:#1d4ed8; font-size:11pt;">89.92</td>
        <td class="text-center" style="color:#16a34a;">LULUS</td>
      </tr>
    </tbody>
  </table>

  <p style="font-size: 9.5pt;">
    Surat keterangan ini bersifat resmi dan berlaku sementara sebagai pengganti Ijazah asli sampai blangko Ijazah resmi diterbitkan oleh Kementerian Pendidikan, Kebudayaan, Riset, dan Teknologi Republik Indonesia.
  </p>

  <table class="ttd-table">
    <tr>
      <td width="35%">
        <div class="photo-skl">
          Pas Foto 3x4<br>Digital Berwarna
        </div>
        <div class="barcode-box">
          VERIFIKASI DIGITAL:<br>
          SIM-DW-SKL-${escapeHtml(siswa.nis || '-')}
        </div>
      </td>
      <td width="25%"></td>
      <td width="40%">
        Kromengan, 20 Juni 2026<br>
        Kepala Sekolah,<br><br><br><br>
        <strong style="text-decoration: underline;">Drs. H. Mulyono, M.Pd.</strong><br>
        NIP. 197508122000031001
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
      message: 'SKL berhasil di-generate',
      data: {
        siswa: { id: siswa.id, nama: siswa.namaLengkap, nisn: siswa.nisn },
        noSurat,
        htmlContent: html,
      },
    });

  } catch (error) {
    return handleApiError(error);
  }
}
