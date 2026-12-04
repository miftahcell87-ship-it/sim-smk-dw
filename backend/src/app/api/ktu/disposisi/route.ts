import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { Role } from '@prisma/client';

// GET /api/ktu/disposisi
export async function GET(request: NextRequest) {
  try {
    const auth = authorize(request, [
      Role.SUPER_ADMIN,
      Role.ADMIN_SEKOLAH,
      Role.KEPALA_SEKOLAH,
      Role.WAKA_KURIKULUM,
      Role.WAKA_KESISWAAN,
      Role.WAKA_HUMAS,
      Role.WAKA_SARPRAS,
      Role.KTU,
      Role.BENDAHARA,
      Role.OPERATOR,
      Role.STAF_TU,
      Role.KAPROG_TSM,
      Role.KAPROG_TKJ,
      Role.GURU,
      Role.WALI_KELAS,
    ]);
    const tenantId = auth.tenantId;

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const { searchParams } = new URL(request.url);
    const suratId = searchParams.get('suratId');

    const where: any = {
      surat: { tenantId },
    };
    if (suratId) where.suratId = suratId;

    const disposisiList = await prisma.disposisi.findMany({
      where,
      include: {
        surat: true,
      },
      orderBy: { id: 'desc' },
    });

    return successResponse(disposisiList, 'Daftar lembar disposisi pimpinan berhasil diambil');

  } catch (error) {
    return handleApiError(error);
  }
}

// POST /api/ktu/disposisi
export async function POST(request: NextRequest) {
  try {
    const auth = authorize(request, [
      Role.SUPER_ADMIN,
      Role.ADMIN_SEKOLAH,
      Role.KEPALA_SEKOLAH,
      Role.KTU,
    ]);

    const tenantId = auth.tenantId;
    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const body = await request.json();
    const { suratId, kepada, instruksi, catatan, batasWaktu } = body;

    if (!suratId || !kepada || !instruksi) {
      return errorResponse('suratId, penerima (kepada), dan instruksi pimpinan wajib diisi', 400);
    }

    const disposisi = await prisma.disposisi.create({
      data: {
        suratId,
        dari: auth.nama,
        kepada: kepada.trim(),
        instruksi: instruksi.trim(),
        catatan: catatan || null,
        batasWaktu: batasWaktu ? new Date(batasWaktu) : null,
        status: 'MENUNGGU_TINDAK_LANJUT',
      },
      include: {
        surat: true,
      },
    });

    return successResponse(disposisi, 'Lembar disposisi pimpinan berhasil diterbitkan', 201);

  } catch (error) {
    return handleApiError(error);
  }
}
