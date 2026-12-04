import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { Role } from '@prisma/client';

// GET /api/alumni/lowongan
// Daftar lowongan kerja BKK (Bursa Kerja Khusus SMK)
export async function GET(request: NextRequest) {
  try {
    const auth = authorize(request);
    const tenantId = auth.tenantId;

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const { searchParams } = new URL(request.url);
    const search = searchParams.get('search');
    const lokasi = searchParams.get('lokasi');

    const whereClause: any = {
      tenantId,
      isActive: true,
    };

    if (search) {
      whereClause.OR = [
        { perusahaan: { contains: search, mode: 'insensitive' } },
        { posisi: { contains: search, mode: 'insensitive' } },
        { deskripsi: { contains: search, mode: 'insensitive' } },
      ];
    }

    if (lokasi) {
      whereClause.lokasi = { contains: lokasi, mode: 'insensitive' };
    }

    const lowongan = await prisma.alumniLowongan.findMany({
      where: whereClause,
      orderBy: { createdAt: 'desc' },
      take: 50,
    });

    return successResponse(lowongan, 'Daftar lowongan kerja BKK berhasil diambil');
  } catch (error) {
    return handleApiError(error);
  }
}

// POST /api/alumni/lowongan
// Publikasi lowongan kerja baru oleh BKK / Humas Hubin / Admin
export async function POST(request: NextRequest) {
  try {
    const auth = authorize(request, [
      Role.SUPER_ADMIN,
      Role.ADMIN_SEKOLAH,
      Role.KEPALA_SEKOLAH,
      Role.WAKA_HUMAS,
      Role.GURU,
    ]);

    const tenantId = auth.tenantId;
    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const body = await request.json();
    const {
      perusahaan,
      posisi,
      deskripsi,
      syarat,
      lokasi,
      gaji,
      kontakEmail,
      deadline,
    } = body;

    if (!perusahaan || !posisi) {
      return errorResponse('Nama perusahaan dan posisi lowongan kerja wajib diisi', 400);
    }

    const lowonganBaru = await prisma.alumniLowongan.create({
      data: {
        tenantId,
        dipostingOleh: auth.nama || auth.username,
        perusahaan: perusahaan.trim(),
        posisi: posisi.trim(),
        deskripsi: deskripsi || null,
        syarat: syarat || null,
        lokasi: lokasi || 'Malang Raya & Sekitarnya',
        gaji: gaji || null,
        kontakEmail: kontakEmail || null,
        deadline: deadline ? new Date(deadline) : null,
        isActive: true,
      },
    });

    return successResponse(lowonganBaru, 'Lowongan kerja BKK berhasil dipublikasikan', 201);
  } catch (error) {
    return handleApiError(error);
  }
}
