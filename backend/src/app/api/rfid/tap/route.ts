import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { isLate } from '@/lib/geo';
import { Role } from '@prisma/client';

// Helper normalized date without time (YYYY-MM-DD) berbasis zona waktu Asia/Jakarta (WIB)
function getTodayDate(): Date {
  const formatter = new Intl.DateTimeFormat('en-CA', { timeZone: 'Asia/Jakarta' });
  const dateStr = formatter.format(new Date()); // Selalu 'YYYY-MM-DD' di WIB
  return new Date(`${dateStr}T00:00:00.000Z`);
}

const RFID_SCANNER_ROLES: Role[] = [
  Role.SUPER_ADMIN,
  Role.ADMIN_SEKOLAH,
  Role.KEPALA_SEKOLAH,
  Role.OPERATOR,
  Role.SATPAM,
  Role.PETUGAS_KANTIN,
  Role.PETUGAS_PERPUSTAKAAN,
  Role.KEPALA_PERPUSTAKAAN,
  Role.GURU,
  Role.WALI_KELAS,
  Role.WAKA_KESISWAAN,
  Role.WAKA_KURIKULUM,
  Role.KTU,
];

// POST /api/rfid/tap
// Dipanggil saat kartu RFID/NFC di-tap di Gerbang, Perpus, Kantin, atau Satpam (khusus petugas/perangkat scanner)
export async function POST(request: NextRequest) {
  try {
    const auth = authorize(request, RFID_SCANNER_ROLES);
    const tenantId = auth.tenantId;

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const body = await request.json();
    const { uid, lokasi = 'GERBANG_UTAMA', action = 'MASUK' } = body;

    if (!uid) {
      return errorResponse('UID Kartu RFID wajib dikirim', 400);
    }

    // Cari kartu RFID di tenant ini
    let card = await prisma.rfidCard.findUnique({
      where: {
        tenantId_uid: {
          tenantId,
          uid: uid.trim().toUpperCase(),
        },
      },
      include: {
        user: {
          include: {
            siswa: {
              include: {
                rombel: true,
              },
            },
            gtk: true,
            ewalletAkun: true,
          },
        },
      },
    });

    // Tolak kartu RFID yang belum terdaftar — JANGAN pernah auto-bind ke siswa acak
    if (!card) {
      return errorResponse(
        `Kartu RFID (${uid.trim().toUpperCase()}) belum terdaftar di sistem sekolah ini. Silakan daftarkan kartu melalui menu Master Data / Operator.`,
        404
      );
    }

    if (card.status !== 'ACTIVE') {
      return errorResponse('Kartu RFID ini telah dinonaktifkan atau diblokir', 403);
    }

    const holder = card.user;
    const now = new Date();
    const today = getTodayDate();

    // Catat log event RFID
    await prisma.rfidEvent.create({
      data: {
        tenantId,
        cardId: card.id,
        eventType: `${action}_${lokasi}`,
        metadata: JSON.stringify({
          scannedBy: auth.userId,
          scannedRole: auth.role,
          timestamp: now.toISOString(),
        }),
      },
    });

    let attendanceInfo: any = null;

    // Jika aksi adalah gerbang MASUK atau PULANG, otomatis sinkronkan ke absensi harian!
    if (action === 'MASUK' || action === 'PULANG') {
      // Ambil konfigurasi jam masuk sekolah
      const jamMasukConfig = await prisma.tenantConfig.findUnique({
        where: {
          tenantId_key: {
            tenantId,
            key: 'JAM_MASUK_MAKSIMAL',
          },
        },
      });

      const jamMasukStr = jamMasukConfig?.value || '07:15';
      const terlambat = isLate(jamMasukStr, now);
      const statusKehadiran = terlambat ? 'TERLAMBAT' : 'HADIR';

      if (holder.role === Role.SISWA) {
        if (action === 'MASUK') {
          attendanceInfo = await prisma.absensiHarianSiswa.upsert({
            where: {
              tenantId_userId_tanggal: {
                tenantId,
                userId: holder.id,
                tanggal: today,
              },
            },
            update: {
              status: statusKehadiran,
              jamMasuk: now,
              metodeAbsenMasuk: 'RFID_GERBANG',
              keterangan: `Tap di ${lokasi}`,
            },
            create: {
              tenantId,
              userId: holder.id,
              siswaId: holder.siswa?.id,
              tanggal: today,
              status: statusKehadiran,
              jamMasuk: now,
              metodeAbsenMasuk: 'RFID_GERBANG',
              keterangan: `Tap di ${lokasi}`,
            },
          });

          await prisma.notification.create({
            data: {
              tenantId,
              userId: holder.id,
              title: `Tap Kartu Masuk Berhasil (${statusKehadiran})`,
              body: `Kartu Anda berhasil di-tap di ${lokasi} pada ${now.toLocaleTimeString('id-ID')} WIB.`,
              type: 'RFID',
            },
          });
        } else {
          // PULANG
          attendanceInfo = await prisma.absensiHarianSiswa.updateMany({
            where: {
              tenantId,
              userId: holder.id,
              tanggal: today,
            },
            data: {
              jamPulang: now,
              metodePulang: 'RFID_GERBANG',
            },
          });

          await prisma.notification.create({
            data: {
              tenantId,
              userId: holder.id,
              title: 'Tap Kartu Pulang Berhasil',
              body: `Kartu Anda berhasil di-tap pulang pada ${now.toLocaleTimeString('id-ID')} WIB.`,
              type: 'RFID',
            },
          });
        }
      } else {
        // GTK / Guru
        if (action === 'MASUK') {
          attendanceInfo = await prisma.absensiHarianGtk.upsert({
            where: {
              tenantId_userId_tanggal: {
                tenantId,
                userId: holder.id,
                tanggal: today,
              },
            },
            update: {
              status: statusKehadiran,
              jamMasuk: now,
              metodeAbsenMasuk: 'RFID_GERBANG',
              keterangan: `Tap di ${lokasi}`,
            },
            create: {
              tenantId,
              userId: holder.id,
              tanggal: today,
              status: statusKehadiran,
              jamMasuk: now,
              metodeAbsenMasuk: 'RFID_GERBANG',
              keterangan: `Tap di ${lokasi}`,
            },
          });
        } else {
          attendanceInfo = await prisma.absensiHarianGtk.updateMany({
            where: {
              tenantId,
              userId: holder.id,
              tanggal: today,
            },
            data: {
              jamPulang: now,
              metodePulang: 'RFID_GERBANG',
            },
          });
        }
      }
    }

    return successResponse({
      card: {
        uid: card.uid,
        status: card.status,
      },
      holder: {
        id: holder.id,
        nama: holder.nama,
        username: holder.username,
        role: holder.role,
        avatar: holder.avatar,
        siswa: holder.siswa ? {
          nis: holder.siswa.nis,
          rombel: holder.siswa.rombel?.nama,
        } : null,
        gtk: holder.gtk ? {
          nip: holder.gtk.nip,
          jabatan: holder.gtk.jabatan,
        } : null,
        ewallet: holder.ewalletAkun ? {
          saldo: holder.ewalletAkun.saldo,
        } : null,
      },
      action,
      lokasi,
      timestamp: now.toISOString(),
      attendance: attendanceInfo,
    }, `Tap kartu RFID berhasil diproses (${action})`);

  } catch (error) {
    return handleApiError(error);
  }
}
