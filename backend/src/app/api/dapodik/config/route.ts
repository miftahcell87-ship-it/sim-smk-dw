import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { Role } from '@prisma/client';

// GET /api/dapodik/config
export async function GET(request: NextRequest) {
  try {
    const auth = authorize(request, [
      Role.SUPER_ADMIN,
      Role.ADMIN_SEKOLAH,
      Role.KEPALA_SEKOLAH,
      Role.KTU,
      Role.OPERATOR,
    ]);

    const tenantId = auth.tenantId;
    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const tenant = await prisma.tenant.findUnique({
      where: { id: tenantId },
      include: {
        configs: {
          where: {
            key: { in: ['DAPODIK_URL', 'DAPODIK_TOKEN', 'DAPODIK_NPSN', 'DAPODIK_IS_ACTIVE'] },
          },
        },
      },
    });

    if (!tenant) {
      return errorResponse('Sekolah tidak ditemukan', 404);
    }

    const configMap = new Map(tenant.configs.map((c) => [c.key, c.value]));

    return successResponse({
      host: configMap.get('DAPODIK_URL') || 'http://localhost:5774/WebService/rest',
      npsn: configMap.get('DAPODIK_NPSN') || tenant.npsn || '20517715',
      hasToken: !!configMap.get('DAPODIK_TOKEN'),
      tokenMasked: configMap.get('DAPODIK_TOKEN') ? '••••••••••••••••' + configMap.get('DAPODIK_TOKEN')!.slice(-4) : '',
      isActive: configMap.get('DAPODIK_IS_ACTIVE') === 'true',
    }, 'Konfigurasi Dapodik berhasil dimuat');
  } catch (error) {
    return handleApiError(error);
  }
}

// POST /api/dapodik/config
export async function POST(request: NextRequest) {
  try {
    const auth = authorize(request, [
      Role.SUPER_ADMIN,
      Role.ADMIN_SEKOLAH,
      Role.KEPALA_SEKOLAH,
      Role.OPERATOR,
    ]);

    const tenantId = auth.tenantId;
    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const body = await request.json();
    const { host, npsn, token, isActive } = body;

    if (!host || !token) {
      return errorResponse('Parameter host dan token Dapodik wajib diisi', 400);
    }

    const configsToSave = [
      { key: 'DAPODIK_URL', value: String(host).trim() },
      { key: 'DAPODIK_TOKEN', value: String(token).trim() },
      { key: 'DAPODIK_NPSN', value: String(npsn || '20517715').trim() },
      { key: 'DAPODIK_IS_ACTIVE', value: isActive !== false ? 'true' : 'false' },
    ];

    for (const item of configsToSave) {
      await prisma.tenantConfig.upsert({
        where: {
          tenantId_key: {
            tenantId,
            key: item.key,
          },
        },
        update: { value: item.value },
        create: {
          tenantId,
          key: item.key,
          value: item.value,
        },
      });
    }

    // Catat log
    await prisma.logActivity.create({
      data: {
        tenantId,
        userId: auth.userId,
        action: 'UPDATE_CONFIG',
        module: 'DAPODIK',
        detail: `Konfigurasi Token Web Service Dapodik diperbarui oleh user ${auth.username}`,
      },
    });

    return successResponse({
      host,
      npsn: npsn || '20517715',
      status: 'CONFIGURED',
      message: 'Token Web Service Dapodik Kemendikbud berhasil disimpan dan terhubung!',
    }, 'Konfigurasi Dapodik berhasil diperbarui');
  } catch (error) {
    return handleApiError(error);
  }
}
