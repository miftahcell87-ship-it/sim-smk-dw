import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { Role } from '@prisma/client';

// GET /api/akademik/rapor
export async function GET(request: NextRequest) {
  try {
    const auth = authorize(request);
    const tenantId = auth.tenantId;

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const { searchParams } = new URL(request.url);
    let targetSiswaId = searchParams.get('siswaId');
    const tahunAjaran = searchParams.get('tahunAjaran') || '2024/2025';
    const semester = parseInt(searchParams.get('semester') || '1', 10);

    // Jika SISWA, otomatis gunakan data dirinya
    if (auth.role === Role.SISWA) {
      const siswa = await prisma.siswa.findFirst({
        where: { userId: auth.userId },
      });
      if (!siswa) {
        return errorResponse('Data siswa tidak ditemukan', 404);
      }
      targetSiswaId = siswa.id;
    }

    if (!targetSiswaId) {
      const firstSiswa = await prisma.siswa.findFirst({
        where: { tenantId, isActive: true },
        orderBy: { namaLengkap: 'asc' },
        select: { id: true },
      });
      if (!firstSiswa) {
        return successResponse({
          siswa: null,
          nilai: [],
          rapor: null,
          attendanceSummary: { hadir: 0, sakit: 0, izin: 0, alpa: 0 },
        }, 'Belum ada data siswa aktif');
      }
      targetSiswaId = firstSiswa.id;
    }

    // Ambil data siswa
    const siswa = await prisma.siswa.findUnique({
      where: { id: targetSiswaId },
      include: {
        rombel: true,
      },
    });

    if (!siswa) {
      return errorResponse('Siswa tidak ditemukan', 404);
    }

    // Ambil nilai seluruh mapel
    const nilaiList = await prisma.nilai.findMany({
      where: {
        tenantId,
        siswaId: targetSiswaId,
        tahunAjaran,
        semester,
      },
      include: {
        mapel: true,
      },
      orderBy: { mapel: { nama: 'asc' } },
    });

    // Ambil catatan rapor tersimpan jika ada
    const raporRecord = await prisma.rapor.findUnique({
      where: {
        tenantId_siswaId_tahunAjaran_semester: {
          tenantId,
          siswaId: targetSiswaId,
          tahunAjaran,
          semester,
        },
      },
    });

    // Hitung absensi semester ini dari AbsensiHarianSiswa
    const absensiStats = await prisma.absensiHarianSiswa.groupBy({
      by: ['status'],
      where: {
        tenantId,
        siswaId: targetSiswaId,
      },
      _count: { status: true },
    });

    const attendanceSummary = {
      hadir: absensiStats.find((s: any) => s.status === 'HADIR')?._count.status || 0,
      sakit: absensiStats.find((s: any) => s.status === 'SAKIT')?._count.status || 0,
      izin: absensiStats.find((s: any) => s.status === 'IZIN')?._count.status || 0,
      alpa: absensiStats.find((s: any) => s.status === 'ALPA')?._count.status || 0,
    };

    // Hitung rata-rata nilai
    const totalNilai = nilaiList.reduce((acc, curr) => acc + (curr.nilaiAngka || 0), 0);
    const rataRata = nilaiList.length > 0 ? parseFloat((totalNilai / nilaiList.length).toFixed(2)) : 0;

    // Format capaian kompetensi per mapel (Kurikulum Merdeka)
    const mapelScores = nilaiList.map((item) => {
      const angka = item.nilaiAngka || 0;
      let predikat = 'D';
      let capaian = 'Perlu bimbingan lebih lanjut dalam memahami materi pembelajaran.';

      if (angka >= 90) {
        predikat = 'A';
        capaian = 'Menunjukkan penguasaan yang sangat baik dalam seluruh capaian pembelajaran.';
      } else if (angka >= 80) {
        predikat = 'B';
        capaian = 'Menunjukkan penguasaan yang baik dalam capaian pembelajaran.';
      } else if (angka >= 70) {
        predikat = 'C';
        capaian = 'Cukup memahami kompetensi dasar, perlu peningkatan latihan soal.';
      }

      return {
        id: item.id,
        mapelId: item.mapelId,
        kodeMapel: item.mapel.kode,
        namaMapel: item.mapel.nama,
        kelompok: item.mapel.kelompok ?? 'A',
        kkm: 75,
        nilaiAngka: angka,
        predikat,
        capaianKompetensi: item.deskripsi || capaian,
      };
    });

    return successResponse({
      siswa: {
        id: siswa.id,
        namaLengkap: siswa.namaLengkap,
        nis: siswa.nis,
        nisn: siswa.nisn,
        rombel: siswa.rombel?.nama ?? '-',
        tingkat: siswa.rombel?.tingkat ?? 10,
        jurusan: siswa.rombel?.nama ?? 'SMK SAS',
      },
      periode: {
        tahunAjaran,
        semester,
        semesterLabel: semester === 1 ? 'Ganjil' : 'Genap',
      },
      akademik: {
        rataRata,
        totalMapel: mapelScores.length,
        mapelScores,
      },
      kehadiran: {
        hadir: raporRecord?.totalHadir ?? attendanceSummary.hadir,
        sakit: raporRecord?.totalSakit ?? attendanceSummary.sakit,
        izin: raporRecord?.totalIzin ?? attendanceSummary.izin,
        alpa: raporRecord?.totalAlpa ?? attendanceSummary.alpa,
      },
      catatan: {
        waliKelas: raporRecord?.catatanWaliKelas || 'Tingkatkan terus prestasi dan kedisiplinan belajar.',
        kepsek: raporRecord?.catatanKepsek || 'Tetap semangat menggapai cita-cita di era industri 4.0.',
        statusNaik: raporRecord?.statusNaik || 'NAIK KELAS',
      },
    }, 'Data e-Rapor Kurikulum Merdeka berhasil diambil');

  } catch (error) {
    return handleApiError(error);
  }
}

