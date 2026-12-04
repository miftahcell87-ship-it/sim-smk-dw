import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { Role } from '@prisma/client';

// Default koordinat SMKS Dharma Wanita Kromengan, Kab. Malang
const DEFAULT_CONFIG = {
  LATITUDE_SEKOLAH: '-8.1593',
  LONGITUDE_SEKOLAH: '112.5186',
  RADIUS_ABSENSI_METER: '150',
  JAM_MASUK_MAKSIMAL: '07:15',
  JAM_PULANG_MINIMAL: '15:30',
};

// GET /api/absensi/config
// Ambil pengaturan radar geofence GPS dan jam operasional absensi sekolah
export async function GET(request: NextRequest) {
  try {
    const auth = authorize(request);
    const tenantId = auth.tenantId;

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const configs = await prisma.tenantConfig.findMany({
      where: {
        tenantId,
        key: {
          in: Object.keys(DEFAULT_CONFIG),
        },
      },
    });

    const configMap: Record<string, string> = { ...DEFAULT_CONFIG };
    configs.forEach((c) => {
      configMap[c.key] = c.value;
    });

    return successResponse(
      {
        namaSekolah: 'SMKS Dharma Wanita Kromengan',
        latitude: parseFloat(configMap['LATITUDE_SEKOLAH']),
        longitude: parseFloat(configMap['LONGITUDE_SEKOLAH']),
        radiusMeter: parseInt(configMap['RADIUS_ABSENSI_METER']),
        jamMasukMaksimal: configMap['JAM_MASUK_MAKSIMAL'],
        jamPulangMinimal: configMap['JAM_PULANG_MINIMAL'],
        keterangan: 'Lokasi geofence kampus SMKS Dharma Wanita Kromengan Malang',
      },
      'Pengaturan radar geofence GPS berhasil dimuat'
    );
  } catch (error) {
    return handleApiError(error);
  }
}

// POST /api/absensi/config
// Update koordinat radar GPS dan batas jam kehadiran oleh Kepala Sekolah / Admin
export async function POST(request: NextRequest) {
  try {
    const auth = authorize(request, [
      Role.SUPER_ADMIN,
      Role.ADMIN_SEKOLAH,
      Role.KEPALA_SEKOLAH,
      Role.WAKA_KURIKULUM,
      Role.WAKA_KESISWAAN,
    ]);

    const tenantId = auth.tenantId;
    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const body = await request.json();
    const {
      latitude,
      longitude,
      radiusMeter,
      jamMasukMaksimal,
      jamPulangMinimal,
    } = body;

    const updates: { key: string; value: string }[] = [];

    if (latitude !== undefined) updates.push({ key: 'LATITUDE_SEKOLAH', value: String(latitude) });
    if (longitude !== undefined) updates.push({ key: 'LONGITUDE_SEKOLAH', value: String(longitude) });
    if (radiusMeter !== undefined) updates.push({ key: 'RADIUS_ABSENSI_METER', value: String(radiusMeter) });
    if (jamMasukMaksimal) updates.push({ key: 'JAM_MASUK_MAKSIMAL', value: jamMasukMaksimal });
    if (jamPulangMinimal) updates.push({ key: 'JAM_PULANG_MINIMAL', value: jamPulangMinimal });

    for (const item of updates) {
      await prisma.tenantConfig.upsert({
        where: {
          tenantId_key: {
            tenantId,
            key: item.key,
          },
        },
        update: { value: item.value },
        create: {
          tenantId,
          key: item.key,
          value: item.value,
        },
      });
    }

    return successResponse(
      { updatedKeys: updates.map((u) => u.key) },
      'Konfigurasi radar geofence GPS absensi sekolah berhasil disimpan'
    );
  } catch (error) {
    return handleApiError(error);
  }
}
