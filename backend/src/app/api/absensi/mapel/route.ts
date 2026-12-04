import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { parseWibDateOnly } from '@/lib/date-wib';
import { Role } from '@prisma/client';

// Helper normalized date (YYYY-MM-DD in Asia/Jakarta WIB)
function parseDateOnly(dateStr?: string | null): Date {
  return parseWibDateOnly(dateStr);
}

// GET /api/absensi/mapel
export async function GET(request: NextRequest) {
  try {
    const auth = authorize(request);
    const tenantId = auth.tenantId;

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const { searchParams } = new URL(request.url);
    const rombelId = searchParams.get('rombelId');
    const tanggalStr = searchParams.get('tanggal');

    const where: any = { tenantId };
    if (rombelId) where.rombelId = rombelId;
    if (tanggalStr) where.tanggal = parseDateOnly(tanggalStr);

    const absensiList = await prisma.absensiPerMapel.findMany({
      where,
      orderBy: [{ tanggal: 'desc' }, { jamKe: 'asc' }],
      include: {
        rombel: true,
        guru: true,
        detail: {
          include: {
            siswa: true,
          },
        },
      },
    });

    return successResponse(absensiList, 'Data absensi per mapel berhasil diambil');

  } catch (error) {
    return handleApiError(error);
  }
}

// POST /api/absensi/mapel
export async function POST(request: NextRequest) {
  try {
    const auth = authorize(request, [
      Role.SUPER_ADMIN,
      Role.ADMIN_SEKOLAH,
      Role.KEPALA_SEKOLAH,
      Role.WAKA_KURIKULUM,
      Role.GURU,
      Role.WALI_KELAS,
    ]);

    const tenantId = auth.tenantId;
    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const body = await request.json();
    const { rombelId, mapelId, jamKe = 1, materi, catatan, tanggal, detail } = body;

    if (!rombelId || !detail || !Array.isArray(detail)) {
      return errorResponse('rombelId dan daftar kehadiran siswa (detail) wajib diisi', 400);
    }

    // Cari guruId dari akun aktif
    let guruId = body.guruId;
    if (!guruId) {
      const gtk = await prisma.gtk.findFirst({
        where: { userId: auth.userId },
      });
      if (gtk) {
        guruId = gtk.id;
      } else {
        // Fallback jika admin / penguji coba
        const firstGtk = await prisma.gtk.findFirst({ where: { tenantId } });
        guruId = firstGtk?.id;
      }
    }

    if (!guruId) {
      return errorResponse('Data GTK / Guru tidak ditemukan', 400);
    }

    const targetDate = parseDateOnly(tanggal);

    // Buat header absensi mapel
    const header = await prisma.absensiPerMapel.create({
      data: {
        tenantId,
        guruId,
        rombelId,
        mapelId: mapelId || null,
        tanggal: targetDate,
        jamKe: parseInt(jamKe.toString()),
        materi: materi || null,
        catatan: catatan || null,
        detail: {
          create: detail.map((d: any) => ({
            siswaId: d.siswaId,
            status: d.status || 'HADIR',
            catatan: d.catatan || null,
          })),
        },
      },
      include: {
        detail: true,
      },
    });

    return successResponse(header, 'Presensi per mata pelajaran berhasil disimpan', 201);

  } catch (error) {
    return handleApiError(error);
  }
}
