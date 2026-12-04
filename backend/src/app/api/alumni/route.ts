import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { z } from 'zod';

const tracerStudySchema = z.object({
  statusKarier: z.string().min(1),
  namaPerusahaan: z.string().optional(),
  posisi: z.string().optional(),
  namaKampus: z.string().optional(),
  programStudi: z.string().optional(),
  penghasilan: z.string().optional(),
  telepon: z.string().optional(),
});

// GET /api/alumni
export async function GET(request: NextRequest) {
  try {
    const auth = authorize(request);
    const tenantId = auth.tenantId;

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const [alumniList, lowonganList, tracerSurvey] = await Promise.all([
      prisma.alumni.findMany({
        where: { tenantId },
        include: {
          user: { select: { nama: true, email: true, username: true } },
          tracerStudy: { orderBy: { createdAt: 'desc' }, take: 1 },
        },
        orderBy: { tahunLulus: 'desc' },
        take: 30,
      }),
      prisma.alumniLowongan.findMany({
        where: { tenantId, isActive: true },
        orderBy: { createdAt: 'desc' },
        take: 10,
      }),
      prisma.alumniTracerStudy.findMany({
        where: { alumni: { tenantId } },
      }),
    ]);

    // Hitung statistik BMW (Bekerja, Melanjutkan Kuliah, Wirausaha)
    const bmwStats = {
      bekerja: alumniList.filter((a: any) => a.statusKarier === 'BEKERJA').length,
      kuliah: alumniList.filter((a: any) => a.statusKarier === 'MELANJUTKAN_KULIAH').length,
      wirausaha: alumniList.filter((a: any) => a.statusKarier === 'WIRAUSAHA').length,
      mencariKerja: alumniList.filter((a: any) => a.statusKarier === 'MENCARI_KERJA').length,
      totalAlumniTerdata: alumniList.length,
    };

    return successResponse({
      stats: bmwStats,
      alumni: alumniList,
      lowonganBkk: lowonganList,
      totalSurvey: tracerSurvey.length,
    }, 'Data alumni, tracer study BMW, dan bursa kerja khusus berhasil dimuat');
  } catch (error) {
    return handleApiError(error);
  }
}

// POST /api/alumni - Update tracer study oleh alumni
export async function POST(request: NextRequest) {
  try {
    const auth = authorize(request);
    const tenantId = auth.tenantId;

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const json = await request.json();
    const body = tracerStudySchema.parse(json);

    // Cari atau buat profil alumni
    let alumni = await prisma.alumni.findUnique({
      where: { userId: auth.userId },
    });

    if (!alumni) {
      alumni = await prisma.alumni.create({
        data: {
          tenantId,
          userId: auth.userId,
          tahunLulus: new Date().getFullYear(),
          statusKarier: body.statusKarier,
          namaPerusahaan: body.namaPerusahaan,
          posisi: body.posisi,
          namaKampus: body.namaKampus,
          programStudi: body.programStudi,
          penghasilan: body.penghasilan,
          telepon: body.telepon,
        },
      });
    } else {
      alumni = await prisma.alumni.update({
        where: { id: alumni.id },
        data: {
          statusKarier: body.statusKarier,
          namaPerusahaan: body.namaPerusahaan,
          posisi: body.posisi,
          namaKampus: body.namaKampus,
          programStudi: body.programStudi,
          penghasilan: body.penghasilan,
          telepon: body.telepon,
        },
      });
    }

    // Catat log tracer study periodik
    await prisma.alumniTracerStudy.create({
      data: {
        alumniId: alumni.id,
        tahunSurvey: new Date().getFullYear(),
        status: body.statusKarier,
        detail: JSON.stringify({
          perusahaan: body.namaPerusahaan,
          kampus: body.namaKampus,
          penghasilan: body.penghasilan,
        }),
      },
    });

    return successResponse(alumni, 'Survei tracer study alumni berhasil diperbarui', 201);
  } catch (error) {
    return handleApiError(error);
  }
}
