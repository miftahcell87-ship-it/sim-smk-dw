import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { Role } from '@prisma/client';

// GET /api/laporan/export
export async function GET(request: NextRequest) {
  try {
    const auth = authorize(request, [
      Role.SUPER_ADMIN,
      Role.ADMIN_SEKOLAH,
      Role.KEPALA_SEKOLAH,
      Role.BENDAHARA,
      Role.KTU,
      Role.WAKA_KURIKULUM,
      Role.WAKA_KESISWAAN,
      Role.WAKA_SARPRAS,
    ]);

    const tenantId = auth.tenantId;
    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const { searchParams } = new URL(request.url);
    const jenisLaporan = searchParams.get('jenis') || 'REKAP_EKSEKUTIF';

    const tenant = await prisma.tenant.findUnique({
      where: { id: tenantId },
    });

    if (!tenant) {
      return errorResponse('Sekolah tidak ditemukan', 404);
    }

    const [
      totalSiswa,
      totalGtk,
      totalRombel,
      totalKasMasuk,
      totalKasKeluar,
      totalPelanggaran,
      totalBukuPerpus,
      totalServisTefa,
    ] = await Promise.all([
      prisma.siswa.count({ where: { tenantId } }),
      prisma.gtk.count({ where: { tenantId } }),
      prisma.rombel.count({ where: { tenantId } }),
      prisma.transaksi.aggregate({ where: { tenantId, jenis: 'MASUK' }, _sum: { jumlah: true } }),
      prisma.transaksi.aggregate({ where: { tenantId, jenis: 'KELUAR' }, _sum: { jumlah: true } }),
      prisma.pelanggaran.count({ where: { tenantId } }),
      prisma.perpusBuku.count({ where: { tenantId } }),
      prisma.bengkelServis.count({ where: { tenantId } }),
    ]);

    const kasMasuk = totalKasMasuk._sum.jumlah || 0;
    const kasKeluar = totalKasKeluar._sum.jumlah || 0;
    const saldoKas = kasMasuk - kasKeluar;

    const dataEksekutif = {
      institusi: {
        nama: tenant.nama,
        npsn: tenant.npsn,
        alamat: tenant.alamat,
        tanggalCetak: new Date().toLocaleDateString('id-ID', { day: 'numeric', month: 'long', year: 'numeric' }),
      },
      jenisLaporan,
      ringkasanData: {
        pesertaDidik: totalSiswa,
        guruDanStaf: totalGtk,
        rombonganBelajar: totalRombel,
        bukuKoleksiPerpus: totalBukuPerpus,
        servisMotorTefa: totalServisTefa,
        pelanggaranTertangani: totalPelanggaran,
      },
      keuanganKasUmum: {
        totalPemasukan: kasMasuk,
        totalPengeluaran: kasKeluar,
        saldoAkhir: saldoKas,
      },
      formatTersedia: ['PDF_RESMI', 'EXCEL_XLSX', 'CSV_DAPODIK'],
    };

    return successResponse(dataEksekutif, 'Laporan komprehensif eksekutif sekolah berhasil di-generate');

  } catch (error) {
    return handleApiError(error);
  }
}
