import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { Role } from '@prisma/client';

// GET /api/cbt/ujian
export async function GET(request: NextRequest) {
  try {
    const auth = authorize(request);
    const tenantId = auth.tenantId;

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const ujianList = await prisma.ujian.findMany({
      where: { tenantId },
      orderBy: { tanggalMulai: 'desc' },
      take: 100,
      include: {
        _count: {
          select: { soal: true },
        },
        hasil: auth.role === Role.SISWA
          ? { where: { siswaId: auth.userId } }
          : false,
      },
    });

    return successResponse(ujianList, 'Daftar ujian CBT berhasil diambil');

  } catch (error) {
    return handleApiError(error);
  }
}

// POST /api/cbt/ujian
export async function POST(request: NextRequest) {
  try {
    const auth = authorize(request, [
      Role.SUPER_ADMIN,
      Role.ADMIN_SEKOLAH,
      Role.WAKA_KURIKULUM,
      Role.GURU,
      Role.WALI_KELAS,
    ]);

    const tenantId = auth.tenantId;
    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const body = await request.json();
    const {
      judul,
      jenis = 'PTS',
      mapelId,
      tanggalMulai,
      tanggalSelesai,
      durasi = 90,
      acakSoal = true,
      acakOpsi = true,
      tampilNilai = true,
      targetRombel,
      soalList = [],
    } = body;

    if (!judul || !tanggalMulai || !tanggalSelesai) {
      return errorResponse('Judul, tanggal mulai, dan tanggal selesai wajib diisi', 400);
    }

    const ujian = await prisma.ujian.create({
      data: {
        tenantId,
        judul: judul.trim(),
        jenis,
        mapelId: mapelId || null,
        tanggalMulai: new Date(tanggalMulai),
        tanggalSelesai: new Date(tanggalSelesai),
        durasi: parseInt(durasi.toString()),
        acakSoal,
        acakOpsi,
        tampilNilai,
        targetRombel: targetRombel || null,
      },
    });

    // Jika soal disediakan, hubungkan atau buat BankSoal
    if (Array.isArray(soalList) && soalList.length > 0) {
      for (let i = 0; i < soalList.length; i++) {
        const s = soalList[i];
        let bankSoalId = s.bankSoalId;

        if (!bankSoalId && s.pertanyaan) {
          const bs = await prisma.bankSoal.create({
            data: {
              tenantId,
              mapelId: mapelId || 'mapel-umum',
              pertanyaan: s.pertanyaan,
              tipeSoal: s.tipeSoal || 'PILIHAN_GANDA',
              opsiA: s.opsiA || null,
              opsiB: s.opsiB || null,
              opsiC: s.opsiC || null,
              opsiD: s.opsiD || null,
              opsiE: s.opsiE || null,
              jawabanBenar: s.jawabanBenar || 'A',
              bobot: s.bobot || 1,
            },
          });
          bankSoalId = bs.id;
        }

        if (bankSoalId) {
          await prisma.ujianSoal.create({
            data: {
              ujianId: ujian.id,
              bankSoalId,
              urutan: i + 1,
            },
          });
        }
      }
    }

    return successResponse(ujian, 'Ujian CBT baru berhasil dibuat', 201);

  } catch (error) {
    return handleApiError(error);
  }
}
