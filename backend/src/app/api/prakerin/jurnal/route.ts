import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { Role } from '@prisma/client';

// GET /api/prakerin/jurnal
export async function GET(request: NextRequest) {
  try {
    const auth = authorize(request);
    const tenantId = auth.tenantId;

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    let targetSiswaId = auth.userId;
    if (auth.role === Role.SISWA) {
      const siswa = await prisma.siswa.findFirst({ where: { userId: auth.userId } });
      if (siswa) targetSiswaId = siswa.id;
    }

    const prakerin = await prisma.prakerinSiswa.findFirst({
      where: {
        siswaId: targetSiswaId,
      },
      include: {
        perusahaan: true,
        jurnal: {
          orderBy: { tanggal: 'desc' },
          take: 30,
        },
      },
    });

    return successResponse({
      perusahaan: prakerin?.perusahaan?.nama || 'PT Astra Honda Motor (DUDI Mitra)',
      lokasi: prakerin?.perusahaan?.alamat || 'Kawasan Industri Mitra Karawang',
      pembimbing: prakerin?.pembimbingIndustri || 'Bpk. Hendra Gunawan (Kepala Divisi Service)',
      totalJurnal: prakerin?.jurnal.length || 0,
      jurnalList: prakerin?.jurnal || [],
    }, 'Jurnal harian PKL siswa berhasil dimuat');

  } catch (error) {
    return handleApiError(error);
  }
}

// POST /api/prakerin/jurnal
export async function POST(request: NextRequest) {
  try {
    const auth = authorize(request, [
      Role.SUPER_ADMIN,
      Role.ADMIN_SEKOLAH,
      Role.GURU,
      Role.SISWA,
    ]);
    const tenantId = auth.tenantId;

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    let siswa = await prisma.siswa.findFirst({ where: { userId: auth.userId } });
    if (!siswa) {
      // Jika login sebagai admin/guru yang mencoba simulasi, ambil siswa pertama
      siswa = await prisma.siswa.findFirst({ where: { tenantId } });
    }
    if (!siswa) {
      return errorResponse('Data siswa tidak ditemukan di database', 404);
    }

    let prakerin = await prisma.prakerinSiswa.findFirst({
      where: { siswaId: siswa.id },
    });

    if (!prakerin) {
      let perusahaan = await prisma.prakerinPerusahaan.findFirst({ where: { tenantId } });
      if (!perusahaan) {
        perusahaan = await prisma.prakerinPerusahaan.create({
          data: {
            tenantId,
            nama: 'PT Astra Honda Motor (AHM)',
            alamat: 'Kawasan Industri Mitra Karawang',
            bidang: 'Otomotif & Manufaktur',
          },
        });
      }

      prakerin = await prisma.prakerinSiswa.create({
        data: {
          tenantId,
          siswaId: siswa.id,
          perusahaanId: perusahaan.id,
          tanggalMulai: new Date(),
          tanggalSelesai: new Date(Date.now() + 90 * 86400000),
          status: 'BERJALAN',
        },
      });
    }

    const body = await request.json();
    const { kegiatan, hasil, foto, statusHadir = 'HADIR' } = body;

    if (!kegiatan) {
      return errorResponse('Uraian kegiatan PKL wajib diisi', 400);
    }

    const entry = await prisma.prakerinJurnal.create({
      data: {
        prakerinId: prakerin.id,
        tanggal: new Date(),
        kegiatan: kegiatan.trim(),
        hasil: hasil ? hasil.trim() : null,
        foto: foto || null,
        statusHadir,
      },
    });

    return successResponse(entry, 'Jurnal kegiatan harian PKL berhasil disimpan', 201);

  } catch (error) {
    return handleApiError(error);
  }
}
