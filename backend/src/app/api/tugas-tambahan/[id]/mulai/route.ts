import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { Role } from '@prisma/client';

export async function POST(
  request: NextRequest,
  { params }: { params: Promise<{ id: string }> }
) {
  try {
    const auth = authorize(request, [
      Role.SUPER_ADMIN,
      Role.ADMIN_SEKOLAH,
      Role.KEPALA_SEKOLAH,
      Role.WAKA_KURIKULUM,
      Role.WAKA_KESISWAAN,
      Role.WAKA_SARPRAS,
      Role.WAKA_HUMAS,
      Role.KAPROG_TSM,
      Role.KAPROG_TKJ,
      Role.WALI_KELAS,
      Role.GURU,
      Role.GURU_BK,
      Role.KOORDINATOR_BK,
      Role.KEPALA_BENGKEL,
      Role.KEPALA_LAB_KOMPUTER,
      Role.KEPALA_LAB_IPAS,
      Role.TEKNISI_LABORAN,
      Role.KTU,
      Role.STAF_TU,
      Role.BENDAHARA,
    ]);

    const resolvedParams = await params;
    const { id } = resolvedParams;

    let tenantId = auth.tenantId;
    if (!tenantId) {
      const defaultTenant = await prisma.tenant.findFirst();
      tenantId = defaultTenant?.id || null;
    }

    const task = await prisma.tugasTambahan.findFirst({
      where: { id, tenantId: tenantId || undefined },
    });

    if (!task) {
      return errorResponse('Tugas tambahan tidak ditemukan', 404);
    }

    if (task.status === 'DISETUJUI') {
      return errorResponse('Tugas ini sudah selesai dan telah disetujui Kepala Sekolah.', 400);
    }

    // 1. Validasi Urutan Sekuensial: Pastikan tugas nomor sebelumnya sudah DISETUJUI
    if (task.urutan > 1) {
      const prevTask = await prisma.tugasTambahan.findFirst({
        where: {
          tenantId: task.tenantId,
          roleJabatan: task.roleJabatan,
          urutan: task.urutan - 1,
        },
      });

      if (prevTask && prevTask.status !== 'DISETUJUI') {
        return errorResponse(
          `Alur kerja wajib berurutan. Anda tidak dapat memulai tugas ke-${task.urutan} sebelum tugas ke-${prevTask.urutan} ("${prevTask.judulTugas}") disetujui oleh Kepala Sekolah.`,
          400
        );
      }
    }

    // 2. Validasi Anti-Loncat: Pastikan staf tidak sedang mengerjakan tugas lain yang belum tuntas
    const runningTask = await prisma.tugasTambahan.findFirst({
      where: {
        tenantId: task.tenantId,
        roleJabatan: task.roleJabatan,
        status: 'SEDANG_DIKERJAKAN',
        id: { not: task.id },
      },
    });

    if (runningTask) {
      return errorResponse(
        `Anda sedang mengerjakan tugas ke-${runningTask.urutan} ("${runningTask.judulTugas}"). Selesaikan dan laporkan tugas tersebut terlebih dahulu sebelum membuka tugas lain.`,
        400
      );
    }

    const updated = await prisma.tugasTambahan.update({
      where: { id: task.id },
      data: {
        status: 'SEDANG_DIKERJAKAN',
        tanggalMulai: task.tanggalMulai || new Date(),
      },
    });

    return successResponse(
      updated,
      `Tugas ke-${task.urutan} ("${task.judulTugas}") resmi dimulai. Pastikan menyelesaikan hingga tuntas dan mengunggah bukti fisik.`
    );
  } catch (error) {
    return handleApiError(error);
  }
}
