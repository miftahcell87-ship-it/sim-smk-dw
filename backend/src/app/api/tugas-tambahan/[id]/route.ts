import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { Role } from '@prisma/client';

export async function PATCH(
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

    const existing = await prisma.tugasTambahan.findFirst({
      where: { id, tenantId: tenantId || undefined },
    });

    if (!existing) {
      return errorResponse('Tugas tambahan tidak ditemukan', 404);
    }

    const body = await request.json();
    const { judulTugas, deskripsi, targetOutput, deadline, bobotKpi, gtkId, status, urutan } = body;

    const updateData: any = {};
    if (judulTugas !== undefined) updateData.judulTugas = judulTugas;
    if (deskripsi !== undefined) updateData.deskripsi = deskripsi;
    if (targetOutput !== undefined) updateData.targetOutput = targetOutput;
    if (deadline !== undefined) updateData.deadline = deadline ? new Date(deadline) : null;
    if (bobotKpi !== undefined) updateData.bobotKpi = parseFloat(bobotKpi);
    if (gtkId !== undefined) updateData.gtkId = gtkId || null;
    if (urutan !== undefined) updateData.urutan = parseInt(urutan, 10);
    if (status !== undefined) updateData.status = status.toUpperCase();

    const updated = await prisma.tugasTambahan.update({
      where: { id },
      data: updateData,
    });

    return successResponse(updated, 'Detail tugas tambahan berhasil diperbarui');
  } catch (error) {
    return handleApiError(error);
  }
}

export async function DELETE(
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

    const existing = await prisma.tugasTambahan.findFirst({
      where: { id, tenantId: tenantId || undefined },
    });

    if (!existing) {
      return errorResponse('Tugas tambahan tidak ditemukan', 404);
    }

    await prisma.tugasTambahan.delete({
      where: { id },
    });

    return successResponse({ id }, `Tugas "${existing.judulTugas}" berhasil dihapus`);
  } catch (error) {
    return handleApiError(error);
  }
}

