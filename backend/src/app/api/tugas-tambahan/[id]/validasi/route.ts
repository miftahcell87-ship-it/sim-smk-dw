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
      include: { gtk: true },
    });

    if (!task) {
      return errorResponse('Tugas tambahan tidak ditemukan', 404);
    }

    const body = await request.json();
    const { status, nilaiSkor, catatanValidasi } = body;

    const validStatus = status?.toUpperCase();
    if (!['DISETUJUI', 'PERLU_REVISI'].includes(validStatus)) {
      return errorResponse('Status validasi harus "DISETUJUI" atau "PERLU_REVISI".', 400);
    }

    const skor = nilaiSkor !== undefined ? Math.min(100, Math.max(0, parseFloat(nilaiSkor))) : 90.0;
    const validatorName = auth.nama || 'Kepala Sekolah';

    if (validStatus === 'DISETUJUI') {
      // 1. Update tugas ini menjadi DISETUJUI
      const updated = await prisma.tugasTambahan.update({
        where: { id: task.id },
        data: {
          status: 'DISETUJUI',
          nilaiSkor: skor,
          catatanValidasi: catatanValidasi || 'Hasil pengerjaan dan bukti fisik telah diperiksa serta memenuhi standar mutu sekolah.',
          divalidasiOleh: validatorName,
          tanggalValidasi: new Date(),
        },
      });

      // 2. OTOMATIS BUKA KUNCI TUGAS BERIKUTNYA (Urutan + 1)
      const nextTask = await prisma.tugasTambahan.findFirst({
        where: {
          tenantId: task.tenantId,
          roleJabatan: task.roleJabatan,
          urutan: task.urutan + 1,
        },
      });

      let nextTaskUnlocked = false;
      if (nextTask && nextTask.status === 'TERKUNCI') {
        await prisma.tugasTambahan.update({
          where: { id: nextTask.id },
          data: { status: 'TERBUKA' },
        });
        nextTaskUnlocked = true;
      }

      // 3. Sinkronisasi ke Riwayat GtkKinerja jika gtkId terhubung
      if (task.gtkId) {
        try {
          await prisma.gtkKinerja.create({
            data: {
              tenantId: task.tenantId,
              gtkId: task.gtkId,
              tahunAjaran: task.tahunAjaran,
              semester: task.semester,
              sasaranKinerja: `Tugas Tambahan ${task.roleJabatan}: ${task.judulTugas}`,
              targetKinerja: task.targetOutput || 'Selesai 100% dan Tervalidasi',
              realisasi: task.laporanHasil || 'Tugas selesai dengan bukti fisik valid',
              nilai: skor,
              predikat: skor >= 90 ? 'Amat Baik' : (skor >= 80 ? 'Baik' : 'Cukup'),
              catatan: `Divalidasi oleh ${validatorName}: ${catatanValidasi || 'Memuaskan'}`,
              penilaiId: auth.userId,
            },
          });
        } catch (kErr) {
          console.warn('[SYNC-GTK-KINERJA-ERR]', kErr);
        }
      }

      return successResponse({
        task: updated,
        nextTaskUnlocked,
        nextTaskUrutan: nextTask ? nextTask.urutan : null,
        message: `Tugas ke-${task.urutan} ("${task.judulTugas}") resmi DISETUJUI dengan skor ${skor}. ${
          nextTaskUnlocked
            ? `Kunci tugas ke-${nextTask?.urutan} ("${nextTask?.judulTugas}") otomatis terbuka untuk staf bersangkutan.`
            : 'Seluruh urutan tugas pada bidang ini telah tuntas 100%!'
        }`,
      });
    } else {
      // PERLU REVISI
      const updated = await prisma.tugasTambahan.update({
        where: { id: task.id },
        data: {
          status: 'PERLU_REVISI',
          catatanValidasi: catatanValidasi || 'Mohon melengkapi kembali bukti fisik atau memperbaiki laporan hasil kegiatan.',
          divalidasiOleh: validatorName,
          tanggalValidasi: new Date(),
        },
      });

      return successResponse({
        task: updated,
        message: `Tugas ke-${task.urutan} ("${task.judulTugas}") dikembalikan dengan status PERLU REVISI. Staf dapat memperbaiki bukti atau laporan hasil.`,
      });
    }
  } catch (error) {
    return handleApiError(error);
  }
}

