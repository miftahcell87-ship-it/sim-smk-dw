import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { Role } from '@prisma/client';

// GET /api/ktu/surat-masuk
export async function GET(request: NextRequest) {
  try {
    const auth = authorize(request, [
      Role.SUPER_ADMIN,
      Role.ADMIN_SEKOLAH,
      Role.KEPALA_SEKOLAH,
      Role.KTU,
      Role.STAF_TU,
      Role.GURU,
    ]);

    const tenantId = auth.tenantId;
    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const suratMasukList = await prisma.surat.findMany({
      where: {
        tenantId,
        jenis: 'MASUK',
      },
      include: {
        disposisi: true,
      },
      orderBy: { tanggal: 'desc' },
      take: 100,
    });

    return successResponse(suratMasukList, 'Buku agenda surat masuk berhasil diambil');

  } catch (error) {
    return handleApiError(error);
  }
}

// POST /api/ktu/surat-masuk
export async function POST(request: NextRequest) {
  try {
    const auth = authorize(request, [
      Role.SUPER_ADMIN,
      Role.ADMIN_SEKOLAH,
      Role.KTU,
      Role.STAF_TU,
      Role.GURU,
    ]);

    const tenantId = auth.tenantId;
    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const body = await request.json();
    const { nomorSurat, tanggal, dari, perihal, lampiran, sifat = 'BIASA' } = body;

    if (!nomorSurat || !dari || !perihal) {
      return errorResponse('Nomor surat, pengirim (dari), dan perihal wajib diisi', 400);
    }

    const surat = await prisma.surat.create({
      data: {
        tenantId,
        jenis: 'MASUK',
        nomorSurat: nomorSurat.trim(),
        tanggal: tanggal ? new Date(tanggal) : new Date(),
        dari: dari.trim(),
        perihal: perihal.trim(),
        lampiran: lampiran || null,
        sifat,
        status: 'TERDAFTAR',
        dibuatOleh: auth.userId,
      },
    });

    return successResponse(surat, 'Surat masuk berhasil dicatat ke buku agenda verbal', 201);

  } catch (error) {
    return handleApiError(error);
  }
}
