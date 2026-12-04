import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { Role } from '@prisma/client';

// GET /api/tefa/laporan-omset
// Rekapitulasi omset, performa keuangan, dan jam praktek TEFA
export async function GET(request: NextRequest) {
  try {
    const auth = authorize(request, [
      Role.SUPER_ADMIN,
      Role.ADMIN_SEKOLAH,
      Role.KEPALA_SEKOLAH,
      Role.WAKA_HUMAS,
      Role.WAKA_SARPRAS,
      Role.WAKA_KURIKULUM,
      Role.BENDAHARA,
      Role.KTU,
      Role.KAPROG_TSM,
      Role.KAPROG_TKJ,
      Role.KEPALA_BENGKEL,
      Role.GURU,
    ]);
    const tenantId = auth.tenantId;

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const { searchParams } = new URL(request.url);
    const unitId = searchParams.get('unitId');

    const unitWhere: any = { tenantId, isActive: true };
    if (unitId) unitWhere.id = unitId;

    const units = await prisma.tefaUnit.findMany({
      where: unitWhere,
      include: {
        pesanan: true,
      },
    });

    let totalOmsetKeseluruhan = 0;
    let totalPesananSelesai = 0;
    let totalPesananAktif = 0;

    const ringkasanPerUnit = units.map((u) => {
      let omsetUnit = 0;
      let orderSelesai = 0;
      let orderAktif = 0;
      const statusCounts: Record<string, number> = {};

      u.pesanan.forEach((p) => {
        statusCounts[p.status] = (statusCounts[p.status] || 0) + 1;
        if (p.status === 'SELESAI' || p.status === 'DIAMBIL_LUNAS') {
          omsetUnit += p.totalBiaya || 0;
          orderSelesai += 1;
        } else if (p.status !== 'DIBATALKAN') {
          orderAktif += 1;
        }
      });

      totalOmsetKeseluruhan += omsetUnit;
      totalPesananSelesai += orderSelesai;
      totalPesananAktif += orderAktif;

      return {
        unitId: u.id,
        namaUnit: u.nama,
        bidang: u.bidang,
        penanggungJawab: u.penanggungJawab,
        totalPesanan: u.pesanan.length,
        orderSelesai,
        orderAktif,
        omsetUnit,
        statusCounts,
      };
    });

    return successResponse(
      {
        totalOmset: totalOmsetKeseluruhan,
        totalPesananSelesai,
        totalPesananAktif,
        totalUnitTefa: units.length,
        perUnit: ringkasanPerUnit,
        tanggalGenerate: new Date().toISOString(),
      },
      'Laporan omset dan performa TEFA berhasil diambil'
    );
  } catch (error) {
    return handleApiError(error);
  }
}