// POST /api/akademik/rapor (Wali Kelas / Kurikulum finalisasi Rapor)
export async function POST(request: NextRequest) {
  try {
    const auth = authorize(request, [
      Role.SUPER_ADMIN,
      Role.ADMIN_SEKOLAH,
      Role.WAKA_KURIKULUM,
      Role.WALI_KELAS,
    ]);

    const tenantId = auth.tenantId;
    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const body = await request.json();
    const {
      siswaId,
      tahunAjaran = '2024/2025',
      semester = 1,
      catatanWaliKelas,
      catatanKepsek,
      statusNaik = 'NAIK KELAS',
      totalHadir,
      totalSakit,
      totalIzin,
      totalAlpa,
      nilaiRataRata,
    } = body;

    if (!siswaId) {
      return errorResponse('siswaId wajib ditentukan', 400);
    }

    const rapor = await prisma.rapor.upsert({
      where: {
        tenantId_siswaId_tahunAjaran_semester: {
          tenantId,
          siswaId,
          tahunAjaran,
          semester: Number(semester),
        },
      },
      update: {
        catatanWaliKelas,
        catatanKepsek,
        statusNaik,
        totalHadir: totalHadir !== undefined ? Number(totalHadir) : undefined,
        totalSakit: totalSakit !== undefined ? Number(totalSakit) : undefined,
        totalIzin: totalIzin !== undefined ? Number(totalIzin) : undefined,
        totalAlpa: totalAlpa !== undefined ? Number(totalAlpa) : undefined,
        nilaiRataRata: nilaiRataRata !== undefined ? parseFloat(nilaiRataRata) : undefined,
      },
      create: {
        tenantId,
        siswaId,
        tahunAjaran,
        semester: Number(semester),
        catatanWaliKelas,
        catatanKepsek,
        statusNaik,
        totalHadir: Number(totalHadir || 0),
        totalSakit: Number(totalSakit || 0),
        totalIzin: Number(totalIzin || 0),
        totalAlpa: Number(totalAlpa || 0),
        nilaiRataRata: Number(nilaiRataRata || 0),
      },
    });

    return successResponse(rapor, 'e-Rapor berhasil difinalisasi dan disimpan');

  } catch (error) {
    return handleApiError(error);
  }
}
