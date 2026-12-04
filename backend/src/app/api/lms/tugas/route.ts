import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { Role } from '@prisma/client';

// GET /api/lms/tugas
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

    const tugasList = await prisma.lmsTugas.findMany({
      where,
      orderBy: { deadline: 'asc' },
      include: {
        mapel: true,
        submissions: auth.role === Role.SISWA
          ? { where: { siswaId: auth.userId } }
          : true,
      },
    });

    if (auth.role !== Role.SISWA) {
      const allSiswaIds = Array.from(
        new Set(
          tugasList.flatMap((t: any) => t.submissions?.map((s: any) => s.siswaId) || [])
        )
      );
      if (allSiswaIds.length > 0) {
        const siswaRecords = await prisma.siswa.findMany({
          where: {
            OR: [
              { userId: { in: allSiswaIds as string[] } },
              { id: { in: allSiswaIds as string[] } },
            ],
          },
          include: { rombel: true },
        });
        const siswaMap = new Map();
        siswaRecords.forEach((s: any) => {
          siswaMap.set(s.userId, s);
          siswaMap.set(s.id, s);
        });

        tugasList.forEach((t: any) => {
          if (t.submissions) {
            t.submissions.forEach((sub: any) => {
              const sInfo = siswaMap.get(sub.siswaId);
              if (sInfo) {
                sub.siswa = {
                  nama: sInfo.namaLengkap,
                  nis: sInfo.nis,
                  rombel: sInfo.rombel?.nama || 'Kelas TBSM/TKJ',
                };
              }
            });
          }
        });
      }
    }

    return successResponse(tugasList, 'Daftar tugas LMS berhasil diambil');

  } catch (error) {
    return handleApiError(error);
  }
}

// POST /api/lms/tugas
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
    const { mapelId, judul, deskripsi, fileUrl, deadline, nilaiMax = 100 } = body;

    if (!mapelId || !judul) {
      return errorResponse('mapelId dan judul tugas wajib diisi', 400);
    }

    const tugas = await prisma.lmsTugas.create({
      data: {
        tenantId,
        mapelId,
        judul: judul.trim(),
        deskripsi: deskripsi || null,
        fileUrl: fileUrl || null,
        deadline: deadline ? new Date(deadline) : null,
        nilaiMax: parseFloat(nilaiMax.toString()),
      },
    });

    return successResponse(tugas, 'Penugasan baru berhasil diterbitkan', 201);

  } catch (error) {
    return handleApiError(error);
  }
}
