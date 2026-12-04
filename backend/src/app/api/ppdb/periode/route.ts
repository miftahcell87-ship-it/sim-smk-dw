import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { Role } from '@prisma/client';

// GET /api/ppdb/periode (Publik & Admin)
export async function GET(request: NextRequest) {
  try {
    const { searchParams } = new URL(request.url);
    const tenantKode = searchParams.get('tenant') || 'SMK-DW-KROMENGAN';

    const tenant = await prisma.tenant.findUnique({
      where: { kode: tenantKode },
    });

    if (!tenant) {
      return errorResponse('Sekolah tidak ditemukan', 404);
    }

    // Ambil periode aktif
    const periodeAktif = await prisma.ppdbPeriode.findFirst({
      where: {
        tenantId: tenant.id,
        isActive: true,
      },
      include: {
        _count: {
          select: { pendaftar: true },
        },
      },
      orderBy: { createdAt: 'desc' },
    });

    // Ambil daftar jurusan / program keahlian yang dibuka
    const programKeahlian = await prisma.programKeahlian.findMany({
      where: { tenantId: tenant.id, isActive: true },
      select: { id: true, kode: true, nama: true, deskripsi: true },
    });

    return successResponse({
      sekolah: {
        id: tenant.id,
        nama: tenant.nama,
        kode: tenant.kode,
        npsn: tenant.npsn,
      },
      periode: periodeAktif ? {
        id: periodeAktif.id,
        tahunAjaran: periodeAktif.tahunAjaran,
        nama: periodeAktif.nama,
        tanggalMulai: periodeAktif.tanggalMulai,
        tanggalSelesai: periodeAktif.tanggalSelesai,
        kuotaTotal: periodeAktif.kuotaTotal || 200,
        totalPendaftar: periodeAktif._count.pendaftar,
        biayaPendaftaran: periodeAktif.biayaPendaftaran || 0,
        persyaratan: periodeAktif.persyaratan,
        isOpen: new Date() >= periodeAktif.tanggalMulai && new Date() <= periodeAktif.tanggalSelesai,
      } : {
        id: 'DEMO-PPDB-2026',
        tahunAjaran: '2026/2027',
        nama: 'Penerimaan Peserta Didik Baru Gelombang 1',
        tanggalMulai: new Date().toISOString(),
        tanggalSelesai: new Date(Date.now() + 60 * 24 * 60 * 60 * 1000).toISOString(),
        kuotaTotal: 250,
        totalPendaftar: 42,
        biayaPendaftaran: 0,
        persyaratan: 'Fotokopi Ijazah/SKL SMP/MTs, Kartu Keluarga, Akta Kelahiran, Pas Foto 3x4 (3 lembar)',
        isOpen: true,
      },
      programKeahlian: programKeahlian.length > 0 ? programKeahlian : [
        { kode: 'TBSM', nama: 'Teknik Bisnis Sepeda Motor', singkatan: 'TSM' },
        { kode: 'TKJ', nama: 'Teknik Komputer dan Jaringan', singkatan: 'TKJ' },
      ],
    }, 'Informasi Periode PPDB berhasil dimuat');

  } catch (error) {
    return handleApiError(error);
  }
}

// POST /api/ppdb/periode (Admin & Pimpinan)
export async function POST(request: NextRequest) {
  try {
    const auth = authorize(request, [
      Role.SUPER_ADMIN,
      Role.ADMIN_SEKOLAH,
      Role.KEPALA_SEKOLAH,
      Role.WAKA_KESISWAAN,
    ]);

    const tenantId = auth.tenantId;
    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const body = await request.json();
    const { tahunAjaran, nama, tanggalMulai, tanggalSelesai, kuotaTotal, biayaPendaftaran, persyaratan, isActive } = body;

    if (!tahunAjaran || !nama || !tanggalMulai || !tanggalSelesai) {
      return errorResponse('tahunAjaran, nama, tanggalMulai, dan tanggalSelesai wajib diisi', 400);
    }

    // Jika diaktifkan, nonaktifkan periode lain di tenant ini
    if (isActive) {
      await prisma.ppdbPeriode.updateMany({
        where: { tenantId, isActive: true },
        data: { isActive: false },
      });
    }

    const periode = await prisma.ppdbPeriode.create({
      data: {
        tenantId,
        tahunAjaran,
        nama,
        tanggalMulai: new Date(tanggalMulai),
        tanggalSelesai: new Date(tanggalSelesai),
        kuotaTotal: kuotaTotal ? parseInt(kuotaTotal) : null,
        biayaPendaftaran: biayaPendaftaran ? parseFloat(biayaPendaftaran) : null,
        persyaratan,
        isActive: isActive !== false,
      },
    });

    return successResponse(periode, 'Periode PPDB berhasil dibuat', 201);
  } catch (error) {
    return handleApiError(error);
  }
}
