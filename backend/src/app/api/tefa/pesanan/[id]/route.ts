import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { Role } from '@prisma/client';

// GET /api/tefa/pesanan/[id]
// Detail satu pesanan TEFA
export async function GET(
  request: NextRequest,
  { params }: { params: Promise<{ id: string }> }
) {
  try {
    const auth = authorize(request);
    const tenantId = auth.tenantId;
    const { id } = await params;

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const pesanan = await prisma.tefaPesanan.findFirst({
      where: { id, tenantId },
      include: {
        unit: true,
      },
    });

    if (!pesanan) {
      return errorResponse('Pesanan TEFA tidak ditemukan', 404);
    }

    return successResponse(pesanan, 'Detail pesanan TEFA berhasil diambil');
  } catch (error) {
    return handleApiError(error);
  }
}

const TEFA_STAFF_ROLES: Role[] = [
  Role.SUPER_ADMIN,
  Role.ADMIN_SEKOLAH,
  Role.KEPALA_SEKOLAH,
  Role.WAKA_SARPRAS,
  Role.WAKA_HUMAS,
  Role.BENDAHARA,
  Role.KTU,
  Role.KEPALA_BENGKEL,
  Role.KAPROG_TSM,
  Role.KAPROG_TKJ,
  Role.TEKNISI_LABORAN,
  Role.GURU,
];

// PATCH /api/tefa/pesanan/[id]
// Update status atau progress pengerjaan pesanan TEFA (khusus staf/guru/TEFA)
export async function PATCH(
  request: NextRequest,
  { params }: { params: Promise<{ id: string }> }
) {
  try {
    const auth = authorize(request, TEFA_STAFF_ROLES);
    const tenantId = auth.tenantId;
    const { id } = await params;

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const existing = await prisma.tefaPesanan.findFirst({
      where: { id, tenantId },
    });

    if (!existing) {
      return errorResponse('Pesanan TEFA tidak ditemukan', 404);
    }

    const body = await request.json();
    const { status, totalBiaya, siswaIds, guruId, catatan, tanggalSelesai } = body;

    const updateData: any = {};

    if (status) {
      const allowedStatus = [
        'BARU',
        'DIKERJAKAN_SISWA',
        'QC_GURU',
        'SELESAI',
        'DIAMBIL_LUNAS',
        'DIBATALKAN',
      ];
      if (!allowedStatus.includes(status)) {
        return errorResponse(
          `Status tidak valid. Pilihan: ${allowedStatus.join(', ')}`,
          400
        );
      }
      updateData.status = status;

      // Auto update tanggalSelesai jika status selesai/lunas
      if ((status === 'SELESAI' || status === 'DIAMBIL_LUNAS') && !existing.tanggalSelesai) {
        updateData.tanggalSelesai = tanggalSelesai ? new Date(tanggalSelesai) : new Date();
      }
    }

    if (totalBiaya !== undefined) {
      updateData.totalBiaya = parseFloat(totalBiaya);
    }

    if (siswaIds !== undefined) {
      updateData.siswaIds = Array.isArray(siswaIds) ? siswaIds.join(',') : siswaIds;
    }

    if (guruId !== undefined) {
      updateData.guruId = guruId;
    }

    if (catatan !== undefined) {
      updateData.catatan = catatan;
    }

    const updated = await prisma.tefaPesanan.update({
      where: { id },
      data: updateData,
      include: {
        unit: true,
      },
    });

    return successResponse(updated, 'Status pesanan TEFA berhasil diperbarui');
  } catch (error) {
    return handleApiError(error);
  }
}

// DELETE /api/tefa/pesanan/[id]
// Hapus pesanan TEFA (Admin only)
export async function DELETE(
  request: NextRequest,
  { params }: { params: Promise<{ id: string }> }
) {
  try {
    const auth = authorize(request, [
      Role.SUPER_ADMIN,
      Role.ADMIN_SEKOLAH,
      Role.KEPALA_SEKOLAH,
      Role.KEPALA_BENGKEL,
    ]);

    const tenantId = auth.tenantId;
    const { id } = await params;

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const existing = await prisma.tefaPesanan.findFirst({
      where: { id, tenantId },
    });

    if (!existing) {
      return errorResponse('Pesanan tidak ditemukan', 404);
    }

    await prisma.tefaPesanan.delete({
      where: { id },
    });

    return successResponse(null, 'Pesanan TEFA berhasil dihapus');
  } catch (error) {
    return handleApiError(error);
  }
}
