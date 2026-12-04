import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize, hashPassword } from '@/lib/auth';
import { successResponse, errorResponse, paginatedResponse, handleApiError } from '@/lib/api-response';
import { Role } from '@prisma/client';

// GET /api/admin-sekolah/users
export async function GET(request: NextRequest) {
  try {
    const auth = authorize(request, [Role.SUPER_ADMIN, Role.ADMIN_SEKOLAH, Role.KEPALA_SEKOLAH]);

    // Jika bukan Super Admin, wajib tenantId sendiri
    const tenantId = auth.role === Role.SUPER_ADMIN 
      ? (request.nextUrl.searchParams.get('tenantId') || auth.tenantId) 
      : auth.tenantId;

    if (!tenantId) {
      return errorResponse('Tenant ID diperlukan', 400);
    }

    const { searchParams } = new URL(request.url);
    const page = Math.max(1, parseInt(searchParams.get('page') || '1'));
    const limit = Math.min(100, Math.max(1, parseInt(searchParams.get('limit') || '20')));
    const skip = (page - 1) * limit;
    const search = searchParams.get('q') || searchParams.get('search');
    const roleFilter = searchParams.get('role') as Role | null;

    const where: any = { tenantId };

    if (roleFilter && Object.values(Role).includes(roleFilter)) {
      where.role = roleFilter;
    }

    if (search) {
      where.OR = [
        { nama: { contains: search, mode: 'insensitive' } },
        { username: { contains: search, mode: 'insensitive' } },
        { email: { contains: search, mode: 'insensitive' } },
      ];
    }

    const [users, total] = await Promise.all([
      prisma.user.findMany({
        where,
        skip,
        take: limit,
        orderBy: { createdAt: 'desc' },
        select: {
          id: true,
          username: true,
          nama: true,
          email: true,
          avatar: true,
          role: true,
          isActive: true,
          lastLogin: true,
          createdAt: true,
        },
      }),
      prisma.user.count({ where }),
    ]);

    return paginatedResponse(users, total, page, limit, 'Daftar pengguna berhasil diambil');

  } catch (error) {
    return handleApiError(error);
  }
}

// POST /api/admin-sekolah/users
export async function POST(request: NextRequest) {
  try {
    const auth = authorize(request, [Role.SUPER_ADMIN, Role.ADMIN_SEKOLAH]);

    const tenantId = auth.role === Role.SUPER_ADMIN
      ? (request.nextUrl.searchParams.get('tenantId') || auth.tenantId)
      : auth.tenantId;

    if (!tenantId) {
      return errorResponse('Tenant ID diperlukan', 400);
    }

    const body = await request.json();
    const { username, password, nama, email, role } = body;

    if (!username || !password || !nama || !role) {
      return errorResponse('Username, password, nama, dan role wajib diisi', 400);
    }

    if (!Object.values(Role).includes(role)) {
      return errorResponse('Role tidak valid', 400);
    }

    if (role === Role.SUPER_ADMIN && auth.role !== Role.SUPER_ADMIN) {
      return errorResponse('Hanya Super Admin yang dapat membuat Super Admin', 403);
    }

    // Cek apakah username sudah dipakai di sekolah ini
    const existing = await prisma.user.findFirst({
      where: { tenantId, username },
    });

    if (existing) {
      return errorResponse('Username sudah digunakan di sekolah ini', 409);
    }

    const hashedPassword = await hashPassword(password);

    const newUser = await prisma.user.create({
      data: {
        tenantId,
        username,
        password: hashedPassword,
        nama,
        email: email || null,
        role: role as Role,
      },
      select: {
        id: true,
        username: true,
        nama: true,
        email: true,
        role: true,
        isActive: true,
        createdAt: true,
      },
    });

    // Otomatis buat e-wallet untuk akun user
    try {
      await prisma.ewalletAkun.create({
        data: {
          tenantId,
          userId: newUser.id,
          saldo: 0,
        },
      });
    } catch (e) {
      console.warn('Ewallet init warning:', e);
    }

    await prisma.logActivity.create({
      data: {
        tenantId,
        userId: auth.userId,
        action: 'CREATE_USER',
        module: 'USER_MANAGEMENT',
        detail: `Membuat user ${newUser.username} dengan role ${newUser.role}`,
        ipAddress: request.headers.get('x-forwarded-for') || 'unknown',
      },
    });

    return successResponse(newUser, 'User baru berhasil dibuat', 201);

  } catch (error) {
    return handleApiError(error);
  }
}
