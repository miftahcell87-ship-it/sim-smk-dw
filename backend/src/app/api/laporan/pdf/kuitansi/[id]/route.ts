import { NextRequest, NextResponse } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { errorResponse, handleApiError } from '@/lib/api-response';
import { formatRupiahTerbilang } from '@/lib/terbilang';
import { escapeHtml } from '@/lib/html-escape';
import { canAccessStudentRecord, FINANCE_STAFF_ROLES } from '@/lib/access-guard';
import { Role } from '@prisma/client';

// GET /api/laporan/pdf/kuitansi/[id]
// Generator Cetak Kuitansi Resmi Pembayaran Sekolah (SPP / Transaksi Kas / TEFA)
export async function GET(
  request: NextRequest,
  { params }: { params: Promise<{ id: string }> }
) {
  try {
    const auth = authorize(request);
    const tenantId = auth.tenantId;
    const { id } = await params;

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const { searchParams } = new URL(request.url);
    const isRawHtml = searchParams.get('format') === 'html' || request.headers.get('accept')?.includes('text/html');

    // 1. Cek apakah ini ID Pembayaran SPP
    let kuitansiData: {
      nomorKuitansi: string;
      diterimaDari: string;
      uraian: string;
      nominal: number;
      tanggal: Date;
      metode: string;
      petugas: string;
    } | null = null;

    const spp = await prisma.pembayaranSpp.findFirst({
      where: { id, tenantId },
    });

    if (spp) {
      const siswa = await prisma.siswa.findFirst({
        where: { id: spp.siswaId, tenantId },
        include: { rombel: true },
      });

      if (siswa) {
        const allowed = await canAccessStudentRecord(auth, siswa, FINANCE_STAFF_ROLES);
        if (!allowed) {
          return errorResponse('Anda tidak memiliki izin mencetak kuitansi SPP siswa ini', 403);
        }
      } else if (!FINANCE_STAFF_ROLES.includes(auth.role)) {
        return errorResponse('Anda tidak memiliki izin mencetak kuitansi ini', 403);
      }

      const namaBulan = [
        '',
        'Januari',
        'Februari',
        'Maret',
        'April',
        'Mei',
        'Juni',
        'Juli',
        'Agustus',
        'September',
        'Oktober',
        'November',
        'Desember',
      ];

      kuitansiData = {
        nomorKuitansi: `KW-SPP/${spp.tahun}/${String(spp.bulan).padStart(2, '0')}/${spp.id.slice(0, 6).toUpperCase()}`,
        diterimaDari: `${siswa?.namaLengkap || 'Siswa'} (${siswa?.rombel?.nama || 'Siswa SMK SAS'})`,
        uraian: `Pembayaran SPP Bulan ${namaBulan[spp.bulan] || spp.bulan} Tahun ${spp.tahun} - NISN: ${siswa?.nisn || '-'}`,
        nominal: spp.nominal,
        tanggal: spp.tanggalBayar || spp.createdAt,
        metode: spp.metode || 'TUNAI',
        petugas: 'Siti Aminah, S.E. (Bendahara Sekolah)',
      };
    }

    // 2. Jika bukan SPP, cek tabel Transaksi (khusus staf keuangan)
    if (!kuitansiData) {
      const trx = await prisma.transaksi.findFirst({
        where: { id, tenantId },
      });

      if (trx) {
        if (!FINANCE_STAFF_ROLES.includes(auth.role)) {
          return errorResponse('Anda tidak memiliki izin mencetak kuitansi kas sekolah', 403);
        }
        kuitansiData = {
          nomorKuitansi: trx.nomorBukti || `KW-TRX/${new Date(trx.tanggal).getFullYear()}/${trx.id.slice(0, 6).toUpperCase()}`,
          diterimaDari: trx.dibuatOleh || 'Kas Sekolah / Donatur',
          uraian: `${trx.uraian} (${trx.kategori || 'Umum'})`,
          nominal: trx.jumlah,
          tanggal: trx.tanggal,
          metode: trx.sumberDana || 'KAS_TUNAI',
          petugas: trx.diverifikasiOleh || 'Bendahara Pengeluaran',
        };
      }
    }

    // 3. Jika bukan, cek tabel TefaPesanan (khusus staf keuangan/TEFA)
    if (!kuitansiData) {
      const tefa = await prisma.tefaPesanan.findFirst({
        where: { id, tenantId },
        include: { unit: true },
      });

      if (tefa) {
        const tefaRoles: Role[] = [...FINANCE_STAFF_ROLES, Role.KEPALA_BENGKEL, Role.KAPROG_TSM, Role.KAPROG_TKJ, Role.TEKNISI_LABORAN];
        if (!tefaRoles.includes(auth.role)) {
          return errorResponse('Anda tidak memiliki izin mencetak kuitansi TEFA', 403);
        }
        kuitansiData = {
          nomorKuitansi: `KW-TEFA/${new Date(tefa.tanggalMasuk).getFullYear()}/${tefa.id.slice(0, 6).toUpperCase()}`,
          diterimaDari: `${tefa.pelanggan} (Telp: ${tefa.telepon || '-'})`,
          uraian: `Pembayaran Layanan/Produk TEFA: ${tefa.itemPesanan} (${tefa.unit?.nama})`,
          nominal: tefa.totalBiaya || 0,
          tanggal: tefa.tanggalSelesai || tefa.tanggalMasuk,
          metode: 'KAS_TEFA',
          petugas: tefa.unit?.penanggungJawab || 'Kasir Bengkel TEFA',
        };
      }
    }

    // 4. Jika tidak ditemukan, kembalikan 404 (jangan tampilkan data palsu)
    if (!kuitansiData) {
      return errorResponse('Data kuitansi tidak ditemukan', 404);
    }

    const terbilangStr = formatRupiahTerbilang(kuitansiData.nominal);
    const nominalFormatted = new Intl.NumberFormat('id-ID', {
      style: 'currency',
      currency: 'IDR',
      minimumFractionDigits: 0,
    }).format(kuitansiData.nominal);

    const tanggalStr = new Date(kuitansiData.tanggal).toLocaleDateString('id-ID', {
      day: 'numeric',
      month: 'long',
      year: 'numeric',
    });

    const html = `<!DOCTYPE html>
<html lang="id">
<head>
  <meta charset="UTF-8">
  <title>Kuitansi Pembayaran Resmi - ${escapeHtml(kuitansiData.nomorKuitansi)}</title>
  <style>
    @page {
      size: A5 landscape;
      margin: 10mm 15mm;
    }
    body {
      font-family: 'Courier New', Courier, monospace;
      color: #111;
      background: #fff;
      margin: 0;
      padding: 0;
    }
    .kuitansi-border {
      border: 2px solid #000;
      padding: 16px 20px;
      position: relative;
      background: #fafafa;
    }
    .kop {
      border-bottom: 2px solid #000;
      padding-bottom: 8px;
      margin-bottom: 12px;
      display: flex;
      justify-content: space-between;
      align-items: center;
    }
    .kop-info h3 {
      margin: 0;
      font-size: 13pt;
      font-weight: bold;
      color: #0b3d91;
    }
    .kop-info p {
      margin: 2px 0;
      font-size: 8.5pt;
      font-family: Arial, sans-serif;
    }
    .kuitansi-badge {
      text-align: right;
    }
    .kuitansi-badge h2 {
      margin: 0;
      font-size: 16pt;
      font-weight: bold;
      letter-spacing: 2px;
      text-decoration: underline;
    }
    .kuitansi-badge span {
      font-size: 9pt;
      font-weight: bold;
      color: #555;
    }
    table.form-kuitansi {
      width: 100%;
      border-collapse: collapse;
      margin-bottom: 12px;
      font-size: 10pt;
    }
    table.form-kuitansi td {
      padding: 5px 6px;
      vertical-align: top;
    }
    .garis-bawah {
      border-bottom: 1px dotted #444;
      font-weight: bold;
    }
    .terbilang-box {
      background: #eee;
      border: 1px dashed #777;
      padding: 6px 10px;
      font-style: italic;
      font-weight: bold;
      color: #1e3a8a;
    }
    .footer-kuitansi {
      display: flex;
      justify-content: space-between;
      align-items: flex-end;
      margin-top: 10px;
    }
    .nominal-box {
      border: 2px solid #000;
      padding: 8px 16px;
      background: #fff;
      font-size: 14pt;
      font-weight: bold;
      letter-spacing: 1px;
      display: inline-block;
    }
    .ttd-box {
      text-align: center;
      width: 200px;
      font-size: 9.5pt;
      position: relative;
    }
    .cap-lunas {
      position: absolute;
      top: 15px;
      left: 15px;
      border: 3px double #dc2626;
      color: #dc2626;
      font-size: 15pt;
      font-weight: bold;
      padding: 4px 14px;
      transform: rotate(-15deg);
      border-radius: 6px;
      opacity: 0.85;
      text-transform: uppercase;
      letter-spacing: 2px;
    }
    .ttd-space {
      height: 45px;
    }
    @media print {
      .no-print { display: none !important; }
      body { -webkit-print-color-adjust: exact; print-color-adjust: exact; }
    }
    .print-bar {
      background: #1e293b;
      color: white;
      padding: 8px 16px;
      display: flex;
      justify-content: space-between;
      align-items: center;
      font-family: sans-serif;
      margin-bottom: 14px;
    }
    .btn-print {
      background: #2563eb;
      color: white;
      border: none;
      padding: 6px 14px;
      font-size: 12px;
      border-radius: 4px;
      cursor: pointer;
      font-weight: bold;
    }
  </style>
</head>
<body>
  <div class="print-bar no-print">
    <div><strong>SIM-SMK SAS</strong> &bull; Cetak Bukti Pembayaran Resmi</div>
    <button class="btn-print" onclick="window.print()">🖨️ Cetak Kuitansi</button>
  </div>

  <div class="kuitansi-border">
    <div class="kop">
      <div class="kop-info">
        <h3>SMKS DHARMA WANITA KROMENGAN</h3>
        <p>NPSN: 20517715 &bull; Jl. Bangsri RT 01 RW 01, Kromengan, Malang &bull; Telp: (0341) 385112</p>
      </div>
      <div class="kuitansi-badge">
        <h2>KUITANSI</h2>
        <span>No: ${escapeHtml(kuitansiData.nomorKuitansi)}</span>
      </div>
    </div>

    <table class="form-kuitansi">
      <tr>
        <td width="22%">Telah Diterima Dari</td>
        <td width="2%">:</td>
        <td class="garis-bawah">${escapeHtml(kuitansiData.diterimaDari)}</td>
      </tr>
      <tr>
        <td>Uang Sejumlah</td>
        <td>:</td>
        <td>
          <div class="terbilang-box"># ${escapeHtml(terbilangStr)} #</div>
        </td>
      </tr>
      <tr>
        <td>Untuk Pembayaran</td>
        <td>:</td>
        <td class="garis-bawah">${escapeHtml(kuitansiData.uraian)}</td>
      </tr>
      <tr>
        <td>Metode Pembayaran</td>
        <td>:</td>
        <td><strong>${escapeHtml(kuitansiData.metode)}</strong></td>
      </tr>
    </table>

    <div class="footer-kuitansi">
      <div>
        <div style="font-size: 9pt; margin-bottom: 4px; font-weight: bold;">JUMLAH NOMINAL:</div>
        <div class="nominal-box">${escapeHtml(nominalFormatted)}</div>
      </div>

      <div class="ttd-box">
        <div class="cap-lunas">LUNAS</div>
        <div>Kromengan, ${escapeHtml(tanggalStr)}</div>
        <div>Kasir / Bendahara,</div>
        <div class="ttd-space"></div>
        <strong><u>${escapeHtml(kuitansiData.petugas)}</u></strong>
      </div>
    </div>
  </div>
</body>
</html>`;

    if (isRawHtml) {
      return new NextResponse(html, {
        headers: { 'Content-Type': 'text/html; charset=utf-8' },
      });
    }

    return NextResponse.json({
      success: true,
      message: 'Kuitansi berhasil di-generate',
      data: {
        nomorKuitansi: kuitansiData.nomorKuitansi,
        diterimaDari: kuitansiData.diterimaDari,
        nominal: kuitansiData.nominal,
        terbilang: terbilangStr,
        uraian: kuitansiData.uraian,
        tanggal: tanggalStr,
        htmlContent: html,
      },
    });
  } catch (error) {
    return handleApiError(error);
  }
}
