import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { marketplaceProdukSchema, validateBody } from '@/lib/validators';

// GET /api/marketplace/produk
export async function GET(request: NextRequest) {
  try {
    const auth = authorize(request);
    const tenantId = auth.tenantId;

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const { searchParams } = new URL(request.url);
    const search = searchParams.get('q');

    const where: any = {
      tenantId,
      status: 'AKTIF',
    };

    if (search) {
      where.nama = { contains: search, mode: 'insensitive' };
    }

    const produkList = await prisma.marketplaceProduk.findMany({
      where,
      include: {
        toko: { select: { id: true, nama: true, deskripsi: true } },
        kategori: true,
        foto: true,
      },
      orderBy: { createdAt: 'desc' },
      take: 50,
    });

    return successResponse(produkList, 'Etalase karya dan produk kreatif siswa SMK SAS berhasil dimuat');

  } catch (error) {
    return handleApiError(error);
  }
}

// POST /api/marketplace/produk
export async function POST(request: NextRequest) {
  try {
    const auth = authorize(request);
    const tenantId = auth.tenantId;

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const body = await request.json();
    const { nama, deskripsi, harga, stok, kategoriId } = validateBody(marketplaceProdukSchema, body);

    // Cari atau buat Toko Siswa untuk user ini
    let toko = await prisma.marketplaceToko.findFirst({
      where: { tenantId, pemilikId: auth.userId },
    });

    if (!toko) {
      toko = await prisma.marketplaceToko.create({
        data: {
          tenantId,
          pemilikId: auth.userId,
          nama: `Toko Siswa Kreatif (${auth.nama})`,
          deskripsi: 'Unit Usaha Kewirausahaan & Kreativitas Siswa SMK SAS',
        },
      });
    }

    const produk = await prisma.marketplaceProduk.create({
      data: {
        tenantId,
        tokoId: toko.id,
        nama,
        deskripsi: deskripsi || null,
        harga,
        stok,
        kategoriId: kategoriId || null,
        status: 'AKTIF',
      },
      include: {
        toko: true,
      },
    });

    return successResponse(produk, 'Produk karya siswa berhasil dipublikasikan di Marketplace Sekolah', 201);

  } catch (error) {
    return handleApiError(error);
  }
}
