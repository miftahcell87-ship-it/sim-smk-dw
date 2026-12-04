import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { getWibTodayDate, getWibDateString } from '@/lib/date-wib';
import { Role } from '@prisma/client';

// GET /api/absensi/rekap
export async function GET(request: NextRequest) {
  try {
    const auth = authorize(request);
    const tenantId = auth.tenantId;

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const { searchParams } = new URL(request.url);
    const scope = searchParams.get('scope') || 'today'; // 'today', 'monthly', 'me'

    const today = getWibTodayDate();
    const todayStr = getWibDateString();

    // 1. Rekap Pribadi (untuk Siswa atau Guru yang login)
    if (scope === 'me' || auth.role === Role.SISWA) {
      const records = await prisma.absensiHarianSiswa.findMany({
        where: {
          tenantId,
          userId: auth.userId,
        },
        orderBy: { tanggal: 'desc' },
        take: 30,
      });

      const totalHadir = records.filter((r) => r.status === 'HADIR').length;
      const totalTerlambat = records.filter((r) => r.status === 'TERLAMBAT').length;
      const totalIzin = records.filter((r) => r.status === 'IZIN').length;
      const totalSakit = records.filter((r) => r.status === 'SAKIT').length;
      const totalAlpa = records.filter((r) => r.status === 'ALPA').length;

      return successResponse({
        scope: 'me',
        summary: {
          hadir: totalHadir,
          terlambat: totalTerlambat,
          izin: totalIzin,
          sakit: totalSakit,
          alpa: totalAlpa,
          totalHari: records.length,
          persentaseKehadiran: records.length > 0 
            ? Math.round(((totalHadir + totalTerlambat) / records.length) * 100) 
            : 100,
        },
        history: records,
      }, 'Rekap kehadiran pribadi berhasil diambil');
    }

    // 2. Rekap Global Sekolah Hari Ini (untuk Kepala Sekolah, Waka, Admin)
    const [siswaHarian, gtkHarian, totalSiswa, totalGtk] = await Promise.all([
      prisma.absensiHarianSiswa.findMany({
        where: { tenantId, tanggal: today },
      }),
      prisma.absensiHarianGtk.findMany({
        where: { tenantId, tanggal: today },
      }),
      prisma.siswa.count({ where: { tenantId } }),
      prisma.gtk.count({ where: { tenantId } }),
    ]);

    const siswaHadir = siswaHarian.filter((s) => s.status === 'HADIR').length;
    const siswaTerlambat = siswaHarian.filter((s) => s.status === 'TERLAMBAT').length;
    const siswaIzin = siswaHarian.filter((s) => s.status === 'IZIN').length;
    const siswaSakit = siswaHarian.filter((s) => s.status === 'SAKIT').length;
    const siswaAlpa = totalSiswa - siswaHarian.length;

    const gtkHadir = gtkHarian.filter((g) => g.status === 'HADIR').length;
    const gtkTerlambat = gtkHarian.filter((g) => g.status === 'TERLAMBAT').length;
    const gtkAlpa = totalGtk - gtkHarian.length;

    return successResponse({
      scope: 'school_today',
      tanggal: todayStr,
      siswa: {
        total: totalSiswa,
        hadir: siswaHadir,
        terlambat: siswaTerlambat,
        izin: siswaIzin,
        sakit: siswaSakit,
        alpa: Math.max(0, siswaAlpa),
        persentaseKehadiran: totalSiswa > 0 
          ? Math.round(((siswaHadir + siswaTerlambat) / totalSiswa) * 100) 
          : 0,
      },
      gtk: {
        total: totalGtk,
        hadir: gtkHadir,
        terlambat: gtkTerlambat,
        alpa: Math.max(0, gtkAlpa),
        persentaseKehadiran: totalGtk > 0 
          ? Math.round(((gtkHadir + gtkTerlambat) / totalGtk) * 100) 
          : 0,
      },
    }, 'Rekap kehadiran sekolah berhasil diambil');

  } catch (error) {
    return handleApiError(error);
  }
}
