import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize, hashPassword } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { Role } from '@prisma/client';

// GET /api/admin-sekolah/users/[id]
export async function GET(
  request: NextRequest,
  { params }: { params: Promise<{ id: string }> }
) {
  try {
    const auth = authorize(request, [Role.SUPER_ADMIN, Role.ADMIN_SEKOLAH, Role.KEPALA_SEKOLAH]);
    const { id } = await params;

    const user = await prisma.user.findUnique({
      where: { id },
      include: {
        siswa: true,
        gtk: true,
        orangTua: true,
        ewalletAkun: true,
      },
    });

    if (!user) {
      return errorResponse('User tidak ditemukan', 404);
    }

    if (auth.role !== Role.SUPER_ADMIN && user.tenantId !== auth.tenantId) {
      return errorResponse('Akses ditolak: User dari sekolah lain', 403);
    }

    return successResponse(user, 'Data user berhasil diambil');

  } catch (error) {
    return handleApiError(error);
  }
}

// PUT /api/admin-sekolah/users/[id]
export async function PUT(
  request: NextRequest,
  { params }: { params: Promise<{ id: string }> }
) {
  try {
    const auth = authorize(request, [Role.SUPER_ADMIN, Role.ADMIN_SEKOLAH]);
    const { id } = await params;
    const body = await request.json();
    const { nama, email, role, isActive, password } = body;

    const user = await prisma.user.findUnique({ where: { id } });
    if (!user) {
      return errorResponse('User tidak ditemukan', 404);
    }

    if (auth.role !== Role.SUPER_ADMIN && user.tenantId !== auth.tenantId) {
      return errorResponse('Akses ditolak: User dari sekolah lain', 403);
    }

    const updateData: any = {};
    if (nama) updateData.nama = nama;
    if (email !== undefined) updateData.email = email;
    if (role && Object.values(Role).includes(role)) updateData.role = role;
    if (isActive !== undefined) updateData.isActive = isActive;
    if (password) {
      updateData.password = await hashPassword(password);
    }

    const updated = await prisma.user.update({
      where: { id },
      data: updateData,
      select: {
        id: true,
        username: true,
        nama: true,
        email: true,
        role: true,
        isActive: true,
        updatedAt: true,
      },
    });

    await prisma.logActivity.create({
      data: {
        tenantId: user.tenantId,
        userId: auth.userId,
        action: 'UPDATE_USER',
        module: 'USER_MANAGEMENT',
        detail: `Mengubah data user ${updated.username}`,
        ipAddress: request.headers.get('x-forwarded-for') || 'unknown',
      },
    });

    return successResponse(updated, 'Data user berhasil diupdate');

  } catch (error) {
    return handleApiError(error);
  }
}

// DELETE /api/admin-sekolah/users/[id] (Soft delete)
export async function DELETE(
  request: NextRequest,
  { params }: { params: Promise<{ id: string }> }
) {
  try {
    const auth = authorize(request, [Role.SUPER_ADMIN, Role.ADMIN_SEKOLAH]);
    const { id } = await params;

    const user = await prisma.user.findUnique({ where: { id } });
    if (!user) {
      return errorResponse('User tidak ditemukan', 404);
    }

    if (auth.role !== Role.SUPER_ADMIN && user.tenantId !== auth.tenantId) {
      return errorResponse('Akses ditolak: User dari sekolah lain', 403);
    }

    const updated = await prisma.user.update({
      where: { id },
      data: { isActive: false },
    });

    return successResponse(updated, 'User berhasil dinonaktifkan');

  } catch (error) {
    return handleApiError(error);
  }
}
