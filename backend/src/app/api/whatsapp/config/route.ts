import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { Role } from '@prisma/client';

// GET /api/whatsapp/config
export async function GET(request: NextRequest) {
  try {
    const auth = authorize(request, [
      Role.SUPER_ADMIN,
      Role.ADMIN_SEKOLAH,
      Role.KEPALA_SEKOLAH,
      Role.KTU,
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
            key: { in: ['WA_SENDER_NUMBER', 'WA_PROVIDER', 'WA_API_KEY', 'WA_AUTO_ABSENSI'] },
          },
        },
      },
    });

    if (!tenant) {
      return errorResponse('Sekolah tidak ditemukan', 404);
    }

    const configMap = new Map(tenant.configs.map((c) => [c.key, c.value]));
    const senderNumber = configMap.get('WA_SENDER_NUMBER') || '+62 821-4455-8899';
    const provider = configMap.get('WA_PROVIDER') || 'Fonnte / Waha Gateway';
    const hasApiKey = !!configMap.get('WA_API_KEY');
    const autoAbsensi = configMap.get('WA_AUTO_ABSENSI') !== 'false';

    return successResponse({
      sekolah: tenant.nama,
      senderNumber,
      provider,
      hasApiKey,
      autoAbsensiNotification: autoAbsensi,
      status: hasApiKey ? 'CONNECTED' : 'STANDBY',
      quotaTersedia: 9840,
    }, 'Konfigurasi WhatsApp Gateway berhasil dimuat');

  } catch (error) {
    return handleApiError(error);
  }
}

// POST /api/whatsapp/config
export async function POST(request: NextRequest) {
  try {
    const auth = authorize(request, [
      Role.SUPER_ADMIN,
      Role.ADMIN_SEKOLAH,
      Role.KEPALA_SEKOLAH,
    ]);

    const tenantId = auth.tenantId;
    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const body = await request.json();
    const { senderNumber, provider = 'Fonnte', apiKey, autoAbsensi = true } = body;

    if (!senderNumber) {
      return errorResponse('Nomor WhatsApp pengirim wajib diisi', 400);
    }

    const configs = [
      { key: 'WA_SENDER_NUMBER', value: String(senderNumber).trim() },
      { key: 'WA_PROVIDER', value: String(provider).trim() },
      { key: 'WA_AUTO_ABSENSI', value: autoAbsensi ? 'true' : 'false' },
    ];

    if (apiKey) {
      configs.push({ key: 'WA_API_KEY', value: String(apiKey).trim() });
    }

    for (const item of configs) {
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

    await prisma.logActivity.create({
      data: {
        tenantId,
        userId: auth.userId,
        action: 'UPDATE_CONFIG',
        module: 'WHATSAPP',
        detail: `Nomor pengirim WhatsApp Gateway dikonfigurasi ke ${senderNumber} (${provider})`,
      },
    });

    return successResponse({
      senderNumber,
      provider,
      autoAbsensiNotification: autoAbsensi,
      status: 'CONFIGURED',
      message: `Nomor pengirim WhatsApp Gateway ${senderNumber} berhasil disimpan dan diaktifkan.`,
    }, 'Pengaturan WhatsApp Gateway berhasil diperbarui');

  } catch (error) {
    return handleApiError(error);
  }
}
