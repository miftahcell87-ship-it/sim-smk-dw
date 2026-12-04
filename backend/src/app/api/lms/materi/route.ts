import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { Role } from '@prisma/client';

// GET /api/lms/materi
export async function GET(request: NextRequest) {
  try {
    const auth = authorize(request);
    const tenantId = auth.tenantId;

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const { searchParams } = new URL(request.url);
    const mapelId = searchParams.get('mapelId');

    const where: any = { tenantId };
    if (mapelId) where.mapelId = mapelId;

    // Jika siswa, hanya tampilkan materi yang isPublished = true
    if (auth.role === Role.SISWA) {
      where.isPublished = true;
    }

    const materiList = await prisma.lmsMateri.findMany({
      where,
      orderBy: [{ bab: 'asc' }, { urutan: 'asc' }],
      include: {
        mapel: true,
        progress: auth.role === Role.SISWA
          ? { where: { siswaId: auth.userId } }
          : false,
      },
    });

    return successResponse(materiList, 'Daftar materi pembelajaran berhasil diambil');

  } catch (error) {
    return handleApiError(error);
  }
}

// POST /api/lms/materi
export async function POST(request: NextRequest) {
  try {
    const auth = authorize(request, [
      Role.SUPER_ADMIN,
      Role.ADMIN_SEKOLAH,
      Role.WAKA_KURIKULUM,
      Role.GURU,
      Role.WALI_KELAS,
    ]);

    const tenantId = auth.tenantId;
    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const body = await request.json();
    const { mapelId, judul, bab, subBab, konten, fileUrl, tipeFile, isPublished = true } = body;

    if (!mapelId || !judul) {
      return errorResponse('mapelId dan judul materi wajib diisi', 400);
    }

    const materi = await prisma.lmsMateri.create({
      data: {
        tenantId,
        mapelId,
        judul: judul.trim(),
        bab: bab || null,
        subBab: subBab || null,
        konten: konten || null,
        fileUrl: fileUrl || null,
        tipeFile: tipeFile || 'PDF',
        isPublished,
      },
    });

    return successResponse(materi, 'Materi pembelajaran berhasil ditambahkan', 201);

  } catch (error) {
    return handleApiError(error);
  }
}
