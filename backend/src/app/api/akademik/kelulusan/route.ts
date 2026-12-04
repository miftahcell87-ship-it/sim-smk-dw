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
 * GET: Ambil daftar siswa tingkat 12 yang memenuhi syarat kelulusan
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

    // Ambil rombel tingkat 12
    const rombelTingkat12 = await prisma.rombel.findMany({
      where: { tenantId, tingkat: 12 },
      select: { id: true, nama: true },
    });

    const rombelIds = rombelTingkat12.map((r) => r.id);

    const calonLulus = await prisma.siswa.findMany({
      where: {
        tenantId,
        rombelId: { in: rombelIds },
        statusSiswa: 'AKTIF',
      },
      include: {
        rombel: true,
        user: { select: { id: true, username: true, email: true, role: true } },
      },
      orderBy: { namaLengkap: 'asc' },
    });

    const totalAlumni = await prisma.alumni.count({
      where: { tenantId },
    });

    return successResponse({
      totalCalonLulus: calonLulus.length,
      totalAlumniTerdata: totalAlumni,
      rombelTingkat12,
      calonLulus: calonLulus.map((s) => ({
        id: s.id,
        nis: s.nis,
        nisn: s.nisn,
        nama: s.namaLengkap,
        rombel: s.rombel?.nama || '-',
        jurusan: s.rombel?.nama?.includes('TKJ') ? 'Teknik Komputer & Jaringan' : 'Teknik Sepeda Motor',
        email: s.user?.email || s.email,
        telepon: s.telepon,
      })),
    }, 'Daftar calon siswa lulus berhasil dimuat');
  } catch (error) {
    return handleApiError(error);
  }
}

/**
 * POST: Proses Kelulusan Massal Tingkat 12 & Otomatisasi Profil Alumni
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
    const { rombelId, siswaIds, tahunLulus } = body;

    const lulusTahun = parseInt(tahunLulus || new Date().getFullYear(), 10);

    const whereSiswa: any = {
      tenantId,
      statusSiswa: 'AKTIF',
    };

    if (Array.isArray(siswaIds) && siswaIds.length > 0) {
      whereSiswa.id = { in: siswaIds };
    } else if (rombelId) {
      whereSiswa.rombelId = rombelId;
    } else {
      // Default: semua siswa aktif di rombel tingkat 12
      const rombel12 = await prisma.rombel.findMany({
        where: { tenantId, tingkat: 12 },
        select: { id: true },
      });
      whereSiswa.rombelId = { in: rombel12.map((r) => r.id) };
    }

    const siswaToGraduate = await prisma.siswa.findMany({
      where: whereSiswa,
      include: {
        rombel: { include: { programKeahlian: true } },
        user: true,
      },
    });

    if (siswaToGraduate.length === 0) {
      return errorResponse('Tidak ada siswa aktif yang ditemukan untuk diproses kelulusannya', 400);
    }

    const result = await prisma.$transaction(async (tx) => {
      let createdAlumniCount = 0;

      for (const siswa of siswaToGraduate) {
        // 1. Update status siswa menjadi LULUS
        await tx.siswa.update({
          where: { id: siswa.id },
          data: {
            statusSiswa: 'LULUS',
            isActive: false,
          },
        });

        // 2. Jika user terikat, update role ke ALUMNI
        if (siswa.userId) {
          await tx.user.update({
            where: { id: siswa.userId },
            data: { role: Role.ALUMNI },
          });

          // 3. Masukkan ke tabel alumni jika belum ada
          const existingAlumni = await tx.alumni.findUnique({
            where: { userId: siswa.userId },
          });

          if (!existingAlumni) {
            await tx.alumni.create({
              data: {
                tenantId,
                userId: siswa.userId,
                tahunLulus: lulusTahun,
                jurusan: siswa.rombel?.programKeahlian?.nama || (siswa.rombel?.nama?.includes('TKJ') ? 'Teknik Komputer & Jaringan' : 'Teknik Sepeda Motor'),
                nisn: siswa.nisn || null,
                telepon: siswa.telepon || null,
                email: siswa.email || siswa.user?.email || null,
                alamat: siswa.alamat || null,
                foto: siswa.foto || siswa.user?.avatar || null,
                statusKarier: 'MENCARI_KERJA',
              },
            });
            createdAlumniCount++;
          }
        }
      }

      // Catat log activity
      await tx.logActivity.create({
        data: {
          tenantId,
          userId: auth.userId,
          action: 'PROSES_KELULUSAN',
          module: 'AKADEMIK',
          detail: `Proses kelulusan tahun ${lulusTahun}: ${siswaToGraduate.length} siswa diluluskan dan ${createdAlumniCount} profil alumni baru dibuat.`,
          ipAddress: request.headers.get('x-forwarded-for') || 'unknown',
        },
      });

      return {
        totalDiluluskan: siswaToGraduate.length,
        totalAlumniBaru: createdAlumniCount,
        tahunLulus: lulusTahun,
      };
    });

    return successResponse(result, `Kelulusan berhasil diproses! ${result.totalDiluluskan} siswa resmi berstatus alumni tahun ${result.tahunLulus}`, 200);
  } catch (error) {
    return handleApiError(error);
  }
}

