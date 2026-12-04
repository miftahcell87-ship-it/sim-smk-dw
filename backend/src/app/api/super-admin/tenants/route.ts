import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, paginatedResponse, handleApiError } from '@/lib/api-response';
import { tenantCreateSchema, validateBody } from '@/lib/validators';
import { Role } from '@prisma/client';

// GET /api/super-admin/tenants
export async function GET(request: NextRequest) {
  try {
    authorize(request, [Role.SUPER_ADMIN]);

    const { searchParams } = new URL(request.url);
    const page = Math.max(1, parseInt(searchParams.get('page') || '1'));
    const limit = Math.min(100, Math.max(1, parseInt(searchParams.get('limit') || '20')));
    const skip = (page - 1) * limit;
    const search = searchParams.get('q') || searchParams.get('search');

    const where: any = {};
    if (search) {
      where.OR = [
        { nama: { contains: search, mode: 'insensitive' } },
        { kode: { contains: search, mode: 'insensitive' } },
        { npsn: { contains: search, mode: 'insensitive' } },
        { kota: { contains: search, mode: 'insensitive' } },
      ];
    }

    const [tenants, total] = await Promise.all([
      prisma.tenant.findMany({
        where,
        skip,
        take: limit,
        orderBy: { createdAt: 'desc' },
        include: {
          _count: {
            select: {
              users: true,
            },
          },
        },
      }),
      prisma.tenant.count({ where }),
    ]);

    return paginatedResponse(tenants, total, page, limit, 'Daftar sekolah berhasil diambil');

  } catch (error) {
    return handleApiError(error);
  }
}

// POST /api/super-admin/tenants
export async function POST(request: NextRequest) {
  try {
    const auth = authorize(request, [Role.SUPER_ADMIN]);
    const body = await request.json();
    const data = validateBody(tenantCreateSchema, body);

    const tenant = await prisma.tenant.create({
      data: {
        kode: data.kode.toUpperCase().trim(),
        nama: data.nama.trim(),
        npsn: data.npsn,
        alamat: data.alamat,
        kota: data.kota,
        provinsi: data.provinsi,
        telepon: data.telepon,
        email: data.email,
        website: data.website,
      },
    });

    // Catat log
    await prisma.logActivity.create({
      data: {
        tenantId: tenant.id,
        userId: auth.userId,
        action: 'CREATE_TENANT',
        module: 'SUPER_ADMIN',
        detail: `Super admin membuat sekolah baru: ${tenant.nama} (${tenant.kode})`,
        ipAddress: request.headers.get('x-forwarded-for') || 'unknown',
      },
    });

    return successResponse(tenant, 'Sekolah baru berhasil didaftarkan', 201);

  } catch (error) {
    return handleApiError(error);
  }
}
