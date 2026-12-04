import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { Role } from '@prisma/client';

// POST /api/lms/tugas/[id]/submit
export async function POST(
  request: NextRequest,
  { params }: { params: Promise<{ id: string }> }
) {
  try {
    const auth = authorize(request, [Role.SISWA]);
    const { id: tugasId } = await params;

    const body = await request.json();
    const { fileUrl, jawaban } = body;

    if (!fileUrl && !jawaban) {
      return errorResponse('Harap sertakan file lampiran atau teks jawaban', 400);
    }

    const tugas = await prisma.lmsTugas.findUnique({
      where: { id: tugasId },
    });

    if (!tugas) {
      return errorResponse('Tugas tidak ditemukan', 404);
    }

    // Upsert pengumpulan tugas
    const submission = await prisma.lmsTugasSubmission.upsert({
      where: {
        tugasId_siswaId: {
          tugasId,
          siswaId: auth.userId,
        },
      },
      update: {
        fileUrl: fileUrl || null,
        jawaban: jawaban || null,
        submittedAt: new Date(),
      },
      create: {
        tugasId,
        siswaId: auth.userId,
        fileUrl: fileUrl || null,
        jawaban: jawaban || null,
        submittedAt: new Date(),
      },
    });

    return successResponse(submission, 'Tugas berhasil dikumpulkan');

  } catch (error) {
    return handleApiError(error);
  }
}
