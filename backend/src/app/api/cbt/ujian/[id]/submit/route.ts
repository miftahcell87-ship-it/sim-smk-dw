import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { Role } from '@prisma/client';

// POST /api/cbt/ujian/[id]/submit
export async function POST(
  request: NextRequest,
  { params }: { params: Promise<{ id: string }> }
) {
  try {
    const auth = authorize(request, [Role.SISWA]);
    const { id: ujianId } = await params;
    const body = await request.json();
    const { jawaban = {} } = body; // Map format: { [bankSoalId]: "A" | "B" | "C" | ... }

    const ujian = await prisma.ujian.findUnique({
      where: { id: ujianId },
      include: {
        soal: {
          include: { bankSoal: true },
        },
      },
    });

    if (!ujian) {
      return errorResponse('Ujian tidak ditemukan', 404);
    }

    let benar = 0;
    let salah = 0;
    let kosong = 0;
    const totalSoal = ujian.soal.length;

    ujian.soal.forEach((s) => {
      const kunci = s.bankSoal.jawabanBenar?.trim().toUpperCase();
      const userJawab = jawaban[s.bankSoalId]?.toString().trim().toUpperCase();

      if (!userJawab) {
        kosong++;
      } else if (userJawab === kunci) {
        benar++;
      } else {
        salah++;
      }
    });

    const nilaiTotal = totalSoal > 0 ? Math.round((benar / totalSoal) * 100) : 0;

    // Simpan atau perbarui hasil ujian CBT (mendukung transisi dari draft)
    const hasil = await prisma.ujianHasil.upsert({
      where: {
        ujianId_siswaId: {
          ujianId,
          siswaId: auth.userId,
        },
      },
      update: {
        jawaban: JSON.stringify(jawaban),
        nilaiTotal,
        benar,
        salah,
        kosong,
        selesaiAt: new Date(),
        status: 'SELESAI',
      },
      create: {
        ujianId,
        siswaId: auth.userId,
        jawaban: JSON.stringify(jawaban),
        nilaiTotal,
        benar,
        salah,
        kosong,
        mulaiAt: new Date(Date.now() - (ujian.durasi * 60 * 1000)),
        selesaiAt: new Date(),
        status: 'SELESAI',
      },
    });

    // Buat notifikasi hasil ujian
    await prisma.notification.create({
      data: {
        tenantId: ujian.tenantId,
        userId: auth.userId,
        title: `Ujian Selesai: ${ujian.judul}`,
        body: `Nilai Anda: ${nilaiTotal} (Benar: ${benar}, Salah: ${salah}, Kosong: ${kosong}).`,
        type: 'CBT',
      },
    });

    return successResponse({
      id: hasil.id,
      nilaiTotal,
      benar,
      salah,
      kosong,
      totalSoal,
      status: 'SELESAI',
    }, 'Ujian berhasil diselesaikan dan dinilai otomatis!');

  } catch (error) {
    return handleApiError(error);
  }
}
