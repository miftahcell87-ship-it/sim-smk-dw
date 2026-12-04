import { NextRequest, NextResponse } from 'next/server';
import prisma from '@/lib/db';
import { escapeHtml } from '@/lib/html-escape';

// GET /api/laporan/pdf/ppdb/[nomor]
// Lembar Resmi Bukti Pendaftaran Siswa Baru (PPDB 2026/2027) SMKS Dharma Wanita Kromengan
export async function GET(
  request: NextRequest,
  { params }: { params: Promise<{ nomor: string }> }
) {
  try {
    const { nomor } = await params;
    const { searchParams } = new URL(request.url);
    const format = searchParams.get('format');
    const autoPrint = searchParams.get('autoPrint') !== 'false';

    // Cari di database PPDB
    let pendaftar: any = null;
    try {
      pendaftar = await prisma.ppdbPendaftar.findFirst({
        where: {
          OR: [
            { nomorPendaftaran: { equals: nomor, mode: 'insensitive' } },
            { nisn: { equals: nomor, mode: 'insensitive' } },
          ],
        },
        include: {
          periode: true,
          seleksi: true,
        },
      });
    } catch (_) {}

    if (!pendaftar) {
      return NextResponse.json(
        { success: false, error: 'Nomor pendaftaran atau NISN tidak ditemukan' },
        { status: 404 }
      );
    }

    const tglLahirStr = pendaftar.tanggalLahir
      ? new Date(pendaftar.tanggalLahir).toLocaleDateString('id-ID', { day: 'numeric', month: 'long', year: 'numeric' })
      : '-';

    const tglDaftarStr = pendaftar.createdAt
      ? new Date(pendaftar.createdAt).toLocaleDateString('id-ID', { day: 'numeric', month: 'long', year: 'numeric' })
      : new Date().toLocaleDateString('id-ID', { day: 'numeric', month: 'long', year: 'numeric' });

    if (format === 'json') {
      return NextResponse.json({
        success: true,
        data: pendaftar,
      });
    }

    const html = `<!DOCTYPE html>
<html lang="id">
<head>
  <meta charset="UTF-8">
  <title>Bukti Pendaftaran PPDB - ${escapeHtml(pendaftar.nomorPendaftaran)}</title>
  <style>
    @media print {
      .no-print {
        display: none !important;
      }
      body {
        padding: 0 !important;
      }
    }
    @page {
      size: A4 portrait;
      margin: 12mm 15mm;
    }
    * {
      box-sizing: border-box;
      margin: 0;
      padding: 0;
    }
    body {
      font-family: 'Times New Roman', Times, serif;
      font-size: 11pt;
      line-height: 1.35;
      color: #000;
      background: #fff;
      padding: 20px;
    }
    .kop-surat {
      border-bottom: 3px double #000;
      padding-bottom: 8px;
      margin-bottom: 12px;
      display: flex;
      align-items: center;
      gap: 15px;
    }
    .kop-logo {
      width: 75px;
      height: 75px;
      object-fit: contain;
    }
    .kop-text {
      flex: 1;
      text-align: center;
    }
    .kop-yayasan {
      font-size: 11pt;
      font-weight: bold;
      text-transform: uppercase;
      letter-spacing: 0.5px;
    }
    .kop-sekolah {
      font-size: 15pt;
      font-weight: bold;
      color: #004d40;
      text-transform: uppercase;
      letter-spacing: 1px;
      margin: 2px 0;
    }
    .kop-status {
      font-size: 9.5pt;
      font-weight: bold;
      color: #b71c1c;
    }
    .kop-alamat {
      font-size: 8.5pt;
      font-family: Arial, sans-serif;
      color: #333;
      margin-top: 2px;
    }
    .judul-dokumen {
      text-align: center;
      margin: 14px 0 16px 0;
    }
    .judul-dokumen h2 {
      font-size: 13pt;
      font-weight: bold;
      text-transform: uppercase;
      text-decoration: underline;
      letter-spacing: 0.5px;
    }
    .judul-dokumen .nomor-reg {
      font-family: monospace;
      font-size: 12pt;
      font-weight: bold;
      margin-top: 4px;
      color: #004d40;
      background: #e0f2f1;
      display: inline-block;
      padding: 3px 12px;
      border: 1px dashed #00796b;
      border-radius: 4px;
    }
    .barcode-box {
      float: right;
      text-align: center;
      font-family: monospace;
      font-size: 9pt;
      border: 1px solid #999;
      padding: 4px 8px;
      background: #fafafa;
      margin-bottom: 8px;
    }
    .barcode-sim {
      font-size: 18pt;
      letter-spacing: 3px;
      line-height: 1;
    }
    .clear {
      clear: both;
    }
    table.data-table {
      width: 100%;
      border-collapse: collapse;
      margin-bottom: 12px;
    }
    table.data-table td {
      padding: 4px 6px;
      vertical-align: top;
      font-size: 10.5pt;
    }
    table.data-table td.label {
      width: 220px;
      color: #222;
    }
    table.data-table td.colon {
      width: 15px;
      text-align: center;
    }
    table.data-table td.value {
      font-weight: bold;
    }
    .section-title {
      font-size: 10pt;
      font-weight: bold;
      text-transform: uppercase;
      background: #f0fdf4;
      border-left: 4px solid #16a34a;
      padding: 4px 8px;
      margin: 10px 0 6px 0;
      color: #14532d;
      font-family: Arial, sans-serif;
    }
    .syarat-box {
      border: 1px solid #cbd5e1;
      background: #f8fafc;
      padding: 10px 14px;
      border-radius: 6px;
      margin-top: 10px;
      font-size: 9pt;
      font-family: Arial, sans-serif;
    }
    .syarat-box h4 {
      font-size: 9.5pt;
      margin-bottom: 6px;
      color: #0f172a;
    }
    .syarat-box ol {
      padding-left: 20px;
      line-height: 1.4;
    }
    .ttd-container {
      margin-top: 24px;
      width: 100%;
      border-collapse: collapse;
    }
    .ttd-container td {
      width: 50%;
      text-align: center;
      vertical-align: top;
      font-size: 10pt;
    }
    .ttd-space {
      height: 65px;
    }
    .btn-print {
      display: block;
      margin: 0 auto 20px auto;
      background: #0f766e;
      color: white;
      padding: 10px 24px;
      font-size: 12pt;
      font-weight: bold;
      border: none;
      border-radius: 8px;
      cursor: pointer;
      box-shadow: 0 4px 6px rgba(0,0,0,0.15);
    }
    .btn-print:hover {
      background: #115e59;
    }
    @media print {
      .btn-print {
        display: none !important;
      }
      body {
        padding: 0;
      }
    }
  </style>
</head>
<body>
  <button class="btn-print" onclick="window.print()">🖨️ Cetak / Unduh Lembar Bukti (PDF)</button>

  <div class="kop-surat">
    <img src="/school_assets/logo_smk_hd.png" alt="Logo SMK" class="kop-logo" onerror="this.src='/school_assets/logo_smk.png'">
    <div class="kop-text">
      <div class="kop-yayasan">Yayasan Dharma Wanita Kabupaten Malang</div>
      <div class="kop-sekolah">SMKS Dharma Wanita Kromengan</div>
      <div class="kop-status">NPSN: 20517748 &bull; Terakreditasi B &bull; Status: Swasta Mandiri Unggulan</div>
      <div class="kop-alamat">Jl. Desa Slorok - Kromengan, Kec. Kromengan, Kab. Malang, Jawa Timur 65165 &bull; Telp/WA: 0812-3456-7890 &bull; Web: https://smkdw.id</div>
    </div>
  </div>

  <div class="barcode-box">
    <div class="barcode-sim">|||||| |||| | |||||||| |||| | |||</div>
    <div>${escapeHtml(pendaftar.nomorPendaftaran)}</div>
  </div>

  <div class="judul-dokumen">
    <h2>BUKTI PENDAFTARAN PPDB ONLINE T.A. 2026/2027</h2>
    <div class="nomor-reg">NOMOR REGISTRASI: ${escapeHtml(pendaftar.nomorPendaftaran)}</div>
  </div>

  <div class="clear"></div>

  <div class="section-title">A. Data Calon Siswa Baru</div>
  <table class="data-table">
    <tr>
      <td class="label">Nama Lengkap Siswa</td>
      <td class="colon">:</td>
      <td class="value">${escapeHtml(pendaftar.namaLengkap)}</td>
    </tr>
    <tr>
      <td class="label">NISN (Nomor Induk Siswa Nasional)</td>
      <td class="colon">:</td>
      <td class="value">${escapeHtml(pendaftar.nisn || '-')}</td>
    </tr>
    <tr>
      <td class="label">NIK (Nomor Induk Kependudukan)</td>
      <td class="colon">:</td>
      <td class="value">${escapeHtml(pendaftar.nik || '-')}</td>
    </tr>
    <tr>
      <td class="label">Tempat &amp; Tanggal Lahir</td>
      <td class="colon">:</td>
      <td class="value">${escapeHtml(pendaftar.tempatLahir || 'Malang')}, ${escapeHtml(tglLahirStr)}</td>
    </tr>
    <tr>
      <td class="label">Jenis Kelamin</td>
      <td class="colon">:</td>
      <td class="value">${pendaftar.jenisKelamin === 'P' ? 'Perempuan' : 'Laki-laki'}</td>
    </tr>
    <tr>
      <td class="label">Agama</td>
      <td class="colon">:</td>
      <td class="value">${escapeHtml(pendaftar.agama || 'Islam')}</td>
    </tr>
    <tr>
      <td class="label">Asal Sekolah (SMP / MTs)</td>
      <td class="colon">:</td>
      <td class="value">${escapeHtml(pendaftar.asalSekolah)}</td>
    </tr>
    <tr>
      <td class="label">Alamat Tempat Tinggal</td>
      <td class="colon">:</td>
      <td class="value">${escapeHtml(pendaftar.alamat || 'Kromengan, Kab. Malang')}</td>
    </tr>
    <tr>
      <td class="label">No. Telepon / WhatsApp</td>
      <td class="colon">:</td>
      <td class="value">${escapeHtml(pendaftar.telepon)}</td>
    </tr>
  </table>

  <div class="section-title">B. Pilihan Peminatan Kompetensi Keahlian</div>
  <table class="data-table">
    <tr>
      <td class="label">Pilihan Jurusan Utama (Prioritas 1)</td>
      <td class="colon">:</td>
      <td class="value" style="color: #047857; font-size: 11pt;">${escapeHtml(pendaftar.programKeahlianPilihan1)}</td>
    </tr>
    <tr>
      <td class="label">Pilihan Cadangan (Prioritas 2)</td>
      <td class="colon">:</td>
      <td class="value">${escapeHtml(pendaftar.programKeahlianPilihan2 || 'Teknik Komputer & Jaringan')}</td>
    </tr>
    <tr>
      <td class="label">Jalur Pendaftaran</td>
      <td class="colon">:</td>
      <td class="value">Mandiri / Reguler (Fasilitas Bebas Uang Gedung &amp; Beasiswa Siswa)</td>
    </tr>
  </table>

  <div class="section-title">C. Data Orang Tua / Wali Siswa</div>
  <table class="data-table">
    <tr>
      <td class="label">Nama Ayah / Wali</td>
      <td class="colon">:</td>
      <td class="value">${escapeHtml(pendaftar.namaAyah || '-')}</td>
    </tr>
    <tr>
      <td class="label">Nama Ibu Kandung</td>
      <td class="colon">:</td>
      <td class="value">${escapeHtml(pendaftar.namaIbu || '-')}</td>
    </tr>
    <tr>
      <td class="label">No. Kontak Orang Tua</td>
      <td class="colon">:</td>
      <td class="value">${escapeHtml(pendaftar.teleponOrtu || pendaftar.telepon)}</td>
    </tr>
  </table>

  <div class="syarat-box">
    <h4>PETUNJUK &amp; KELENGKAPAN BERKAS DAFTAR ULANG:</h4>
    <ol>
      <li>Simpan lembar bukti pendaftaran ini dan tunjukkan kepada petugas panitia PPDB SMKS Dharma Wanita Kromengan.</li>
      <li>Membawa fotokopi Kartu Keluarga (KK) 2 lembar dan Akta Kelahiran 2 lembar.</li>
      <li>Membawa fotokopi Ijazah / Surat Keterangan Lulus (SKL) SMP/MTs yang telah dilegalisir 2 lembar.</li>
      <li>Pas foto ukuran 3x4 berwarna background merah/biru sebanyak 4 lembar.</li>
      <li>Pelayanan verifikasi &amp; pengukuran seragam: Hari Senin - Sabtu pukul 08.00 s/d 14.00 WIB di Kampus SMKS Dharma Wanita Kromengan.</li>
    </ol>
  </div>

  <table class="ttd-container">
    <tr>
      <td>
        Calon Peserta Didik Baru,<br>
        <div class="ttd-space"></div>
        <strong>${escapeHtml(pendaftar.namaLengkap)}</strong><br>
        <small>Tanda Tangan &amp; Nama Terang</small>
      </td>
      <td>
        Kromengan, ${escapeHtml(tglDaftarStr)}<br>
        Panitia PPDB 2026/2027,<br>
        <div class="ttd-space"></div>
        <strong>Bambang Irawan, S.T.</strong><br>
        <small>NIP. 19820315 200801 1 005</small>
      </td>
    </tr>
  </table>

  ${autoPrint ? '<script>window.onload = function() { setTimeout(function() { window.print(); }, 400); };</script>' : ''}
</body>
</html>`;

    return new NextResponse(html, {
      headers: {
        'Content-Type': 'text/html; charset=utf-8',
        'Cache-Control': 'no-cache',
      },
    });
  } catch (error) {
    return NextResponse.json({ error: 'Gagal membuat dokumen PPDB', details: String(error) }, { status: 500 });
  }
}

