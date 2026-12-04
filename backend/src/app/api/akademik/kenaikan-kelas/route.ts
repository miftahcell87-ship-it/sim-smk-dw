import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { Role } from '@prisma/client';

const ALLOWED_ROLES = [
  Role.SUPER_ADMIN,
  Role.ADMIN_SEKOLAH,
  Role.KEPALA_SEKOLAH,
  Role.WAKA_KURIKULUM,
  Role.WAKA_KESISWAAN,
  Role.OPERATOR,
];

/**
 * GET: Ambil ringkasan rombel dan status kesiapan kenaikan kelas
 */
export async function GET(request: NextRequest) {
  try {
    const auth = authorize(request, ALLOWED_ROLES);
    let tenantId = auth.tenantId || '';
    if (!tenantId && auth.role === Role.SUPER_ADMIN) {
      const defTenant = await prisma.tenant.findFirst({
        where: { OR: [{ kode: 'SMK-DW-KROMENGAN' }, { kode: 'SMK-SAS-1' }] },
      });
      tenantId = defTenant?.id || '';
    }

    if (!tenantId) {
      return errorResponse('Tenant ID tidak valid', 400);
    }

    const rombels = await prisma.rombel.findMany({
      where: { tenantId },
      include: {
        programKeahlian: true,
        tahunAjaran: true,
        _count: {
          select: { siswa: { where: { statusSiswa: 'AKTIF', isActive: true } } },
        },
      },
      orderBy: [{ tingkat: 'asc' }, { nama: 'asc' }],
    });

    return successResponse({
      totalRombel: rombels.length,
      rombels: rombels.map((r) => ({
        id: r.id,
        nama: r.nama,
        tingkat: r.tingkat,
        jurusan: r.programKeahlian?.nama || '-',
        tahunAjaran: r.tahunAjaran.nama,
        semester: r.tahunAjaran.semester,
        jumlahSiswaAktif: r._count.siswa,
      })),
    }, 'Data status kenaikan kelas berhasil dimuat');
  } catch (error) {
    return handleApiError(error);
  }
}

/**
 * POST: Proses Kenaikan Kelas / Mutasi Rombel Massal
 */
export async function POST(request: NextRequest) {
  try {
    const auth = authorize(request, ALLOWED_ROLES);
    let tenantId = auth.tenantId || '';
    if (!tenantId && auth.role === Role.SUPER_ADMIN) {
      const defTenant = await prisma.tenant.findFirst({
        where: { OR: [{ kode: 'SMK-DW-KROMENGAN' }, { kode: 'SMK-SAS-1' }] },
      });
      tenantId = defTenant?.id || '';
    }

    if (!tenantId) {
      return errorResponse('Tenant ID tidak valid', 400);
    }

    const body = await request.json();
    const { sourceRombelId, targetRombelId, siswaIds, catatan } = body;

    if (!sourceRombelId || !targetRombelId) {
      return errorResponse('sourceRombelId dan targetRombelId wajib diisi', 400);
    }

    if (sourceRombelId === targetRombelId) {
      return errorResponse('Rombel tujuan tidak boleh sama dengan rombel asal', 400);
    }

    // Verifikasi kedua rombel milik tenant yang sama
    const [sourceRombel, targetRombel] = await Promise.all([
      prisma.rombel.findFirst({ where: { id: sourceRombelId, tenantId } }),
      prisma.rombel.findFirst({ where: { id: targetRombelId, tenantId }, include: { programKeahlian: true } }),
    ]);

    if (!sourceRombel) {
      return errorResponse('Rombel asal tidak ditemukan di sekolah ini', 404);
    }
    if (!targetRombel) {
      return errorResponse('Rombel tujuan tidak ditemukan di sekolah ini', 404);
    }

    // Tentukan siswa yang akan dipindahkan
    const whereSiswa: any = {
      tenantId,
      rombelId: sourceRombelId,
      statusSiswa: 'AKTIF',
    };

    if (Array.isArray(siswaIds) && siswaIds.length > 0) {
      whereSiswa.id = { in: siswaIds };
    }

    const targetSiswaList = await prisma.siswa.findMany({
      where: whereSiswa,
      select: { id: true, namaLengkap: true, nis: true },
    });

    if (targetSiswaList.length === 0) {
      return errorResponse('Tidak ada siswa aktif yang ditemukan pada rombel asal untuk dipindahkan', 400);
    }

    const movingIds = targetSiswaList.map((s) => s.id);

    // Eksekusi pemindahan siswa secara atomic
    await prisma.$transaction(async (tx) => {
      await tx.siswa.updateMany({
        where: { id: { in: movingIds } },
        data: {
          rombelId: targetRombelId,
          ...(targetRombel.programKeahlianId ? { programKeahlianId: targetRombel.programKeahlianId } : {}),
        },
      });

      // Catat log activity
      await tx.logActivity.create({
        data: {
          tenantId,
          userId: auth.userId,
          action: 'KENAIKAN_KELAS',
          module: 'AKADEMIK',
          detail: `Kenaikan kelas massal: ${targetSiswaList.length} siswa dari "${sourceRombel.nama}" ke "${targetRombel.nama}". Catatan: ${catatan || 'Kenaikan Tahun Ajaran'}`,
          ipAddress: request.headers.get('x-forwarded-for') || 'unknown',
        },
      });
    });

    return successResponse({
      dipindahkan: targetSiswaList.length,
      rombelAsal: sourceRombel.nama,
      rombelTujuan: targetRombel.nama,
      daftarSiswa: targetSiswaList,
    }, `Berhasil menaikkan/memindahkan ${targetSiswaList.length} siswa ke rombel ${targetRombel.nama}`, 200);
  } catch (error) {
    return handleApiError(error);
  }
}

