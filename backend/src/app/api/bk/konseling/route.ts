import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { Role } from '@prisma/client';

// GET /api/bk/konseling
export async function GET(request: NextRequest) {
  try {
    const auth = authorize(request, [
      Role.SUPER_ADMIN,
      Role.ADMIN_SEKOLAH,
      Role.KOORDINATOR_BK,
      Role.GURU_BK,
      Role.KEPALA_SEKOLAH,
      Role.WALI_KELAS,
      Role.GURU,
    ]);

    const tenantId = auth.tenantId;
    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const { searchParams } = new URL(request.url);
    const siswaId = searchParams.get('siswaId');

    const where: any = { tenantId };
    if (siswaId) where.siswaId = siswaId;

    const sesiList = await prisma.bkKonseling.findMany({
      where,
      include: {
        siswa: {
          select: { id: true, namaLengkap: true, nis: true, rombel: { select: { nama: true } } },
        },
      },
      orderBy: { tanggal: 'desc' },
    });

    return successResponse(sesiList, 'Daftar sesi bimbingan konseling berhasil diambil');

  } catch (error) {
    return handleApiError(error);
  }
}

// POST /api/bk/konseling
export async function POST(request: NextRequest) {
  try {
    const auth = authorize(request, [
      Role.SUPER_ADMIN,
      Role.ADMIN_SEKOLAH,
      Role.KOORDINATOR_BK,
      Role.GURU_BK,
      Role.WALI_KELAS,
      Role.GURU,
    ]);

    const tenantId = auth.tenantId;
    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const body = await request.json();
    const { siswaId, jenis = 'INDIVIDUAL', bidang, masalah, tujuan, hasil, tindakLanjut } = body;

    if (!siswaId || !masalah) {
      return errorResponse('siswaId dan deskripsi masalah konseling wajib diisi', 400);
    }

    let targetSiswaId = siswaId;
    const foundSiswa = await prisma.siswa.findFirst({
      where: {
        tenantId,
        OR: [
          { id: siswaId },
          { nis: siswaId },
          { namaLengkap: { contains: siswaId, mode: 'insensitive' } },
        ],
      },
    });
    if (foundSiswa) {
      targetSiswaId = foundSiswa.id;
    }

    const konseling = await prisma.bkKonseling.create({
      data: {
        tenantId,
        siswaId: targetSiswaId,
        konselorId: auth.userId,
        jenis,
        bidang: bidang || 'Pribadi & Sosial',
        tanggal: new Date(),
        masalah: masalah.trim(),
        tujuan: tujuan || null,
        hasil: hasil || null,
        tindakLanjut: tindakLanjut || null,
        isRahasia: true,
      },
      include: {
        siswa: true,
      },
    });

    return successResponse(konseling, 'Sesi bimbingan konseling berhasil dicatat secara rahasia', 201);

  } catch (error) {
    return handleApiError(error);
  }
}
