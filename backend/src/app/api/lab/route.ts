import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { Role } from '@prisma/client';
import { z } from 'zod';

const bookingSchema = z.object({
  namaLab: z.string().min(1, 'Nama laboratorium wajib diisi'),
  jenisLab: z.string().min(1),
  kelas: z.string().min(1, 'Kelas wajib diisi'),
  mapel: z.string().min(1, 'Mata pelajaran wajib diisi'),
  tanggal: z.string().min(1, 'Tanggal praktikum wajib diisi'),
  jamMulai: z.string().min(1, 'Jam mulai wajib diisi'),
  jamSelesai: z.string().min(1, 'Jam selesai wajib diisi'),
  materi: z.string().min(1, 'Materi praktikum wajib diisi'),
});

// GET /api/lab
export async function GET(request: NextRequest) {
  try {
    const auth = authorize(request);
    const tenantId = auth.tenantId;

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const { searchParams } = new URL(request.url);
    const jenisLabParam = searchParams.get('jenisLab') || undefined;

    const [alatBahanList, praktikumHariIni, jadwalList] = await Promise.all([
      prisma.labAlatBahan.findMany({
        where: {
          tenantId,
          ...(jenisLabParam ? { labJenis: jenisLabParam } : {}),
        },
        orderBy: { nama: 'asc' },
      }),
      prisma.labPraktikum.findMany({
        where: {
          tenantId,
          ...(jenisLabParam ? { labJenis: jenisLabParam } : {}),
        },
        orderBy: { tanggal: 'desc' },
        take: 10,
      }),
      prisma.labJadwalPenggunaan.findMany({
        where: {
          tenantId,
          ...(jenisLabParam ? { labJenis: jenisLabParam } : {}),
        },
        orderBy: { hari: 'asc' },
      }),
    ]);

    // Klasifikasi inventaris
    const labKomputer = alatBahanList.filter((a: any) => a.labJenis === 'LAB_KOMPUTER');
    const labIpas = alatBahanList.filter((a: any) => a.labJenis === 'LAB_IPAS');

    return successResponse({
      summary: {
        totalAsetKomputer: labKomputer.length,
        pcKondisiBaik: labKomputer.filter((k: any) => k.kondisi === 'BAIK').length,
        totalAlatSainsIPAS: labIpas.length,
        praktikumBerjalan: praktikumHariIni.length,
      },
      inventaris: alatBahanList,
      jadwalPenggunaan: jadwalList,
      praktikum: praktikumHariIni,
    }, 'Data laboratorium komputer & laboratorium IPAS berhasil dimuat');
  } catch (error) {
    return handleApiError(error);
  }
}

// POST /api/lab - Reservasi & Pengajuan Penggunaan Laboratorium
export async function POST(request: NextRequest) {
  try {
    const auth = authorize(request, [
      Role.SUPER_ADMIN,
      Role.ADMIN_SEKOLAH,
      Role.GURU,
      Role.KEPALA_LAB_KOMPUTER,
      Role.KEPALA_LAB_IPAS,
      Role.TEKNISI_LABORAN,
    ]);
    const tenantId = auth.tenantId;

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const json = await request.json();
    const body = bookingSchema.parse(json);

    const praktikumBaru = await prisma.labPraktikum.create({
      data: {
        tenantId,
        judul: `${body.mapel} - ${body.kelas}`,
        labJenis: body.jenisLab,
        guruId: auth.userId,
        tanggal: new Date(body.tanggal),
        kompetensi: body.materi,
        catatan: `Jam: ${body.jamMulai} - ${body.jamSelesai}`,
      },
    });

    return successResponse(praktikumBaru, 'Sesi praktikum laboratorium berhasil dijadwalkan', 201);
  } catch (error) {
    return handleApiError(error);
  }
}
