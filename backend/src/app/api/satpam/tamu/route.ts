import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { Role } from '@prisma/client';

// GET /api/satpam/tamu
export async function GET(request: NextRequest) {
  try {
    const auth = authorize(request, [
      Role.SUPER_ADMIN,
      Role.ADMIN_SEKOLAH,
      Role.SATPAM,
      Role.KEPALA_SEKOLAH,
      Role.KTU,
    ]);

    const tenantId = auth.tenantId;
    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const visitors = await prisma.satpamVisitor.findMany({
      where: { tenantId },
      orderBy: { jamMasuk: 'desc' },
      take: 50,
    });

    return successResponse(visitors, 'Buku tamu gerbang satpam berhasil dimuat');

  } catch (error) {
    return handleApiError(error);
  }
}

// POST /api/satpam/tamu
export async function POST(request: NextRequest) {
  try {
    const auth = authorize(request, [
      Role.SUPER_ADMIN,
      Role.ADMIN_SEKOLAH,
      Role.SATPAM,
    ]);

    const tenantId = auth.tenantId;
    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const body = await request.json();
    const { nama, nik, instansi, keperluan, bertemu, foto, kartuVisitor } = body;

    if (!nama || !keperluan) {
      return errorResponse('Nama tamu dan keperluan wajib diisi', 400);
    }

    const badgeNo = kartuVisitor || `VISITOR-${Math.floor(10 + Math.random() * 90)}`;

    const visitor = await prisma.satpamVisitor.create({
      data: {
        tenantId,
        nama: nama.trim(),
        nik: nik || null,
        instansi: instansi || 'Umum / Wali Murid',
        keperluan: keperluan.trim(),
        bertemu: bertemu || 'Kepala Sekolah / Tata Usaha',
        foto: foto || null,
        kartuVisitor: badgeNo,
        jamMasuk: new Date(),
        petugasId: auth.userId,
      },
    });

    return successResponse(visitor, 'Tamu berhasil dicatat dan badge visitor diterbitkan', 201);

  } catch (error) {
    return handleApiError(error);
  }
}
