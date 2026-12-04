import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { Role } from '@prisma/client';
import { STUDENT_DATA_STAFF_ROLES } from '@/lib/access-guard';
import { bkPelanggaranCreateSchema, validateBody } from '@/lib/validators';

// GET /api/bk/pelanggaran
export async function GET(request: NextRequest) {
  try {
    const auth = authorize(request, [...STUDENT_DATA_STAFF_ROLES, Role.SISWA, Role.ORANG_TUA]);
    const tenantId = auth.tenantId;

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const { searchParams } = new URL(request.url);
    const siswaId = searchParams.get('siswaId');

    const where: any = { tenantId };
    if (siswaId) where.siswaId = siswaId;

    // Jika SISWA, hanya lihat riwayat pelanggaran diri sendiri
    if (auth.role === Role.SISWA) {
      const siswa = await prisma.siswa.findFirst({ where: { userId: auth.userId, tenantId } });
      if (!siswa) {
        return successResponse({
          summary: { totalPelanggaran: 0, totalPoin: 0, statusDisiplin: 'AMAN & TERTIB' },
          data: [],
        }, 'Riwayat pelanggaran siswa');
      }
      where.siswaId = siswa.id;
    } else if (auth.role === Role.ORANG_TUA) {
      const links = await prisma.orangTuaSiswa.findMany({
        where: { orangTua: { userId: auth.userId } },
        select: { siswaId: true },
      });
      where.siswaId = { in: links.map((l) => l.siswaId) };
    }

    const limit = Math.min(200, Math.max(1, parseInt(searchParams.get('limit') || '100')));

    const pelanggaranList = await prisma.pelanggaran.findMany({
      where,
      include: {
        siswa: {
          select: { id: true, namaLengkap: true, nis: true, rombel: { select: { nama: true } } },
        },
      },
      orderBy: { tanggal: 'desc' },
      take: limit,
    });

    const totalPoin = pelanggaranList.reduce((acc, curr) => acc + curr.poin, 0);

    let statusDisiplin = 'AMAN & TERTIB';
    if (totalPoin >= 100) {
      statusDisiplin = 'SURAT PERINGATAN 3 (SP-3 / PEMANGGILAN ORANG TUA)';
    } else if (totalPoin >= 60) {
      statusDisiplin = 'SURAT PERINGATAN 2 (SP-2)';
    } else if (totalPoin >= 30) {
      statusDisiplin = 'SURAT PERINGATAN 1 (SP-1)';
    } else if (totalPoin > 0) {
      statusDisiplin = 'DALAM PENGAWASAN KEDISIPLINAN';
    }

    return successResponse({
      totalPoin,
      statusDisiplin,
      riwayat: pelanggaranList,
    }, 'Rekam pelanggaran tata tertib siswa berhasil diambil');

  } catch (error) {
    return handleApiError(error);
  }
}

// POST /api/bk/pelanggaran
export async function POST(request: NextRequest) {
  try {
    const auth = authorize(request, [
      Role.SUPER_ADMIN,
      Role.ADMIN_SEKOLAH,
      Role.KOORDINATOR_BK,
      Role.GURU_BK,
      Role.WALI_KELAS,
      Role.WAKA_KESISWAAN,
      Role.SATPAM,
      Role.GURU,
    ]);

    const tenantId = auth.tenantId;
    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const body = await request.json();
    const validated = validateBody(bkPelanggaranCreateSchema, body);
    const { siswaId, jenis, kategori, deskripsi, poin, tindakan, bukti } = validated;

    let targetSiswaId = siswaId;
    const foundSiswa = await prisma.siswa.findFirst({
      where: {
        tenantId,
        OR: [
          { id: siswaId },
          { nis: siswaId },
          { namaLengkap: { contains: siswaId, mode: 'insensitive' } },
        ],
      },
    });
    if (foundSiswa) {
      targetSiswaId = foundSiswa.id;
    }

    const record = await prisma.pelanggaran.create({
      data: {
        tenantId,
        siswaId: targetSiswaId,
        tanggal: new Date(),
        jenis: jenis.trim(),
        kategori: kategori || 'Tata Tertib',
        deskripsi: deskripsi ? deskripsi.trim() : null,
        poin: poin,
        tindakan: tindakan ? tindakan.trim() : null,
        pencatat: auth.nama,
        bukti: bukti || null,
        status: 'AKTIF',
      },
      include: {
        siswa: true,
      },
    });

    // Otomatis kirim notifikasi ke siswa terkait
    if (record.siswa?.userId) {
      await prisma.notification.create({
        data: {
          tenantId,
          userId: record.siswa.userId,
          title: `Catatan Pelanggaran Kedisiplinan (+${poin} Poin)`,
          body: `Pelanggaran: ${jenis}. Tindakan pembinaan: ${tindakan || 'Konseling Guru BK'}.`,
          type: 'BK_PELANGGARAN',
        },
      });
    }

    return successResponse(record, 'Pelanggaran berhasil dicatat ke buku rekam kedisiplinan BK', 201);

  } catch (error) {
    return handleApiError(error);
  }
}
