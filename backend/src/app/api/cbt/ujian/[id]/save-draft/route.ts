import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { Role } from '@prisma/client';

// POST /api/cbt/ujian/[id]/save-draft (Penyimpanan sementara jawaban siswa)
export async function POST(
  request: NextRequest,
  { params }: { params: Promise<{ id: string }> }
) {
  try {
    const auth = authorize(request, [Role.SISWA]);
    const { id: ujianId } = await params;
    const body = await request.json();
    const { jawaban = {} } = body;

    const ujian = await prisma.ujian.findUnique({
      where: { id: ujianId },
    });

    if (!ujian) {
      return errorResponse('Ujian tidak ditemukan', 404);
    }

    // Cek apakah siswa sudah menyelesaikan ujian
    const existingHasil = await prisma.ujianHasil.findUnique({
      where: {
        ujianId_siswaId: {
          ujianId,
          siswaId: auth.userId,
        },
      },
    });

    if (existingHasil && existingHasil.status === 'SELESAI') {
      return errorResponse('Ujian ini sudah diselesaikan dan tidak dapat diubah.', 403);
    }

    const jawabanString = JSON.stringify(jawaban);
    const answersCount = Object.keys(jawaban).length;

    // Upsert status MENGERJAKAN dengan jawaban tersimpan
    await prisma.ujianHasil.upsert({
      where: {
        ujianId_siswaId: {
          ujianId,
          siswaId: auth.userId,
        },
      },
      update: {
        jawaban: jawabanString,
        status: 'MENGERJAKAN',
      },
      create: {
        ujianId,
        siswaId: auth.userId,
        jawaban: jawabanString,
        status: 'MENGERJAKAN',
        mulaiAt: new Date(),
      },
    });

    return successResponse({
      savedAnswersCount: answersCount,
      lastSync: new Date().toISOString(),
    }, 'Draft jawaban ujian berhasil disinkronkan');

  } catch (error) {
    return handleApiError(error);
  }
}
