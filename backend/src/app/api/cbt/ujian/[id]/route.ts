import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { Role } from '@prisma/client';

// GET /api/cbt/ujian/[id]
export async function GET(
  request: NextRequest,
  { params }: { params: Promise<{ id: string }> }
) {
  try {
    const auth = authorize(request);
    const { id: ujianId } = await params;

    const ujian = await prisma.ujian.findUnique({
      where: { id: ujianId },
      include: {
        soal: {
          orderBy: { urutan: 'asc' },
          include: {
            bankSoal: true,
          },
        },
      },
    });

    if (!ujian) {
      return errorResponse('Ujian tidak ditemukan', 404);
    }

    if (auth.role !== Role.SUPER_ADMIN && auth.tenantId && ujian.tenantId !== auth.tenantId) {
      return errorResponse('Anda tidak memiliki akses ke ujian sekolah lain', 403);
    }

    const isStudent = auth.role === Role.SISWA;
    let draftJawaban = null;
    let statusSiswa = 'BELUM_MULAI';
    let nilaiSiswa = null;

    if (isStudent) {
      const hasil = await prisma.ujianHasil.findUnique({
        where: {
          ujianId_siswaId: {
            ujianId,
            siswaId: auth.userId,
          },
        },
      });

      if (hasil) {
        statusSiswa = hasil.status;
        nilaiSiswa = hasil.status === 'SELESAI' ? hasil.nilaiTotal : null;
        if (hasil.jawaban) {
          try {
            draftJawaban = JSON.parse(hasil.jawaban);
          } catch {
            draftJawaban = null;
          }
        }
      }
    }

    // Filter kunci jawaban jika user adalah siswa yang sedang mengerjakan ujian
    const sanitizedSoal = ujian.soal.map((s) => ({
      id: s.id,
      bankSoalId: s.bankSoalId,
      urutan: s.urutan,
      pertanyaan: s.bankSoal.pertanyaan,
      tipeSoal: s.bankSoal.tipeSoal,
      opsiA: s.bankSoal.opsiA,
      opsiB: s.bankSoal.opsiB,
      opsiC: s.bankSoal.opsiC,
      opsiD: s.bankSoal.opsiD,
      opsiE: s.bankSoal.opsiE,
      bobot: s.bankSoal.bobot,
      // Jangan bocorkan kunci jawaban ke siswa!
      jawabanBenar: isStudent ? undefined : s.bankSoal.jawabanBenar,
    }));

    return successResponse({
      id: ujian.id,
      judul: ujian.judul,
      jenis: ujian.jenis,
      durasi: ujian.durasi,
      tanggalMulai: ujian.tanggalMulai,
      tanggalSelesai: ujian.tanggalSelesai,
      acakSoal: ujian.acakSoal,
      statusSiswa,
      nilaiSiswa,
      draftJawaban,
      totalSoal: sanitizedSoal.length,
      soal: sanitizedSoal,
    }, 'Data ujian dan soal berhasil diambil');

  } catch (error) {
    return handleApiError(error);
  }
}
