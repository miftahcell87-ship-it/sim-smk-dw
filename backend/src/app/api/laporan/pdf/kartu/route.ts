import { NextRequest, NextResponse } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { handleApiError } from '@/lib/api-response';
import { escapeHtml, sanitizeUrl } from '@/lib/html-escape';

// GET /api/laporan/pdf/kartu?tipe=siswa|guru&id=...&nis=...&nip=...
// Engine Cetak Kartu Pelajar Digital & KTA GTK Resmi SMKS Dharma Wanita Kromengan
export async function GET(request: NextRequest) {
  try {
    const auth = authorize(request);
    const tenantId = auth.tenantId;
    const { searchParams } = new URL(request.url);
    const tipe = (searchParams.get('tipe') || 'siswa').toLowerCase();
    const id = searchParams.get('id') || '';
    const nis = searchParams.get('nis') || '';
    const nip = searchParams.get('nip') || '';
    const autoPrint = searchParams.get('autoPrint') === 'true';

    let cardData: any = null;

    if (tipe.includes('guru') || tipe.includes('gtk')) {
      // Data Guru (terisolasi per tenant)
      try {
        if (id || nip) {
          cardData = await prisma.gtk.findFirst({
            where: {
              ...(tenantId ? { tenantId } : {}),
              OR: [
                ...(id ? [{ id }] : []),
                ...(nip ? [{ nip }] : []),
              ],
            },
            include: { user: true },
          });
        }
      } catch (_) {}

      if (!cardData) {
        cardData = {
          namaLengkap: 'Bambang Irawan, S.T.',
          nip: nip || '198203152008011005',
          nik: '3507181503820002',
          jabatan: 'Kepala Bengkel / Guru Produktif TSM',
          bidangKeahlian: 'Pemeliharaan Mesin Sepeda Motor (PMSM)',
          statusKepegawaian: 'PNS',
          jenisKelamin: 'L',
          telepon: '081234567890',
          email: 'guru.tsm@smkdwkromengan.sch.id',
          foto: 'https://images.unsplash.com/photo-1560250097-0b93528c311a?w=400&auto=format&fit=crop&q=80',
        };
      } else {
        cardData = {
          ...cardData,
          foto: cardData.user?.avatar || 'https://images.unsplash.com/photo-1560250097-0b93528c311a?w=400&auto=format&fit=crop&q=80',
          mapel: cardData.bidangKeahlian || 'Guru Kejuruan',
        };
      }

      const safeNama = escapeHtml(cardData.namaLengkap);
      const safeNip = escapeHtml(cardData.nip || '-');
      const safeNik = escapeHtml(cardData.nik || '350718...');
      const safeJabatan = escapeHtml(cardData.jabatan || 'Guru Mapel');
      const safeMapel = escapeHtml(cardData.bidangKeahlian || cardData.mapel || 'Teknik Sepeda Motor');
      const safeStatus = escapeHtml(cardData.statusKepegawaian || 'PNS');
      const safeEmail = escapeHtml(cardData.email || cardData.user?.email || 'guru@smkdwkromengan.sch.id');
      const safeFoto = sanitizeUrl(cardData.foto, 'https://images.unsplash.com/photo-1560250097-0b93528c311a?w=200');

      const html = `<!DOCTYPE html>
<html lang="id">
<head>
  <meta charset="UTF-8">
  <title>KTA GTK - ${safeNama}</title>
  <style>
    @page { size: A4 portrait; margin: 15mm; }
    * { box-sizing: border-box; margin: 0; padding: 0; }
    body { font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; background: #f8fafc; padding: 20px; text-align: center; }
    .card-sheet { display: flex; flex-wrap: wrap; justify-content: center; gap: 24px; margin: 20px auto; max-width: 800px; }
    .id-card {
      width: 85.6mm;
      height: 54mm;
      border-radius: 12px;
      overflow: hidden;
      box-shadow: 0 8px 16px rgba(0,0,0,0.15);
      position: relative;
      background: linear-gradient(135deg, #1e1b4b 0%, #3b0764 60%, #1e1035 100%);
      color: #fff;
      display: flex;
      flex-direction: column;
      border: 1.5px solid #c084fc;
      page-break-inside: avoid;
    }
    .card-header {
      background: rgba(255,255,255,0.08);
      border-bottom: 1px solid rgba(255,255,255,0.15);
      padding: 5px 8px;
      display: flex;
      align-items: center;
      gap: 8px;
    }
    .card-header img { width: 28px; height: 28px; object-fit: contain; }
    .header-text { text-align: left; }
    .header-text h3 { font-size: 7.5pt; font-weight: 800; letter-spacing: 0.3px; color: #fff; line-height: 1.1; }
    .header-text p { font-size: 5.5pt; color: #facc15; font-weight: 700; letter-spacing: 0.5px; }
    .card-body {
      display: flex;
      padding: 6px 8px;
      gap: 10px;
      flex: 1;
      align-items: center;
    }
    .photo-box {
      width: 25mm;
      height: 33mm;
      border-radius: 6px;
      overflow: hidden;
      border: 1.5px solid #e9d5ff;
      background: #000;
      flex-shrink: 0;
    }
    .photo-box img { width: 100%; height: 100%; object-fit: cover; }
    .details { flex: 1; text-align: left; font-size: 6pt; line-height: 1.3; }
    .teacher-name { font-size: 8pt; font-weight: 800; color: #fff; margin-bottom: 2px; line-height: 1.1; }
    .teacher-nip { font-size: 6.5pt; color: #c084fc; font-family: monospace; font-weight: bold; margin-bottom: 4px; }
    .field-row { display: flex; margin-bottom: 1.5px; }
    .field-label { width: 55px; color: #cbd5e1; font-weight: 600; }
    .field-val { color: #f8fafc; font-weight: 700; flex: 1; }
    .card-footer {
      background: rgba(0,0,0,0.3);
      padding: 3px 8px;
      display: flex;
      justify-content: space-between;
      align-items: center;
      border-top: 1px solid rgba(255,255,255,0.1);
      font-size: 5.5pt;
    }
    .barcode-sim { font-family: monospace; font-size: 10pt; letter-spacing: 2px; }
    .btn-print {
      background: #7c3aed; color: #fff; font-size: 11pt; font-weight: bold; padding: 10px 24px;
      border: none; border-radius: 8px; cursor: pointer; margin-bottom: 15px;
    }
    @media print {
      .btn-print { display: none !important; }
      body { background: #fff; padding: 0; }
      .card-sheet { gap: 15mm; margin: 0; }
      .id-card { box-shadow: none; border: 1px solid #9333ea; -webkit-print-color-adjust: exact; print-color-adjust: exact; }
    }
  </style>
</head>
<body>
  <button class="btn-print" onclick="window.print()">🖨️ Cetak Kartu Tanda Anggota GTK (CR80 PDF)</button>
  <div class="card-sheet">
    <!-- Tampak Depan -->
    <div class="id-card">
      <div class="card-header">
        <img src="/school_assets/logo_smk_hd.png" alt="Logo" onerror="this.src='/school_assets/logo_smk.png'">
        <div class="header-text">
          <h3>SMKS DHARMA WANITA KROMENGAN</h3>
          <p>KARTU TANDA ANGGOTA GTK &bull; NIK: ${safeNik}</p>
        </div>
      </div>
      <div class="card-body">
        <div class="photo-box">
          <img src="${safeFoto}" alt="${safeNama}" onerror="this.src='https://images.unsplash.com/photo-1560250097-0b93528c311a?w=200'">
        </div>
        <div class="details">
          <div class="teacher-name">${safeNama}</div>
          <div class="teacher-nip">NIP. ${safeNip}</div>
          <div class="field-row"><div class="field-label">Jabatan:</div><div class="field-val">${safeJabatan}</div></div>
          <div class="field-row"><div class="field-label">Mengampu:</div><div class="field-val">${safeMapel}</div></div>
          <div class="field-row"><div class="field-label">Status:</div><div class="field-val">${safeStatus} ${cardData.sertifikasi ? '(Sertifikasi)' : ''}</div></div>
          <div class="field-row"><div class="field-label">Akun Login:</div><div class="field-val">${safeEmail}</div></div>
        </div>
      </div>
      <div class="card-footer">
        <span class="barcode-sim">|||| ||||| || |||| |||</span>
        <span style="font-weight: bold; color: #facc15;">VALID GTK 2026/2027</span>
      </div>
    </div>

    <!-- Tampak Belakang -->
    <div class="id-card" style="background: linear-gradient(135deg, #0f172a 0%, #1e1b4b 100%);">
      <div class="card-header">
        <div class="header-text" style="width: 100%; text-align: center;">
          <h3 style="font-size: 7pt; color: #facc15;">KETENTUAN PENGGUNAAN KTA GTK</h3>
        </div>
      </div>
      <div class="card-body" style="flex-direction: column; justify-content: center; font-size: 5.5pt; color: #cbd5e1; text-align: left; padding: 10px 14px;">
        <ol style="padding-left: 12px; line-height: 1.4;">
          <li>Kartu ini adalah identitas resmi Pendidik & Tenaga Kependidikan SMKS Dharma Wanita Kromengan.</li>
          <li>Digunakan untuk presensi tap RFID gerbang, akses lab & bengkel, serta transaksi SAS Pay.</li>
          <li>Kartu tidak dapat dipindahtangankan kepada pihak lain.</li>
          <li>Jika menemukan kartu ini, harap mengembalikan ke Bagian Tata Usaha SMKS Dharma Wanita Kromengan.</li>
        </ol>
        <div style="margin-top: 8px; display: flex; justify-content: space-between; align-items: flex-end; width: 100%;">
          <div style="font-family: monospace; font-size: 6pt; color: #94a3b8;">
            ID KTA: GTK-${safeNip}<br>
            NPSN: 20517748
          </div>
          <div style="text-align: center; font-size: 5pt; color: #fff;">
            Kepala Sekolah,<br>
            <div style="height: 18px;"></div>
            <strong>Drs. H. Mulyono, M.Pd.</strong>
          </div>
        </div>
      </div>
    </div>
  </div>
  ${autoPrint ? '<script>window.onload = function() { setTimeout(function() { window.print(); }, 400); };</script>' : ''}
</body>
</html>`;

      return new NextResponse(html, { headers: { 'Content-Type': 'text/html; charset=utf-8' } });
    }

    // Default: Kartu Pelajar Siswa (terisolasi per tenant)
    try {
      if (id || nis) {
        cardData = await prisma.siswa.findFirst({
          where: {
            ...(tenantId ? { tenantId } : {}),
            OR: [
              ...(id ? [{ id }] : []),
              ...(nis ? [{ nis }] : []),
            ],
          },
          include: { rombel: true, user: true },
        });
      }
    } catch (_) {}

    if (!cardData) {
      cardData = {
        namaLengkap: 'Ahmad Faiz Pratama',
        nis: nis || '20241001',
        nisn: '0071234567',
        jenisKelamin: 'L',
        tempatLahir: 'Malang',
        tanggalLahir: new Date('2008-05-12'),
        alamat: 'Kromengan, Kab. Malang',
        rombel: { nama: 'XI TSM 1' },
        foto: 'https://images.unsplash.com/photo-1539571696357-5a69c17a67c6?w=400&auto=format&fit=crop&q=80',
      };
    } else {
      cardData = {
        ...cardData,
        foto: cardData.foto || cardData.user?.avatar || 'https://images.unsplash.com/photo-1539571696357-5a69c17a67c6?w=400&auto=format&fit=crop&q=80',
      };
    }

    const tglLahirStr = cardData.tanggalLahir
      ? new Date(cardData.tanggalLahir).toLocaleDateString('id-ID', { day: 'numeric', month: 'short', year: 'numeric' })
      : '-';

    let cardBgFront = '/templates/Template_Desain_ID_Card_CR80_Depan.png';
    let cardBgBack = '/templates/Template_Desain_ID_Card_CR80_Belakang.png';
    try {
      const cfg = await prisma.tenantConfig.findFirst({
        where: { key: 'PROFILE_SEKOLAH_CONFIG', ...(tenantId ? { tenantId } : {}) },
      });
      if (cfg?.value) {
        const parsed = JSON.parse(cfg.value);
        if (parsed.cardBackgroundFront) cardBgFront = sanitizeUrl(parsed.cardBackgroundFront, cardBgFront);
        if (parsed.cardBackgroundBack) cardBgBack = sanitizeUrl(parsed.cardBackgroundBack, cardBgBack);
      }
    } catch (_) {}

    const safeStudentNama = escapeHtml(cardData.namaLengkap);
    const safeStudentNis = escapeHtml(cardData.nis);
    const safeStudentNisn = escapeHtml(cardData.nisn || '-');
    const safeStudentRombel = escapeHtml(cardData.rombel?.nama || 'X TSM 1');
    const safeStudentTtl = `${escapeHtml(cardData.tempatLahir || 'Malang')}, ${escapeHtml(tglLahirStr)}`;
    const safeStudentAlamat = escapeHtml(cardData.alamat || 'Kromengan, Kab. Malang');
    const safeStudentFoto = sanitizeUrl(cardData.foto, 'https://images.unsplash.com/photo-1539571696357-5a69c17a67c6?w=200');

    const html = `<!DOCTYPE html>
<html lang="id">
<head>
  <meta charset="UTF-8">
  <title>Kartu Pelajar - ${safeStudentNama}</title>
  <style>
    @page { size: A4 portrait; margin: 15mm; }
    * { box-sizing: border-box; margin: 0; padding: 0; }
    body { font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; background: #f8fafc; padding: 20px; text-align: center; }
    .card-sheet { display: flex; flex-wrap: wrap; justify-content: center; gap: 24px; margin: 20px auto; max-width: 800px; }
    .id-card {
      width: 85.6mm;
      height: 54mm;
      border-radius: 12px;
      overflow: hidden;
      box-shadow: 0 8px 16px rgba(0,0,0,0.15);
      position: relative;
      background: url('${cardBgFront}') center/cover no-repeat, linear-gradient(135deg, #064e3b 0%, #065f46 50%, #047857 100%);
      color: #fff;
      display: flex;
      flex-direction: column;
      border: 1.5px solid #34d399;
      page-break-inside: avoid;
    }
    .card-header {
      background: rgba(255,255,255,0.08);
      border-bottom: 1px solid rgba(255,255,255,0.15);
      padding: 5px 8px;
      display: flex;
      align-items: center;
      gap: 8px;
    }
    .card-header img { width: 28px; height: 28px; object-fit: contain; }
    .header-text { text-align: left; }
    .header-text h3 { font-size: 7.5pt; font-weight: 800; letter-spacing: 0.3px; color: #fff; line-height: 1.1; }
    .header-text p { font-size: 5.5pt; color: #6ee7b7; font-weight: 700; letter-spacing: 0.5px; }
    .card-body {
      display: flex;
      padding: 6px 8px;
      gap: 10px;
      flex: 1;
      align-items: center;
    }
    .photo-box {
      width: 25mm;
      height: 33mm;
      border-radius: 6px;
      overflow: hidden;
      border: 1.5px solid #a7f3d0;
      background: #000;
      flex-shrink: 0;
    }
    .photo-box img { width: 100%; height: 100%; object-fit: cover; }
    .details { flex: 1; text-align: left; font-size: 6pt; line-height: 1.35; }
    .student-name { font-size: 8pt; font-weight: 800; color: #fff; margin-bottom: 2px; line-height: 1.1; }
    .student-nis { font-size: 6.5pt; color: #facc15; font-family: monospace; font-weight: bold; margin-bottom: 4px; }
    .field-row { display: flex; margin-bottom: 1.5px; }
    .field-label { width: 55px; color: #cbd5e1; font-weight: 600; }
    .field-val { color: #f8fafc; font-weight: 700; flex: 1; }
    .card-footer {
      background: rgba(0,0,0,0.3);
      padding: 3px 8px;
      display: flex;
      justify-content: space-between;
      align-items: center;
      border-top: 1px solid rgba(255,255,255,0.1);
      font-size: 5.5pt;
    }
    .barcode-sim { font-family: monospace; font-size: 10pt; letter-spacing: 2px; }
    .btn-print {
      background: #059669; color: #fff; font-size: 11pt; font-weight: bold; padding: 10px 24px;
      border: none; border-radius: 8px; cursor: pointer; margin-bottom: 15px;
    }
    @media print {
      .btn-print { display: none !important; }
      body { background: #fff; padding: 0; }
      .card-sheet { gap: 15mm; margin: 0; }
      .id-card { box-shadow: none; border: 1px solid #10b981; -webkit-print-color-adjust: exact; print-color-adjust: exact; }
    }
  </style>
</head>
<body>
  <button class="btn-print" onclick="window.print()">🖨️ Cetak Kartu Pelajar Siswa (CR80 PDF)</button>
  <div class="card-sheet">
    <!-- Tampak Depan -->
    <div class="id-card">
      <div class="card-header">
        <img src="/school_assets/logo_smk_hd.png" alt="Logo" onerror="this.src='/school_assets/logo_smk.png'">
        <div class="header-text">
          <h3>SMKS DHARMA WANITA KROMENGAN</h3>
          <p>KARTU IDENTITAS SISWA &bull; RFID SAS PAY</p>
        </div>
      </div>
      <div class="card-body">
        <div class="photo-box">
          <img src="${safeStudentFoto}" alt="${safeStudentNama}" onerror="this.src='https://images.unsplash.com/photo-1539571696357-5a69c17a67c6?w=200'">
        </div>
        <div class="details">
          <div class="student-name">${safeStudentNama}</div>
          <div class="student-nis">NIS: ${safeStudentNis} &bull; NISN: ${safeStudentNisn}</div>
          <div class="field-row"><div class="field-label">Kelas / Rombel:</div><div class="field-val">${safeStudentRombel}</div></div>
          <div class="field-row"><div class="field-label">TTL:</div><div class="field-val">${safeStudentTtl}</div></div>
          <div class="field-row"><div class="field-label">Alamat:</div><div class="field-val">${safeStudentAlamat}</div></div>
          <div class="field-row"><div class="field-label">Berlaku s/d:</div><div class="field-val">Juli 2027 (Kelulusan)</div></div>
        </div>
      </div>
      <div class="card-footer">
        <span class="barcode-sim">||||| ||| |||||| | |||</span>
        <span style="font-weight: bold; color: #facc15;">STUDENT ID CARD</span>
      </div>
    </div>

    <!-- Tampak Belakang -->
    <div class="id-card" style="background: url('${cardBgBack}') center/cover no-repeat, linear-gradient(135deg, #022c22 0%, #064e3b 100%);">
      <div class="card-header">
        <div class="header-text" style="width: 100%; text-align: center;">
          <h3 style="font-size: 7pt; color: #34d399;">TATA TERTIB KEPEMILIKAN KARTU</h3>
        </div>
      </div>
      <div class="card-body" style="flex-direction: column; justify-content: center; font-size: 5.5pt; color: #cbd5e1; text-align: left; padding: 10px 14px;">
        <ol style="padding-left: 12px; line-height: 1.4;">
          <li>Kartu ini wajib dibawa setiap hari saat mengikuti kegiatan belajar mengajar.</li>
          <li>Digunakan untuk presensi RFID, peminjaman buku perpustakaan, dan transaksi kantin digital.</li>
          <li>Apabila kartu hilang atau rusak, segera lapor ke Bagian Kesiswaan SMKS Dharma Wanita.</li>
        </ol>
        <div style="margin-top: 8px; display: flex; justify-content: space-between; align-items: flex-end; width: 100%;">
          <div style="font-family: monospace; font-size: 6pt; color: #6ee7b7;">
            NPSN: 20517748<br>
            KABUPATEN MALANG
          </div>
          <div style="text-align: center; font-size: 5pt; color: #fff;">
            Kepala Sekolah,<br>
            <div style="height: 18px;"></div>
            <strong>Drs. H. Mulyono, M.Pd.</strong>
          </div>
        </div>
      </div>
    </div>
  </div>
  ${autoPrint ? '<script>window.onload = function() { setTimeout(function() { window.print(); }, 400); };</script>' : ''}
</body>
</html>`;

    return new NextResponse(html, { headers: { 'Content-Type': 'text/html; charset=utf-8' } });
  } catch (error) {
    return handleApiError(error);
  }
}

