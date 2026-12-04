import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { Role } from '@prisma/client';
import { getWibDateString } from '@/lib/date-wib';

const ALLOWED_ROLES: Role[] = [
  Role.SUPER_ADMIN,
  Role.ADMIN_SEKOLAH,
  Role.KEPALA_SEKOLAH,
  Role.WAKA_KURIKULUM,
  Role.WAKA_KESISWAAN,
  Role.WAKA_SARPRAS,
  Role.WAKA_HUMAS,
  Role.KTU,
];

// GET /api/executive/program-kerja?bidang=KURIKULUM&status=SELESAI&search=supervisi
export async function GET(request: NextRequest) {
  try {
    const auth = authorize(request, ALLOWED_ROLES);
    const { searchParams } = new URL(request.url);

    let tenantId = auth.tenantId;
    if (auth.role === Role.SUPER_ADMIN) {
      tenantId = searchParams.get('tenantId') || request.headers.get('x-tenant-id') || tenantId;
    }

    if (!tenantId) {
      const firstTenant = await prisma.tenant.findFirst();
      if (!firstTenant) return errorResponse('Tenant ID tidak ditemukan', 400);
      tenantId = firstTenant.id;
    }

    const bidang = searchParams.get('bidang');
    const status = searchParams.get('status');
    const search = searchParams.get('search');

    const whereClause: any = { tenantId };

    if (bidang && bidang !== 'SEMUA') {
      whereClause.bidang = {
        equals: bidang.toUpperCase(),
        mode: 'insensitive',
      };
    }

    if (status && status !== 'SEMUA') {
      whereClause.status = status.toUpperCase();
    }

    if (search && search.trim() !== '') {
      whereClause.OR = [
        { program: { contains: search, mode: 'insensitive' } },
        { kegiatan: { contains: search, mode: 'insensitive' } },
        { target: { contains: search, mode: 'insensitive' } },
        { pic: { contains: search, mode: 'insensitive' } },
      ];
    }

    const programs = await prisma.programKerja.findMany({
      where: whereClause,
      orderBy: [{ updatedAt: 'desc' }, { createdAt: 'desc' }],
    });

    // Summary counts for this filter context
    const totalCount = programs.length;
    const selesaiCount = programs.filter((p) => p.status === 'SELESAI').length;
    const prosesCount = programs.filter((p) => p.status === 'PROSES').length;
    const belumCount = programs.filter((p) => p.status === 'BELUM' || p.status === 'RENCANA').length;
    const percent = totalCount > 0 ? Math.round((selesaiCount / totalCount) * 100) : 0;

    return successResponse({
      summary: {
        total: totalCount,
        selesai: selesaiCount,
        proses: prosesCount,
        belum: belumCount,
        percent,
      },
      programs: programs.map((p) => ({
        id: p.id,
        bidang: p.bidang,
        program: p.program,
        kegiatan: p.kegiatan || '',
        sasaran: p.sasaran || '',
        target: p.target || '',
        anggaran: p.anggaran || 0,
        pic: p.pic || 'Penanggung Jawab',
        deadline: p.deadline ? getWibDateString(p.deadline) : null,
        status: p.status,
        hasil: p.hasil || '',
        kendala: p.kendala || '',
        evaluasi: p.evaluasi || '',
        tindakLanjut: p.tindakLanjut || '',
        updatedAt: p.updatedAt.toISOString(),
      })),
    }, 'Data Program Kerja berhasil dimuat');
  } catch (error) {
    return handleApiError(error);
  }
}

