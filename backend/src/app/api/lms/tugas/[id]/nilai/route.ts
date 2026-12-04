import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { Role } from '@prisma/client';

// POST /api/lms/tugas/[id]/nilai
export async function POST(
  request: NextRequest,
  { params }: { params: Promise<{ id: string }> }
) {
  try {
    const auth = authorize(request, [
      Role.SUPER_ADMIN,
      Role.ADMIN_SEKOLAH,
      Role.WAKA_KURIKULUM,
      Role.GURU,
      Role.WALI_KELAS,
    ]);
    const { id: tugasId } = await params;
    const body = await request.json();
    const { submissionId, siswaId, nilai, komentar } = body;

    const tugas = await prisma.lmsTugas.findUnique({ where: { id: tugasId } });
    if (!tugas) {
      return errorResponse('Tugas LMS tidak ditemukan', 404);
    }
    if (auth.role !== Role.SUPER_ADMIN && auth.tenantId && tugas.tenantId !== auth.tenantId) {
      return errorResponse('Anda tidak memiliki akses menilai tugas sekolah lain', 403);
    }

    const parsedNilai = typeof nilai === 'number' ? nilai : parseFloat(nilai);
    if (!Number.isFinite(parsedNilai) || parsedNilai < 0 || parsedNilai > 100) {
      return errorResponse('Nilai harus berupa angka valid antara 0 hingga 100', 400);
    }

    let targetSubmissionId = submissionId;
    if (!targetSubmissionId && siswaId) {
      const existing = await prisma.lmsTugasSubmission.findUnique({
        where: { tugasId_siswaId: { tugasId, siswaId } },
      });
      if (existing) {
        targetSubmissionId = existing.id;
      }
    }

    if (!targetSubmissionId) {
      return errorResponse('submissionId atau siswaId tidak ditemukan', 400);
    }

    const updated = await prisma.lmsTugasSubmission.update({
      where: { id: targetSubmissionId },
      data: {
        nilai: parsedNilai,
        komentar: komentar || null,
        dinilaiOleh: auth.nama || auth.username || 'Guru Pengampu',
        dinilaiAt: new Date(),
      },
    });

    return successResponse(updated, 'Nilai dan umpan balik tugas berhasil disimpan');
  } catch (error) {
    return handleApiError(error);
  }
}
