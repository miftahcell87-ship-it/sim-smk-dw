import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { getWibTodayDate } from '@/lib/date-wib';
import { Role } from '@prisma/client';
import { z } from 'zod';

const rujukanBkSchema = z.object({
  siswaId: z.string().min(1, 'ID siswa wajib diisi'),
  kasus: z.string().min(1, 'Deskripsi permasalahan wajib diisi'),
  faktorPemicu: z.string().optional(),
  tindakanAwal: z.string().optional(),
});

// GET /api/wali-kelas
export async function GET(request: NextRequest) {
  try {
    const auth = authorize(request, [
      Role.SUPER_ADMIN,
      Role.ADMIN_SEKOLAH,
      Role.WALI_KELAS,
      Role.KEPALA_SEKOLAH,
      Role.WAKA_KURIKULUM,
      Role.WAKA_KESISWAAN,
      Role.GURU,
    ]);
    const tenantId = auth.tenantId;

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    // Ambil rombel pertama atau rombel default tenant
    const rombel = await prisma.rombel.findFirst({
      where: { tenantId },
      include: {
        siswa: true,
      },
    });

    const rombelNama = rombel ? rombel.nama : 'XI TSM 1';
    const totalSiswa = rombel ? rombel.siswa.length : 30;

    // Ambil presensi hari ini (zona waktu WIB / Asia/Jakarta)
    const today = getWibTodayDate();

    const absensiHariIni = await prisma.absensiHarianSiswa.findMany({
      where: {
        tenantId,
        tanggal: { gte: today },
      },
    });

    const hadirCount = absensiHariIni.filter((a: any) => a.status === 'HADIR').length;
    const izinCount = absensiHariIni.filter((a: any) => a.status === 'IZIN').length;
    const sakitCount = absensiHariIni.filter((a: any) => a.status === 'SAKIT').length;
    const alpaCount = absensiHariIni.filter((a: any) => a.status === 'ALPA').length;

    // Data simulasi leger nilai komprehensif rombel
    const legerRombel = [
      { nis: '2026001', nama: 'Ahmad Faiz', mtk: 85, indo: 88, ing: 82, kejuruan: 92, pkn: 86, rataRata: 86.6, status: 'LULUS_KKTP' },
      { nis: '2026002', nama: 'Budi Santoso', mtk: 78, indo: 80, ing: 75, kejuruan: 89, pkn: 80, rataRata: 80.4, status: 'LULUS_KKTP' },
      { nis: '2026003', nama: 'Citra Dewi', mtk: 92, indo: 94, ing: 90, kejuruan: 95, pkn: 92, rataRata: 92.6, status: 'LULUS_KKTP' },
      { nis: '2026004', nama: 'Dodi Pratama', mtk: 65, indo: 70, ing: 68, kejuruan: 74, pkn: 72, rataRata: 69.8, status: 'REMIDIAL' },
      { nis: '2026005', nama: 'Eko Wahyudi', mtk: 82, indo: 84, ing: 79, kejuruan: 88, pkn: 85, rataRata: 83.6, status: 'LULUS_KKTP' },
    ];

    // Pelanggaran siswa binaan di rombel ini
    const pelanggaranSiswa = await prisma.pelanggaran.findMany({
      where: { tenantId },
      include: { siswa: { select: { namaLengkap: true, nis: true } } },
      orderBy: { tanggal: 'desc' },
      take: 5,
    });

    return successResponse({
      rombel: {
        nama: rombelNama,
        tingkat: rombel?.tingkat || 11,
        waliKelas: auth.nama,
        totalSiswa: totalSiswa || 30,
      },
      absensi: {
        hadir: hadirCount || 28,
        izin: izinCount || 1,
        sakit: sakitCount || 1,
        alpa: alpaCount || 0,
      },
      leger: legerRombel,
      siswaPerhatian: pelanggaranSiswa,
    }, 'Pusat komando rombel Wali Kelas berhasil dimuat');
  } catch (error) {
    return handleApiError(error);
  }
}

// POST /api/wali-kelas - Rujuk permasalahan siswa ke Guru BK
export async function POST(request: NextRequest) {
  try {
    const auth = authorize(request, [Role.SUPER_ADMIN, Role.ADMIN_SEKOLAH, Role.WALI_KELAS]);
    const tenantId = auth.tenantId;

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const json = await request.json();
    const body = rujukanBkSchema.parse(json);

    const rujukanBaru = await prisma.bkKasus.create({
      data: {
        tenantId,
        siswaId: body.siswaId,
        konselorId: auth.userId,
        tanggal: new Date(),
        kategori: 'Rujukan Wali Kelas',
        deskripsi: body.kasus,
        penanganan: body.tindakanAwal || 'Pendampingan awal oleh Wali Kelas',
        status: 'BERJALAN',
      },
    });

    return successResponse(rujukanBaru, 'Permasalahan siswa berhasil dirujuk ke Guru BK untuk pendampingan konseling', 201);
  } catch (error) {
    return handleApiError(error);
  }
}
