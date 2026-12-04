import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { Role } from '@prisma/client';

// GET /api/ktu/surat-keluar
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

    const suratKeluarList = await prisma.surat.findMany({
      where: {
        tenantId,
        jenis: 'KELUAR',
      },
      orderBy: { tanggal: 'desc' },
      take: 100,
    });

    return successResponse(suratKeluarList, 'Buku agenda surat keluar berhasil diambil');

  } catch (error) {
    return handleApiError(error);
  }
}

// POST /api/ktu/surat-keluar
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
    const { tujuan, perihal, isi, lampiran, sifat = 'BIASA', templateId } = body;

    if (!tujuan || !perihal) {
      return errorResponse('Tujuan surat dan perihal wajib diisi', 400);
    }

    // Auto-generate nomor agenda verbal surat keluar
    const countKeluar = await prisma.surat.count({
      where: { tenantId, jenis: 'KELUAR' },
    });
    const nomorVerbal = `421.5/${(countKeluar + 1).toString().padStart(3, '0')}/SMK-SAS/${new Date().getFullYear()}`;

    const surat = await prisma.surat.create({
      data: {
        tenantId,
        jenis: 'KELUAR',
        nomorSurat: nomorVerbal,
        tanggal: new Date(),
        dari: 'SMK SAS Terpadu Teknologi',
        tujuan: tujuan.trim(),
        perihal: perihal.trim(),
        isi: isi || null,
        lampiran: lampiran || null,
        sifat,
        status: 'TERKIRIM',
        dibuatOleh: auth.userId,
        templateId: templateId || null,
      },
    });

    return successResponse(surat, 'Surat keluar berhasil dibuat dan nomor agenda verbal diterbitkan', 201);

  } catch (error) {
    return handleApiError(error);
  }
}
