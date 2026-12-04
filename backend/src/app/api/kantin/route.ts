import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { z } from 'zod';

const orderSchema = z.object({
  kantinId: z.string().min(1, 'ID kantin wajib diisi'),
  items: z.array(z.object({
    menuId: z.string().min(1),
    jumlah: z.number().int().positive(),
  })).min(1, 'Minimal pesan 1 item menu'),
  catatan: z.string().optional(),
});

// GET /api/kantin
export async function GET(request: NextRequest) {
  try {
    const auth = authorize(request);
    const tenantId = auth.tenantId;

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const [kantinList, menuList, orderTerakhir] = await Promise.all([
      prisma.kantin.findMany({
        where: { tenantId, isActive: true },
        include: {
          menu: { where: { isAvailable: true } },
        },
      }),
      prisma.kantinMenu.findMany({
        where: { isAvailable: true, kantin: { tenantId, isActive: true } },
        orderBy: { kategori: 'asc' },
      }),
      prisma.kantinOrder.findMany({
        where: { tenantId, pembeliId: auth.userId },
        include: {
          items: { include: { menu: true } },
          kantin: { select: { nama: true } },
        },
        orderBy: { createdAt: 'desc' },
        take: 5,
      }),
    ]);

    return successResponse({
      stands: kantinList,
      menuSehat: menuList,
      pesananSaya: orderTerakhir,
    }, 'Katalog menu kantin sehat & stand sekolah berhasil dimuat');
  } catch (error) {
    return handleApiError(error);
  }
}

// POST /api/kantin - Buat pesanan makanan sehat (Pre-Order / Cashless)
export async function POST(request: NextRequest) {
  try {
    const auth = authorize(request);
    const tenantId = auth.tenantId;

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const json = await request.json();
    const body = orderSchema.parse(json);

    // Verifikasi kantin milik tenant ini
    const kantin = await prisma.kantin.findFirst({
      where: { id: body.kantinId, tenantId, isActive: true },
    });
    if (!kantin) {
      return errorResponse('Stand kantin tidak ditemukan di sekolah ini', 404);
    }

    // Ambil data menu untuk hitung total (scoped ke kantinId/tenantId)
    const menuIds = body.items.map((i: any) => i.menuId);
    const menus = await prisma.kantinMenu.findMany({
      where: { id: { in: menuIds }, kantinId: kantin.id },
    });

    let totalHarga = 0;
    const itemsData = body.items.map((item: any) => {
      const menu = menus.find((m: any) => m.id === item.menuId);
      const harga = menu ? menu.harga : 0;
      const subtotal = harga * item.jumlah;
      totalHarga += subtotal;
      return {
        menuId: item.menuId,
        jumlah: item.jumlah,
        subtotal,
      };
    });

    // Buat pesanan transaksi kantin
    const newOrder = await prisma.kantinOrder.create({
      data: {
        tenantId,
        kantinId: body.kantinId,
        pembeliId: auth.userId,
        totalHarga,
        metodeBayar: 'E_WALLET',
        status: 'SELESAI',
        items: {
          create: itemsData,
        },
      },
      include: {
        items: { include: { menu: true } },
        kantin: true,
      },
    });

    return successResponse(newOrder, 'Pesanan kantin berhasil dibuat', 201);
  } catch (error) {
    return handleApiError(error);
  }
}
