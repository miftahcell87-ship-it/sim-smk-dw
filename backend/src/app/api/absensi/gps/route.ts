import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { calculateDistanceInMeters, isLate } from '@/lib/geo';
import { Role } from '@prisma/client';
import { absensiGpsSchema, validateBody } from '@/lib/validators';

// Helper normalized date without time (YYYY-MM-DD) berbasis zona waktu Asia/Jakarta (WIB)
function getTodayDate(): Date {
  const formatter = new Intl.DateTimeFormat('en-CA', { timeZone: 'Asia/Jakarta' });
  const dateStr = formatter.format(new Date()); // Selalu 'YYYY-MM-DD' di WIB
  return new Date(`${dateStr}T00:00:00.000Z`);
}

// GET /api/absensi/gps
// Mengambil status absensi hari ini + konfigurasi koordinat sekolah untuk radar geofence
export async function GET(request: NextRequest) {
  try {
    const auth = authorize(request);
    const tenantId = auth.tenantId;

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    // Ambil konfigurasi GPS sekolah dari TenantConfig
    const configs = await prisma.tenantConfig.findMany({
      where: {
        tenantId,
        key: {
          in: [
            'LATITUDE_SEKOLAH',
            'LONGITUDE_SEKOLAH',
            'RADIUS_ABSENSI_METER',
            'JAM_MASUK_MAKSIMAL',
            'JAM_PULANG_MINIMAL',
          ],
        },
      },
    });

    const configMap: Record<string, string> = {};
    configs.forEach((c) => {
      configMap[c.key] = c.value;
    });

    const latSekolah = parseFloat(configMap['LATITUDE_SEKOLAH'] || '-8.1593');
    const lonSekolah = parseFloat(configMap['LONGITUDE_SEKOLAH'] || '112.5186');
    const radiusMeter = parseInt(configMap['RADIUS_ABSENSI_METER'] || '150');
    const jamMasuk = configMap['JAM_MASUK_MAKSIMAL'] || '07:15';
    const jamPulang = configMap['JAM_PULANG_MINIMAL'] || '15:30';

    const today = getTodayDate();
    let absensiHariIni: any = null;

    if (auth.role === Role.SISWA) {
      absensiHariIni = await prisma.absensiHarianSiswa.findFirst({
        where: {
          tenantId,
          userId: auth.userId,
          tanggal: today,
        },
      });
    } else {
      absensiHariIni = await prisma.absensiHarianGtk.findFirst({
        where: {
          tenantId,
          userId: auth.userId,
          tanggal: today,
        },
      });
    }

    return successResponse({
      sekolahConfig: {
        latitude: latSekolah,
        longitude: lonSekolah,
        radiusMeter,
        jamMasukMaksimal: jamMasuk,
        jamPulangMinimal: jamPulang,
      },
      absensiHariIni: absensiHariIni ? {
        id: absensiHariIni.id,
        status: absensiHariIni.status,
        jamMasuk: absensiHariIni.jamMasuk,
        jarakMasuk: absensiHariIni.jarakMasuk,
        fotoMasuk: absensiHariIni.fotoMasuk,
        jamPulang: absensiHariIni.jamPulang,
        jarakPulang: absensiHariIni.jarakPulang,
        fotoPulang: absensiHariIni.fotoPulang,
      } : null,
    }, 'Status absensi berhasil diambil');

  } catch (error) {
    return handleApiError(error);
  }
}