// POST /api/executive/program-kerja
// Tambah Program Kerja Baru
export async function POST(request: NextRequest) {
  try {
    const auth = authorize(request, ALLOWED_ROLES);
    let tenantId = auth.tenantId;

    if (!tenantId) {
      const firstTenant = await prisma.tenant.findFirst();
      if (!firstTenant) return errorResponse('Tenant ID tidak ditemukan', 400);
      tenantId = firstTenant.id;
    }

    const body = await request.json();
    const { bidang, program, kegiatan, sasaran, target, pic, deadline, status, anggaran } = body;

    if (!bidang || !program) {
      return errorResponse('Bidang Waka dan Nama Program wajib diisi', 400);
    }

    const validStatus = ['SELESAI', 'PROSES', 'BELUM', 'RENCANA'].includes(status?.toUpperCase())
      ? status.toUpperCase()
      : 'RENCANA';

    const newProgram = await prisma.programKerja.create({
      data: {
        tenantId,
        tahunAjaran: body.tahunAjaran || '2026/2027',
        bidang: bidang.toUpperCase(),
        program,
        kegiatan: kegiatan || null,
        sasaran: sasaran || null,
        target: target || null,
        anggaran: anggaran ? parseFloat(anggaran) : null,
        pic: pic || auth.nama || 'Waka',
        deadline: deadline ? new Date(deadline) : null,
        status: validStatus,
      },
    });

    return successResponse(newProgram, 'Program Kerja berhasil ditambahkan', 201);
  } catch (error) {
    return handleApiError(error);
  }
}

// PATCH /api/executive/program-kerja
// Update status / detail Program Kerja
export async function PATCH(request: NextRequest) {
  try {
    const auth = authorize(request, ALLOWED_ROLES);
    let tenantId = auth.tenantId;

    if (!tenantId) {
      const firstTenant = await prisma.tenant.findFirst();
      if (!firstTenant) return errorResponse('Tenant ID tidak ditemukan', 400);
      tenantId = firstTenant.id;
    }

    const body = await request.json();
    const { id, status, hasil, kendala, evaluasi, tindakLanjut, program, kegiatan, target, pic } = body;

    if (!id) {
      return errorResponse('ID Program Kerja wajib disertakan', 400);
    }

    const existing = await prisma.programKerja.findFirst({
      where: { id, tenantId },
    });

    if (!existing) {
      return errorResponse('Program Kerja tidak ditemukan', 404);
    }

    const updateData: any = {};
    if (status) {
      const s = status.toUpperCase();
      if (['SELESAI', 'PROSES', 'BELUM', 'RENCANA'].includes(s)) {
        updateData.status = s;
      }
    }

    if (hasil !== undefined) updateData.hasil = hasil;
    if (kendala !== undefined) updateData.kendala = kendala;
    if (evaluasi !== undefined) updateData.evaluasi = evaluasi;
    if (tindakLanjut !== undefined) updateData.tindakLanjut = tindakLanjut;
    if (program !== undefined) updateData.program = program;
    if (kegiatan !== undefined) updateData.kegiatan = kegiatan;
    if (target !== undefined) updateData.target = target;
    if (pic !== undefined) updateData.pic = pic;

    const updated = await prisma.programKerja.update({
      where: { id },
      data: updateData,
    });

    return successResponse(updated, 'Status & progress Program Kerja berhasil diperbarui');
  } catch (error) {
    return handleApiError(error);
  }
}

// DELETE /api/executive/program-kerja
export async function DELETE(request: NextRequest) {
  try {
    const auth = authorize(request, ALLOWED_ROLES);
    const { searchParams } = new URL(request.url);
    const id = searchParams.get('id');

    if (!id) {
      return errorResponse('ID Program Kerja wajib disertakan', 400);
    }

    let tenantId = auth.tenantId;
    if (!tenantId) {
      const firstTenant = await prisma.tenant.findFirst();
      if (!firstTenant) return errorResponse('Tenant ID tidak ditemukan', 400);
      tenantId = firstTenant.id;
    }

    const existing = await prisma.programKerja.findFirst({
      where: { id, tenantId },
    });

    if (!existing) {
      return errorResponse('Program Kerja tidak ditemukan', 404);
    }

    await prisma.programKerja.delete({
      where: { id },
    });

    return successResponse({ id }, 'Program Kerja berhasil dihapus');
  } catch (error) {
    return handleApiError(error);
  }
}

