import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { Role } from '@prisma/client';

// GET /api/tefa/produk
// Ambil daftar produk dan jasa TEFA (bisa filter ?unitId=xxx)
export async function GET(request: NextRequest) {
  try {
    const auth = authorize(request);
    const tenantId = auth.tenantId;

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const { searchParams } = new URL(request.url);
    const unitId = searchParams.get('unitId');
    const jenis = searchParams.get('jenis');

    const whereClause: any = {
      unit: { tenantId },
      isActive: true,
    };

    if (unitId) {
      whereClause.unitId = unitId;
    }

    if (jenis) {
      whereClause.jenis = jenis;
    }

    const produkList = await prisma.tefaProdukJasa.findMany({
      where: whereClause,
      include: {
        unit: {
          select: {
            id: true,
            nama: true,
            bidang: true,
          },
        },
      },
      orderBy: { createdAt: 'desc' },
    });

    return successResponse(produkList, 'Daftar produk/jasa TEFA berhasil diambil');
  } catch (error) {
    return handleApiError(error);
  }
}

// POST /api/tefa/produk
// Tambah produk / jasa baru ke unit TEFA
export async function POST(request: NextRequest) {
  try {
    const auth = authorize(request, [
      Role.SUPER_ADMIN,
      Role.ADMIN_SEKOLAH,
      Role.KEPALA_SEKOLAH,
      Role.KEPALA_BENGKEL,
      Role.KAPROG_TSM,
      Role.KAPROG_TKJ,
      Role.TEKNISI_LABORAN,
      Role.GURU,
    ]);

    const tenantId = auth.tenantId;
    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const body = await request.json();
    const { unitId, nama, jenis = 'JASA', harga, deskripsi } = body;

    if (!unitId || !nama) {
      return errorResponse('Unit TEFA dan nama produk/jasa wajib diisi', 400);
    }

    // Pastikan unit milik tenant yang sesuai
    const unit = await prisma.tefaUnit.findFirst({
      where: { id: unitId, tenantId },
    });

    if (!unit) {
      return errorResponse('Unit TEFA tidak ditemukan atau tidak memiliki akses', 404);
    }

    const produk = await prisma.tefaProdukJasa.create({
      data: {
        unitId,
        nama: nama.trim(),
        jenis: jenis.toUpperCase(),
        harga: harga ? parseFloat(harga) : 0,
        deskripsi: deskripsi || null,
        isActive: true,
      },
      include: {
        unit: {
          select: { id: true, nama: true, bidang: true },
        },
      },
    });

    return successResponse(produk, 'Produk/jasa TEFA berhasil ditambahkan', 201);
  } catch (error) {
    return handleApiError(error);
  }
}
