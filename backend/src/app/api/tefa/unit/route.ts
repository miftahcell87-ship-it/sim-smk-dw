import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { Role } from '@prisma/client';

// GET /api/tefa/unit (Daftar Unit Usaha TEFA Sekolah)
export async function GET(request: NextRequest) {
  try {
    const auth = authorize(request);
    const tenantId = auth.tenantId;

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    let units = await prisma.tefaUnit.findMany({
      where: { tenantId, isActive: true },
      include: {
        _count: {
          select: { produk: true, pesanan: true },
        },
      },
      orderBy: { createdAt: 'asc' },
    });

    // Inisialisasi unit usaha default jika belum ada
    if (units.length === 0) {
      await prisma.tefaUnit.createMany({
        data: [
          {
            tenantId,
            nama: 'TEFA Bengkel Motor TBSM (Dharma Wanita Motor)',
            bidang: 'OTOMOTIF_SEPEDA_MOTOR',
            deskripsi: 'Unit produksi servis berkala, tune-up, ganti oli, dan overhaul sepeda motor pelanggan umum dan warga sekolah.',
            penanggungJawab: 'Bambang Irawan, S.T. (Kepala Bengkel TBSM)',
            isActive: true,
          },
          {
            tenantId,
            nama: 'TEFA IT Solution & Networking TKJ',
            bidang: 'TEKNOLOGI_INFORMASI',
            deskripsi: 'Jasa servis laptop/PC, perakitan komputer, instalasi OS, dan pemasangan jaringan WiFi kantor/sekolah.',
            penanggungJawab: 'Dian Permana, S.Kom. (Kepala Lab Komputer)',
            isActive: true,
          },
        ],
      });

      units = await prisma.tefaUnit.findMany({
        where: { tenantId, isActive: true },
        include: {
          _count: {
            select: { produk: true, pesanan: true },
          },
        },
      });
    }

    return successResponse(units, 'Daftar unit usaha TEFA sekolah berhasil diambil');

  } catch (error) {
    return handleApiError(error);
  }
}

// POST /api/tefa/unit (Tambah Unit TEFA Baru)
export async function POST(request: NextRequest) {
  try {
    const auth = authorize(request, [
      Role.SUPER_ADMIN,
      Role.ADMIN_SEKOLAH,
      Role.KEPALA_SEKOLAH,
      Role.WAKA_SARPRAS,
    ]);

    const tenantId = auth.tenantId;
    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const body = await request.json();
    const { nama, bidang, deskripsi, penanggungJawab } = body;

    if (!nama) {
      return errorResponse('Nama unit TEFA wajib diisi', 400);
    }

    const unit = await prisma.tefaUnit.create({
      data: {
        tenantId,
        nama: nama.trim(),
        bidang: bidang || 'UMUM',
        deskripsi: deskripsi || null,
        penanggungJawab: penanggungJawab || null,
        isActive: true,
      },
    });

    return successResponse(unit, 'Unit TEFA berhasil ditambahkan', 201);

  } catch (error) {
    return handleApiError(error);
  }
}
