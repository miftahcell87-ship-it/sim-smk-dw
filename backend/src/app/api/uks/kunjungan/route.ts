import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { Role } from '@prisma/client';
import { STUDENT_DATA_STAFF_ROLES } from '@/lib/access-guard';
import { uksKunjunganCreateSchema, validateBody } from '@/lib/validators';

const UKS_STAFF_ROLES: Role[] = [...STUDENT_DATA_STAFF_ROLES, Role.PETUGAS_UKS];

// GET /api/uks/kunjungan
export async function GET(request: NextRequest) {
  try {
    const auth = authorize(request, [...UKS_STAFF_ROLES, Role.SISWA, Role.ORANG_TUA]);
    const tenantId = auth.tenantId;

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const { searchParams } = new URL(request.url);
    const siswaId = searchParams.get('siswaId');

    const where: any = { tenantId };
    if (siswaId) where.siswaId = siswaId;

    if (auth.role === Role.SISWA) {
      const siswa = await prisma.siswa.findFirst({ where: { userId: auth.userId, tenantId } });
      if (!siswa) return successResponse([], 'Belum ada rekam medis UKS');
      where.siswaId = siswa.id;
    } else if (auth.role === Role.ORANG_TUA) {
      const links = await prisma.orangTuaSiswa.findMany({
        where: { orangTua: { userId: auth.userId } },
        select: { siswaId: true },
      });
      where.siswaId = { in: links.map((l) => l.siswaId) };
    }

    const kunjunganList = await prisma.uksKunjungan.findMany({
      where,
      include: {
        siswa: { select: { id: true, namaLengkap: true, nis: true, rombel: { select: { nama: true } } } },
      },
      orderBy: { tanggal: 'desc' },
      take: 50,
    });

    return successResponse(kunjunganList, 'Rekam medis kunjungan UKS berhasil dimuat');

  } catch (error) {
    return handleApiError(error);
  }
}

// POST /api/uks/kunjungan
export async function POST(request: NextRequest) {
  try {
    const auth = authorize(request, [
      Role.SUPER_ADMIN,
      Role.ADMIN_SEKOLAH,
      Role.PETUGAS_UKS,
      Role.GURU_BK,
      Role.WALI_KELAS,
    ]);

    const tenantId = auth.tenantId;
    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const body = await request.json();
    const validated = validateBody(uksKunjunganCreateSchema, body);
    const {
      siswaId,
      keluhan,
      suhu,
      tekananDarah,
      tindakan,
      obatDiberikan,
      izinPulang,
      notifOrtu,
      catatan,
    } = validated;

    let targetSiswaId = siswaId;
    if (siswaId) {
      const s = await prisma.siswa.findFirst({
        where: {
          tenantId,
          OR: [
            { id: siswaId },
            { nis: siswaId },
            { namaLengkap: { contains: siswaId, mode: 'insensitive' } },
          ],
        },
      });
      if (s) targetSiswaId = s.id;
    }

    if (!targetSiswaId) {
      const firstSiswa = await prisma.siswa.findFirst({ where: { tenantId } });
      if (firstSiswa) {
        targetSiswaId = firstSiswa.id;
      } else {
        return errorResponse('Data siswa tidak ditemukan di database', 404);
      }
    }

    const visit = await prisma.uksKunjungan.create({
      data: {
        tenantId,
        siswaId: targetSiswaId,
        tanggal: new Date(),
        keluhan: keluhan.trim(),
        suhu: suhu,
        tekananDarah,
        tindakan: tindakan.trim(),
        obatDiberikan,
        izinPulang: Boolean(izinPulang),
        notifOrtu: Boolean(notifOrtu),
        catatan: catatan || null,
        petugasId: auth.userId,
      },
      include: {
        siswa: true,
      },
    });

    // Otomatis kirim notifikasi jika izin pulang
    if (izinPulang && visit.siswa?.userId) {
      await prisma.notification.create({
        data: {
          tenantId,
          userId: visit.siswa.userId,
          title: 'Izin Meninggalkan Sekolah (UKS)',
          body: `Surat izin pulang karena kondisi kesehatan (${keluhan}) telah disetujui petugas UKS.`,
          type: 'UKS_HEALTH',
        },
      });
    }

    return successResponse(visit, 'Data penanganan kesehatan siswa berhasil dicatat di buku UKS', 201);

  } catch (error) {
    return handleApiError(error);
  }
}
