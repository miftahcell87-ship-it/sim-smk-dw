import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { escapeHtml } from '@/lib/html-escape';
import { canAccessStudentRecord, STUDENT_DATA_STAFF_ROLES } from '@/lib/access-guard';
import { Role } from '@prisma/client';

// POST /api/surat/generate
export async function POST(request: NextRequest) {
  try {
    const auth = authorize(request);
    const tenantId = auth.tenantId;

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const body = await request.json();
    const { templateId, siswaId, gtkId, keperluan, nomorSurat } = body;

    const tenant = await prisma.tenant.findUnique({
      where: { id: tenantId },
    });

    if (!tenant) {
      return errorResponse('Data sekolah tidak ditemukan', 404);
    }

    let targetSiswa: any = null;
    let targetGtk: any = null;

    if (siswaId) {
      targetSiswa = await prisma.siswa.findFirst({
        where: { id: siswaId, tenantId },
        include: { rombel: true },
      });
      if (!targetSiswa) {
        return errorResponse('Data siswa tidak ditemukan di sekolah ini', 404);
      }
      const allowed = await canAccessStudentRecord(auth, targetSiswa);
      if (!allowed) {
        return errorResponse('Anda tidak memiliki izin menerbitkan surat untuk siswa ini', 403);
      }
    } else if (auth.role === Role.SISWA) {
      targetSiswa = await prisma.siswa.findFirst({
        where: { userId: auth.userId, tenantId },
        include: { rombel: true },
      });
    }

    if (gtkId) {
      if (!STUDENT_DATA_STAFF_ROLES.includes(auth.role)) {
        return errorResponse('Hanya staf/GTK berwenang yang dapat menerbitkan surat GTK', 403);
      }
      targetGtk = await prisma.gtk.findFirst({ where: { id: gtkId, tenantId } });
      if (!targetGtk) {
        return errorResponse('Data GTK tidak ditemukan di sekolah ini', 404);
      }
    }

    const autoNomor = String(
      nomorSurat || `${Math.floor(100 + Math.random() * 900)}/${tenant.kode}/${new Date().getFullYear()}`
    );
    const tanggalSurat = new Date().toLocaleDateString('id-ID', {
      timeZone: 'Asia/Jakarta',
      day: 'numeric',
      month: 'long',
      year: 'numeric',
    });

    const eNamaSekolah = escapeHtml(tenant.nama);
    const eAlamat = escapeHtml(tenant.alamat ?? 'Jl. Pendidikan Kejuruan Terpadu');
    const eTelepon = escapeHtml(tenant.telepon ?? '-');
    const eNpsn = escapeHtml(tenant.npsn ?? '-');
    const eKota = escapeHtml(tenant.kota ?? 'Kab. Malang');
    const eNomor = escapeHtml(autoNomor);
    const eTanggal = escapeHtml(tanggalSurat);
    const eSubjekNama = escapeHtml(targetSiswa?.namaLengkap ?? targetGtk?.namaLengkap ?? auth.nama);
    const eNomorInduk = escapeHtml(targetSiswa?.nis ?? targetGtk?.nip ?? '-');
    const eKelasJabatan = escapeHtml(targetSiswa?.rombel?.nama ?? targetGtk?.jabatan ?? 'Siswa Reguler');
    const eKeperluan = escapeHtml(keperluan || 'Keperluan administrasi resmi');

    // Generator Dokumen HTML Siap Cetak (XSS-hardened)
    const generatedHtml = `
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8">
  <title>Surat Resmi - ${eNamaSekolah}</title>
  <style>
    body { font-family: 'Times New Roman', serif; margin: 40px; color: #111; line-height: 1.6; }
    .header { text-align: center; border-bottom: 3px double #000; padding-bottom: 12px; margin-bottom: 25px; }
    .header h2 { margin: 0; font-size: 20px; text-transform: uppercase; letter-spacing: 1px; }
    .header h3 { margin: 2px 0; font-size: 16px; font-weight: normal; }
    .header p { margin: 0; font-size: 12px; color: #444; }
    .title { text-align: center; margin-bottom: 25px; }
    .title h4 { margin: 0; text-decoration: underline; font-size: 16px; text-transform: uppercase; }
    .title p { margin: 2px 0 0 0; font-size: 13px; }
    .content { font-size: 14px; text-align: justify; }
    table { width: 100%; border-collapse: collapse; margin: 15px 0; font-size: 14px; }
    td { padding: 4px 6px; }
    .footer { margin-top: 50px; float: right; width: 250px; text-align: center; font-size: 14px; }
    .signature-space { height: 70px; }
  </style>
</head>
<body>
  <div class="header">
    <h2>${eNamaSekolah}</h2>
    <h3>DINAS PENDIDIKAN PROVINSI</h3>
    <p>${eAlamat} • Telp: ${eTelepon} • NPSN: ${eNpsn}</p>
  </div>

  <div class="title">
    <h4>SURAT KETERANGAN RESMI</h4>
    <p>Nomor: ${eNomor}</p>
  </div>

  <div class="content">
    <p>Yang bertanda tangan di bawah ini, Kepala Sekolah ${eNamaSekolah}, dengan ini menerangkan bahwa:</p>
    <table>
      <tr><td width="25%">Nama Lengkap</td><td width="5%">:</td><td><strong>${eSubjekNama}</strong></td></tr>
      <tr><td>Nomor Induk (NIS/NIP)</td><td>:</td><td>${eNomorInduk}</td></tr>
      <tr><td>Kelas / Jabatan</td><td>:</td><td>${eKelasJabatan}</td></tr>
      <tr><td>Sekolah Asal</td><td>:</td><td>${eNamaSekolah}</td></tr>
    </table>
    <p>Adalah benar siswa / staf aktif di institusi kami pada Tahun Ajaran berjalan dan senantiasa menaati seluruh tata tertib sekolah.</p>
    <p>Surat keterangan ini diterbitkan untuk dipergunakan sebagaimana mestinya: <em>${eKeperluan}</em>.</p>
  </div>

  <div class="footer">
    <p>${eKota}, ${eTanggal}<br>Kepala Sekolah,</p>
    <div class="signature-space"></div>
    <p><strong>Kepala Sekolah ${eNamaSekolah}</strong></p>
  </div>
</body>
</html>
    `;

    return successResponse({
      nomorSurat: autoNomor,
      tanggalSurat,
      templateId,
      html: generatedHtml.trim(),
    }, 'Surat resmi berhasil di-generate secara otomatis');

  } catch (error) {
    return handleApiError(error);
  }
}
