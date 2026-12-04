import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { Role } from '@prisma/client';

export async function POST(
  request: NextRequest,
  { params }: { params: Promise<{ id: string }> }
) {
  try {
    const auth = authorize(request, [
      Role.SUPER_ADMIN,
      Role.ADMIN_SEKOLAH,
      Role.KEPALA_SEKOLAH,
      Role.WAKA_KURIKULUM,
      Role.WAKA_KESISWAAN,
      Role.WAKA_SARPRAS,
      Role.WAKA_HUMAS,
      Role.KAPROG_TSM,
      Role.KAPROG_TKJ,
      Role.WALI_KELAS,
      Role.GURU,
      Role.GURU_BK,
      Role.KOORDINATOR_BK,
      Role.KEPALA_BENGKEL,
      Role.KEPALA_LAB_KOMPUTER,
      Role.KEPALA_LAB_IPAS,
      Role.TEKNISI_LABORAN,
      Role.KTU,
      Role.STAF_TU,
      Role.BENDAHARA,
    ]);

    const resolvedParams = await params;
    const { id } = resolvedParams;

    let tenantId = auth.tenantId;
    if (!tenantId) {
      const defaultTenant = await prisma.tenant.findFirst();
      tenantId = defaultTenant?.id || null;
    }

    const task = await prisma.tugasTambahan.findFirst({
      where: { id, tenantId: tenantId || undefined },
    });

    if (!task) {
      return errorResponse('Tugas tambahan tidak ditemukan', 404);
    }

    const body = await request.json();
    const { laporanHasil, buktiFisikUrl, buktiFisikType, buktiFisikVideoLink, namaFileBukti } = body;

    // 1. Validasi Laporan Hasil Wajib
    if (!laporanHasil || String(laporanHasil).trim().length < 10) {
      return errorResponse(
        'Laporan hasil pelaksanaan wajib diisi dengan narasi rincian pengerjaan tugas (minimal 10 karakter).',
        400
      );
    }

    // 2. Validasi Bukti Fisik Wajib (Foto, Berkas Dokumen, atau Link Video)
    const hasPhotoOrDoc = buktiFisikUrl && String(buktiFisikUrl).trim().length > 0;
    const hasVideo = buktiFisikVideoLink && String(buktiFisikVideoLink).trim().length > 0;

    if (!hasPhotoOrDoc && !hasVideo) {
      return errorResponse(
        'Sesuai ketentuan pimpinan, setiap penyelesaian tugas WAJIB menyertakan bukti fisik: berupa foto dokumentasi kegiatan, dokumen laporan/SK (PDF/Word), atau tautan video kegiatan.',
        400
      );
    }

    const updated = await prisma.tugasTambahan.update({
      where: { id: task.id },
      data: {
        status: 'MENUNGGU_VALIDASI',
        tanggalSelesai: new Date(),
        laporanHasil: String(laporanHasil).trim(),
        buktiFisikUrl: hasPhotoOrDoc ? String(buktiFisikUrl).trim() : null,
        buktiFisikType: buktiFisikType || (hasVideo ? 'VIDEO_LINK' : 'FOTO'),
        buktiFisikVideoLink: hasVideo ? String(buktiFisikVideoLink).trim() : null,
        namaFileBukti: namaFileBukti || (hasPhotoOrDoc ? 'bukti_pelaksanaan.jpg' : null),
      },
    });

    return successResponse(
      updated,
      `Tugas ke-${task.urutan} ("${task.judulTugas}") berhasil diserahkan dengan bukti fisik lengkap. Status kini MENUNGGU VALIDASI Kepala Sekolah.`
    );
  } catch (error) {
    return handleApiError(error);
  }
}
