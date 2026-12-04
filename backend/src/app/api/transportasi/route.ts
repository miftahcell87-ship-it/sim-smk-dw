import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { getWibTodayDate } from '@/lib/date-wib';
import { Role } from '@prisma/client';
import { z } from 'zod';

const tripSchema = z.object({
  kendaraanId: z.string().min(1, 'ID kendaraan wajib diisi'),
  sopirId: z.string().optional(),
  jenis: z.string().min(1),
  catatan: z.string().optional(),
});

// GET /api/transportasi
export async function GET(request: NextRequest) {
  try {
    const auth = authorize(request);
    const tenantId = auth.tenantId;

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const [kendaraanList, sopirList, ruteList, tripAktif] = await Promise.all([
      prisma.transportasiKendaraan.findMany({
        where: { tenantId },
        include: { rute: true },
        orderBy: { namaKendaraan: 'asc' },
      }),
      prisma.transportasiSopir.findMany({
        where: { tenantId, isActive: true },
        orderBy: { nama: 'asc' },
      }),
      prisma.transportasiRute.findMany({
        where: { tenantId, isActive: true },
        include: { kendaraan: true, siswa: true },
      }),
      prisma.transportasiTrip.findMany({
        where: {
          tenantId,
          tanggal: { gte: getWibTodayDate() },
        },
        include: { kendaraan: true },
        orderBy: { createdAt: 'desc' },
        take: 10,
      }),
    ]);

    return successResponse({
      summary: {
        totalArmada: kendaraanList.length,
        armadaOperasional: kendaraanList.filter((k: any) => k.kondisi === 'BAIK').length,
        totalSopir: sopirList.length,
        totalRute: ruteList.length,
        totalSiswaJemputan: ruteList.reduce((acc: number, r: any) => acc + (r.siswa?.length || 0), 0),
      },
      kendaraan: kendaraanList,
      sopir: sopirList,
      rute: ruteList,
      tripHariIni: tripAktif,
    }, 'Data operasional transportasi sekolah berhasil dimuat');
  } catch (error) {
    return handleApiError(error);
  }
}

// POST /api/transportasi - Mulai trip perjalanan armada
export async function POST(request: NextRequest) {
  try {
    const auth = authorize(request, [
      Role.SUPER_ADMIN,
      Role.ADMIN_SEKOLAH,
      Role.WAKA_SARPRAS,
      Role.SOPIR,
      Role.GURU,
    ]);
    const json = await request.json();
    const body = tripSchema.parse(json);

    const newTrip = await prisma.transportasiTrip.create({
      data: {
        tenantId: auth.tenantId!,
        kendaraanId: body.kendaraanId,
        sopirId: body.sopirId,
        tanggal: new Date(),
        jenis: body.jenis,
        jamBerangkat: new Date(),
        status: 'DALAM_PERJALANAN',
        catatan: body.catatan || 'Perjalanan armada aktif',
      },
      include: {
        kendaraan: true,
      },
    });

    return successResponse(newTrip, 'Perjalanan armada transportasi berhasil dimulai', 201);
  } catch (error) {
    return handleApiError(error);
  }
}
