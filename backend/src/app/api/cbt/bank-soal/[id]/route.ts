import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { Role } from '@prisma/client';

const BANK_SOAL_ALLOWED_ROLES: Role[] = [
  Role.SUPER_ADMIN,
  Role.ADMIN_SEKOLAH,
  Role.KEPALA_SEKOLAH,
  Role.WAKA_KURIKULUM,
  Role.GURU,
  Role.WALI_KELAS,
  Role.KAPROG_TSM,
  Role.KAPROG_TKJ,
];

// GET /api/cbt/bank-soal/[id] (khusus Guru & Akademik — cegah kebocoran kunci jawaban ke siswa)
export async function GET(
  request: NextRequest,
  { params }: { params: Promise<{ id: string }> }
) {
  try {
    const auth = authorize(request, BANK_SOAL_ALLOWED_ROLES);
    const tenantId = auth.tenantId;
    if (!tenantId && auth.role !== Role.SUPER_ADMIN) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }
    const { id } = await params;

    const soal = await prisma.bankSoal.findFirst({
      where: { id, tenantId: tenantId || undefined },
      include: {
        mapel: {
          select: { id: true, kode: true, nama: true },
        },
      },
    });

    if (!soal) {
      return errorResponse('Soal tidak ditemukan', 404);
    }

    return successResponse(soal, 'Detail soal berhasil dimuat');
  } catch (error) {
    return handleApiError(error);
  }
}

// PUT /api/cbt/bank-soal/[id]
export async function PUT(
  request: NextRequest,
  { params }: { params: Promise<{ id: string }> }
) {
  try {
    const auth = authorize(request, [
      Role.SUPER_ADMIN,
      Role.ADMIN_SEKOLAH,
      Role.WAKA_KURIKULUM,
      Role.GURU,
    ]);
    const tenantId = auth.tenantId;
    const { id } = await params;

    const body = await request.json();
    const {
      mapelId,
      pertanyaan,
      tipeSoal,
      opsiA,
      opsiB,
      opsiC,
      opsiD,
      opsiE,
      jawabanBenar,
      bobot,
      tingkat,
      pembahasan,
      kd,
    } = body;

    const existing = await prisma.bankSoal.findFirst({
      where: { id, tenantId: tenantId || undefined },
    });

    if (!existing) {
      return errorResponse('Soal tidak ditemukan', 404);
    }

    const updated = await prisma.bankSoal.update({
      where: { id },
      data: {
        mapelId: mapelId || undefined,
        pertanyaan: pertanyaan ? pertanyaan.trim() : undefined,
        tipeSoal: tipeSoal || undefined,
        opsiA: opsiA !== undefined ? opsiA : undefined,
        opsiB: opsiB !== undefined ? opsiB : undefined,
        opsiC: opsiC !== undefined ? opsiC : undefined,
        opsiD: opsiD !== undefined ? opsiD : undefined,
        opsiE: opsiE !== undefined ? opsiE : undefined,
        jawabanBenar: jawabanBenar ? jawabanBenar.toString().trim().toUpperCase() : undefined,
        bobot: bobot !== undefined ? parseFloat(bobot) : undefined,
        tingkat: tingkat || undefined,
        pembahasan: pembahasan !== undefined ? pembahasan : undefined,
        kd: kd !== undefined ? kd : undefined,
      },
      include: {
        mapel: {
          select: { id: true, kode: true, nama: true },
        },
      },
    });

    return successResponse(updated, 'Soal berhasil diperbarui');
  } catch (error) {
    return handleApiError(error);
  }
}

// DELETE /api/cbt/bank-soal/[id]
export async function DELETE(
  request: NextRequest,
  { params }: { params: Promise<{ id: string }> }
) {
  try {
    const auth = authorize(request, [
      Role.SUPER_ADMIN,
      Role.ADMIN_SEKOLAH,
      Role.WAKA_KURIKULUM,
      Role.GURU,
    ]);
    const tenantId = auth.tenantId;
    const { id } = await params;

    const existing = await prisma.bankSoal.findFirst({
      where: { id, tenantId: tenantId || undefined },
    });

    if (!existing) {
      return errorResponse('Soal tidak ditemukan', 404);
    }

    // Hapus relasi ke ujian_soal jika ada
    await prisma.ujianSoal.deleteMany({
      where: { bankSoalId: id },
    });

    await prisma.bankSoal.delete({
      where: { id },
    });

    return successResponse({ id }, 'Soal berhasil dihapus dari bank soal');
  } catch (error) {
    return handleApiError(error);
  }
}
