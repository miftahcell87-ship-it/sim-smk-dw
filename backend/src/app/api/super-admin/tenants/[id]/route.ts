import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { tenantUpdateSchema, validateBody } from '@/lib/validators';
import { Role } from '@prisma/client';

// GET /api/super-admin/tenants/[id]
export async function GET(
  request: NextRequest,
  { params }: { params: Promise<{ id: string }> }
) {
  try {
    authorize(request, [Role.SUPER_ADMIN]);
    const { id } = await params;

    const tenant = await prisma.tenant.findUnique({
      where: { id },
      include: {
        configs: true,
        _count: {
          select: {
            users: true,
          },
        },
      },
    });

    if (!tenant) {
      return errorResponse('Sekolah tidak ditemukan', 404);
    }

    return successResponse(tenant, 'Data sekolah berhasil diambil');
  } catch (error) {
    return handleApiError(error);
  }
}

// PUT /api/super-admin/tenants/[id]
export async function PUT(
  request: NextRequest,
  { params }: { params: Promise<{ id: string }> }
) {
  try {
    const auth = authorize(request, [Role.SUPER_ADMIN]);
    const { id } = await params;
    const body = await request.json();
    const data = validateBody(tenantUpdateSchema, body);

    const updated = await prisma.tenant.update({
      where: { id },
      data: {
        ...(data.kode && { kode: data.kode.toUpperCase().trim() }),
        ...(data.nama && { nama: data.nama.trim() }),
        ...(data.npsn !== undefined && { npsn: data.npsn }),
        ...(data.alamat !== undefined && { alamat: data.alamat }),
        ...(data.kota !== undefined && { kota: data.kota }),
        ...(data.provinsi !== undefined && { provinsi: data.provinsi }),
        ...(data.telepon !== undefined && { telepon: data.telepon }),
        ...(data.email !== undefined && { email: data.email }),
        ...(data.website !== undefined && { website: data.website }),
      },
    });

    await prisma.logActivity.create({
      data: {
        tenantId: id,
        userId: auth.userId,
        action: 'UPDATE_TENANT',
        module: 'SUPER_ADMIN',
        detail: `Super admin mengupdate data sekolah ${updated.nama}`,
        ipAddress: request.headers.get('x-forwarded-for') || 'unknown',
      },
    });

    return successResponse(updated, 'Data sekolah berhasil diperbarui');
  } catch (error) {
    return handleApiError(error);
  }
}

// DELETE /api/super-admin/tenants/[id] (Soft delete / Deactivate)
export async function DELETE(
  request: NextRequest,
  { params }: { params: Promise<{ id: string }> }
) {
  try {
    const auth = authorize(request, [Role.SUPER_ADMIN]);
    const { id } = await params;

    const updated = await prisma.tenant.update({
      where: { id },
      data: { isActive: false },
    });

    await prisma.logActivity.create({
      data: {
        tenantId: id,
        userId: auth.userId,
        action: 'DEACTIVATE_TENANT',
        module: 'SUPER_ADMIN',
        detail: `Super admin menonaktifkan sekolah ${updated.nama}`,
        ipAddress: request.headers.get('x-forwarded-for') || 'unknown',
      },
    });

    return successResponse(updated, 'Sekolah berhasil dinonaktifkan');
  } catch (error) {
    return handleApiError(error);
  }
}
