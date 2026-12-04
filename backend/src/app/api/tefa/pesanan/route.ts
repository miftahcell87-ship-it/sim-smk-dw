import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { tefaPesananCreateSchema, validateBody } from '@/lib/validators';
import { Role } from '@prisma/client';

const TEFA_CREATE_ROLES: Role[] = [
  Role.SUPER_ADMIN,
  Role.ADMIN_SEKOLAH,
  Role.KEPALA_SEKOLAH,
  Role.WAKA_SARPRAS,
  Role.WAKA_HUMAS,
  Role.BENDAHARA,
  Role.KTU,
  Role.KEPALA_BENGKEL,
  Role.KAPROG_TSM,
  Role.KAPROG_TKJ,
  Role.TEKNISI_LABORAN,
  Role.GURU,
];

// GET /api/tefa/pesanan
// Ambil daftar work order / pesanan TEFA
export async function GET(request: NextRequest) {
  try {
    const auth = authorize(request);
    const tenantId = auth.tenantId;

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const { searchParams } = new URL(request.url);
    const unitId = searchParams.get('unitId');
    const status = searchParams.get('status');
    const search = searchParams.get('search');

    const whereClause: any = { tenantId };

    if (unitId) {
      whereClause.unitId = unitId;
    }

    if (status) {
      whereClause.status = status;
    }

    if (search) {
      whereClause.OR = [
        { pelanggan: { contains: search, mode: 'insensitive' } },
        { telepon: { contains: search, mode: 'insensitive' } },
        { itemPesanan: { contains: search, mode: 'insensitive' } },
      ];
    }

    const pesananList = await prisma.tefaPesanan.findMany({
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
      orderBy: { tanggalMasuk: 'desc' },
      take: 100,
    });

    return successResponse(pesananList, 'Daftar pesanan/work order TEFA berhasil diambil');
  } catch (error) {
    return handleApiError(error);
  }
}

// POST /api/tefa/pesanan
// Buat work order / pesanan TEFA baru (khusus staf/guru/TEFA)
export async function POST(request: NextRequest) {
  try {
    const auth = authorize(request, TEFA_CREATE_ROLES);
    const tenantId = auth.tenantId;

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const body = await request.json();
    const {
      unitId,
      pelanggan,
      telepon,
      itemPesanan,
      totalBiaya,
      siswaIds,
      guruId,
      tanggalTarget,
      catatan,
    } = validateBody(tefaPesananCreateSchema, body);

    // Pastikan unit valid dan sesuai tenant, atau cari unit default bengkel TBSM
    let targetUnitId = unitId;
    if (!targetUnitId) {
      let unit = await prisma.tefaUnit.findFirst({
        where: { tenantId, bidang: { contains: 'TBSM', mode: 'insensitive' } },
      });
      if (!unit) {
        unit = await prisma.tefaUnit.findFirst({ where: { tenantId } });
      }
      if (!unit) {
        unit = await prisma.tefaUnit.create({
          data: {
            tenantId,
            nama: 'TEFA Bengkel Motor TBSM (Dharma Wanita Motor)',
            bidang: 'TBSM',
            deskripsi: 'Teaching Factory Bengkel Servis & Perawatan Motor Resmi',
          },
        });
      }
      targetUnitId = unit.id;
    }

    const pesanan = await prisma.tefaPesanan.create({
      data: {
        tenantId,
        unitId: targetUnitId,
        pelanggan: pelanggan.trim(),
        telepon: telepon ? telepon.trim() : null,
        itemPesanan: itemPesanan.trim(),
        totalBiaya: Number.isFinite(totalBiaya) ? totalBiaya : 0,
        siswaIds: Array.isArray(siswaIds) ? siswaIds.join(',') : siswaIds || null,
        guruId: guruId || auth.userId,
        status: 'BARU',
        tanggalMasuk: new Date(),
        tanggalTarget: tanggalTarget ? new Date(tanggalTarget) : null,
        catatan: catatan || null,
      },
      include: {
        unit: {
          select: { id: true, nama: true, bidang: true },
        },
      },
    });

    return successResponse(pesanan, 'Work order TEFA berhasil dibuat', 201);
  } catch (error) {
    return handleApiError(error);
  }
}