// POST /api/absensi/gps
// Submit Absensi Masuk / Pulang dengan validasi Geofencing & Foto Selfie
export async function POST(request: NextRequest) {
  try {
    const auth = authorize(request);
    const tenantId = auth.tenantId;

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const body = await request.json();
    const validated = validateBody(absensiGpsSchema, body);
    const { latitude, longitude, fotoUrl, tipe, keterangan } = validated;

    // Ambil konfigurasi sekolah
    const configs = await prisma.tenantConfig.findMany({
      where: {
        tenantId,
        key: {
          in: ['LATITUDE_SEKOLAH', 'LONGITUDE_SEKOLAH', 'RADIUS_ABSENSI_METER', 'JAM_MASUK_MAKSIMAL'],
        },
      },
    });

    const configMap: Record<string, string> = {};
    configs.forEach((c) => {
      configMap[c.key] = c.value;
    });

    const latSekolah = parseFloat(configMap['LATITUDE_SEKOLAH'] || '-8.1593');
    const lonSekolah = parseFloat(configMap['LONGITUDE_SEKOLAH'] || '112.5186');
    const maxRadius = parseInt(configMap['RADIUS_ABSENSI_METER'] || '150');
    const jamMasuk = configMap['JAM_MASUK_MAKSIMAL'] || '07:15';

    // Hitung jarak meter dari sekolah menggunakan Haversine
    const jarak = calculateDistanceInMeters(latitude, longitude, latSekolah, lonSekolah);

    // Validasi radius (toleransi 100m ekstra atau reject jika terlalu jauh)
    const isWithinRadius = jarak <= maxRadius;
    if (!isWithinRadius) {
      return errorResponse(
        `Anda berada ${jarak} meter dari sekolah. Maksimum radius yang diizinkan adalah ${maxRadius} meter. Silakan mendekat ke area sekolah.`,
        400
      );
    }

    const now = new Date();
    const today = getTodayDate();
    let result: any = null;

    if (auth.role === Role.SISWA) {
      const siswa = await prisma.siswa.findFirst({
        where: { userId: auth.userId },
      });

      const existing = await prisma.absensiHarianSiswa.findFirst({
        where: { tenantId, userId: auth.userId, tanggal: today },
      });

      if (tipe === 'MASUK') {
        if (existing?.jamMasuk) {
          return errorResponse('Anda sudah melakukan absensi masuk hari ini', 400);
        }

        const terlambat = isLate(jamMasuk, now);
        const status = terlambat ? 'TERLAMBAT' : 'HADIR';

        result = await prisma.absensiHarianSiswa.upsert({
          where: {
            tenantId_userId_tanggal: {
              tenantId,
              userId: auth.userId,
              tanggal: today,
            },
          },
          update: {
            status,
            jamMasuk: now,
            latMasuk: latitude,
            lonMasuk: longitude,
            jarakMasuk: jarak,
            fotoMasuk: fotoUrl || null,
            metodeAbsenMasuk: 'GPS_SELFIE',
            keterangan,
          },
          create: {
            tenantId,
            userId: auth.userId,
            siswaId: siswa?.id,
            tanggal: today,
            status,
            jamMasuk: now,
            latMasuk: latitude,
            lonMasuk: longitude,
            jarakMasuk: jarak,
            fotoMasuk: fotoUrl || null,
            metodeAbsenMasuk: 'GPS_SELFIE',
            keterangan,
          },
        });

        // Buat notifikasi otomatis untuk siswa
        await prisma.notification.create({
          data: {
            tenantId,
            userId: auth.userId,
            title: `Absensi Masuk Berhasil (${status})`,
            body: `Presensi Anda tercatat pada ${now.toLocaleTimeString('id-ID')} WIB di radius ${jarak}m.`,
            type: 'ABSENSI',
          },
        });

      } else {
        // Tipe PULANG
        if (!existing || !existing.jamMasuk) {
          return errorResponse('Anda belum melakukan absensi masuk hari ini', 400);
        }

        result = await prisma.absensiHarianSiswa.update({
          where: { id: existing.id },
          data: {
            jamPulang: now,
            latPulang: latitude,
            lonPulang: longitude,
            jarakPulang: jarak,
            fotoPulang: fotoUrl || null,
            metodePulang: 'GPS_SELFIE',
          },
        });

        await prisma.notification.create({
          data: {
            tenantId,
            userId: auth.userId,
            title: 'Absensi Pulang Berhasil',
            body: `Presensi pulang Anda tercatat pada ${now.toLocaleTimeString('id-ID')} WIB. Selamat beristirahat!`,
            type: 'ABSENSI',
          },
        });
      }

    } else {
      // Guru & Tenaga Kependidikan (GTK)
      const existing = await prisma.absensiHarianGtk.findFirst({
        where: { tenantId, userId: auth.userId, tanggal: today },
      });

      if (tipe === 'MASUK') {
        if (existing?.jamMasuk) {
          return errorResponse('Anda sudah melakukan absensi masuk hari ini', 400);
        }

        const terlambat = isLate(jamMasuk, now);
        const status = terlambat ? 'TERLAMBAT' : 'HADIR';

        result = await prisma.absensiHarianGtk.upsert({
          where: {
            tenantId_userId_tanggal: {
              tenantId,
              userId: auth.userId,
              tanggal: today,
            },
          },
          update: {
            status,
            jamMasuk: now,
            latMasuk: latitude,
            lonMasuk: longitude,
            jarakMasuk: jarak,
            fotoMasuk: fotoUrl || null,
            metodeAbsenMasuk: 'GPS_SELFIE',
            keterangan,
          },
          create: {
            tenantId,
            userId: auth.userId,
            tanggal: today,
            status,
            jamMasuk: now,
            latMasuk: latitude,
            lonMasuk: longitude,
            jarakMasuk: jarak,
            fotoMasuk: fotoUrl || null,
            metodeAbsenMasuk: 'GPS_SELFIE',
            keterangan,
          },
        });

        await prisma.notification.create({
          data: {
            tenantId,
            userId: auth.userId,
            title: `Presensi GTK Masuk Tercatat (${status})`,
            body: `Presensi kehadiran Anda berhasil dicatat pada ${now.toLocaleTimeString('id-ID')} WIB.`,
            type: 'ABSENSI',
          },
        });

      } else {
        if (!existing || !existing.jamMasuk) {
          return errorResponse('Anda belum melakukan absensi masuk hari ini', 400);
        }

        result = await prisma.absensiHarianGtk.update({
          where: { id: existing.id },
          data: {
            jamPulang: now,
            latPulang: latitude,
            lonPulang: longitude,
            jarakPulang: jarak,
            fotoPulang: fotoUrl || null,
            metodePulang: 'GPS_SELFIE',
          },
        });

        await prisma.notification.create({
          data: {
            tenantId,
            userId: auth.userId,
            title: 'Presensi GTK Pulang Tercatat',
            body: `Presensi pulang Anda berhasil dicatat pada ${now.toLocaleTimeString('id-ID')} WIB.`,
            type: 'ABSENSI',
          },
        });
      }
    }

    return successResponse(result, `Presensi ${tipe} berhasil dicatat`);

  } catch (error) {
    return handleApiError(error);
  }
}
