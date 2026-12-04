import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';

// GET /api/alumni/stats
// Statistik mendalam Tracer Study (BMW - Bekerja, Melanjutkan, Wirausaha) untuk Akreditasi Vokasi
export async function GET(request: NextRequest) {
  try {
    const auth = authorize(request);
    const tenantId = auth.tenantId;

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const alumni = await prisma.alumni.findMany({
      where: { tenantId },
      include: {
        user: { select: { nama: true } },
      },
    });

    const total = alumni.length;
    let bekerja = 0;
    let kuliah = 0;
    let wirausaha = 0;
    let mencariKerja = 0;
    let belumMengisi = 0;

    const perTahunLulus: Record<number, { total: number; bekerja: number; kuliah: number; wirausaha: number }> = {};
    const topPerusahaan: Record<string, number> = {};
    const topKampus: Record<string, number> = {};
    const rentangGaji: Record<string, number> = {
      '< Rp 2.000.000': 0,
      'Rp 2.000.000 - Rp 4.000.000': 0,
      'Rp 4.000.000 - Rp 7.000.000': 0,
      '> Rp 7.000.000': 0,
    };

    alumni.forEach((a) => {
      // Kelompokkan status
      const status = (a.statusKarier || '').toUpperCase();
      if (status === 'BEKERJA') bekerja++;
      else if (status === 'MELANJUTKAN_KULIAH' || status === 'KULIAH') kuliah++;
      else if (status === 'WIRAUSAHA') wirausaha++;
      else if (status === 'MENCARI_KERJA') mencariKerja++;
      else belumMengisi++;

      // Kelompokkan tahun lulus
      const thn = a.tahunLulus;
      if (!perTahunLulus[thn]) {
        perTahunLulus[thn] = { total: 0, bekerja: 0, kuliah: 0, wirausaha: 0 };
      }
      perTahunLulus[thn].total++;
      if (status === 'BEKERJA') perTahunLulus[thn].bekerja++;
      if (status === 'MELANJUTKAN_KULIAH' || status === 'KULIAH') perTahunLulus[thn].kuliah++;
      if (status === 'WIRAUSAHA') perTahunLulus[thn].wirausaha++;

      // Top Perusahaan
      if (a.namaPerusahaan) {
        topPerusahaan[a.namaPerusahaan] = (topPerusahaan[a.namaPerusahaan] || 0) + 1;
      }

      // Top Kampus
      if (a.namaKampus) {
        topKampus[a.namaKampus] = (topKampus[a.namaKampus] || 0) + 1;
      }

      // Gaji
      if (a.penghasilan) {
        if (rentangGaji[a.penghasilan] !== undefined) {
          rentangGaji[a.penghasilan]++;
        }
      }
    });

    // Hitung persentase BMW terserap
    const terserap = bekerja + kuliah + wirausaha;
    const persenTerserap = total > 0 ? Math.round((terserap / total) * 100) : 0;

    return successResponse(
      {
        totalAlumni: total,
        persenTerserapDudiDanPendidikan: `${persenTerserap}%`,
        ringkasanBMW: {
          bekerja: { jumlah: bekerja, persen: total > 0 ? Math.round((bekerja / total) * 100) : 0 },
          melanjutkanKuliah: { jumlah: kuliah, persen: total > 0 ? Math.round((kuliah / total) * 100) : 0 },
          wirausaha: { jumlah: wirausaha, persen: total > 0 ? Math.round((wirausaha / total) * 100) : 0 },
          mencariKerja: { jumlah: mencariKerja, persen: total > 0 ? Math.round((mencariKerja / total) * 100) : 0 },
          belumIsiSurvei: belumMengisi,
        },
        distribusiTahunLulus: perTahunLulus,
        topMitraDudi: Object.entries(topPerusahaan)
          .map(([nama, jumlah]) => ({ nama, jumlah }))
          .sort((a, b) => b.jumlah - a.jumlah)
          .slice(0, 10),
        topPerguruanTinggi: Object.entries(topKampus)
          .map(([nama, jumlah]) => ({ nama, jumlah }))
          .sort((a, b) => b.jumlah - a.jumlah)
          .slice(0, 10),
        distribusiGaji: rentangGaji,
      },
      'Statistik Tracer Study akreditasi vokasi berhasil dihitung'
    );
  } catch (error) {
    return handleApiError(error);
  }
}
