import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { Role } from '@prisma/client';

// GET /api/cbt/ujian/[id]/analisis (Analisis Butir Soal & Statistik Nilai Ujian)
export async function GET(
  request: NextRequest,
  { params }: { params: Promise<{ id: string }> }
) {
  try {
    const auth = authorize(request, [
      Role.SUPER_ADMIN,
      Role.ADMIN_SEKOLAH,
      Role.KEPALA_SEKOLAH,
      Role.WAKA_KURIKULUM,
      Role.GURU,
      Role.WALI_KELAS,
    ]);

    const { id: ujianId } = await params;

    const ujian = await prisma.ujian.findUnique({
      where: { id: ujianId },
      include: {
        soal: {
          orderBy: { urutan: 'asc' },
          include: { bankSoal: true },
        },
        hasil: {
          orderBy: { nilaiTotal: 'desc' },
        },
      },
    });

    if (!ujian) {
      return errorResponse('Ujian tidak ditemukan', 404);
    }

    const hasilList = ujian.hasil;
    const totalPeserta = hasilList.length;
    const selesaiList = hasilList.filter((h) => h.status === 'SELESAI');
    const totalSelesai = selesaiList.length;

    // Hitung rata-rata, nilai tertinggi, dan terendah
    let totalNilai = 0;
    let nilaiTertinggi = 0;
    let nilaiTerendah = totalSelesai > 0 ? 100 : 0;
    const kkm = ujian.nilaiMinimum || 75;
    let lulusKkmCount = 0;

    selesaiList.forEach((h) => {
      const score = h.nilaiTotal || 0;
      totalNilai += score;
      if (score > nilaiTertinggi) nilaiTertinggi = score;
      if (score < nilaiTerendah) nilaiTerendah = score;
      if (score >= kkm) lulusKkmCount++;
    });

    const rataRataNilai = totalSelesai > 0 ? Math.round((totalNilai / totalSelesai) * 10) / 10 : 0;
    const persenKelulusan = totalSelesai > 0 ? Math.round((lulusKkmCount / totalSelesai) * 100) : 0;

    // Analisis Butir Soal
    const butirSoalAnalisis = ujian.soal.map((s) => {
      const kunci = s.bankSoal.jawabanBenar?.toUpperCase() || '';
      let benarCount = 0;
      let salahCount = 0;
      let kosongCount = 0;
      const distribusiOpsi: Record<string, number> = { A: 0, B: 0, C: 0, D: 0, E: 0 };

      selesaiList.forEach((h) => {
        if (!h.jawaban) {
          kosongCount++;
          return;
        }

        try {
          const jwbMap = JSON.parse(h.jawaban);
          const userJawab = (jwbMap[s.bankSoalId] || jwbMap[s.id] || '').toString().toUpperCase();

          if (!userJawab) {
            kosongCount++;
          } else {
            if (distribusiOpsi[userJawab] !== undefined) {
              distribusiOpsi[userJawab]++;
            }
            if (userJawab === kunci) {
              benarCount++;
            } else {
              salahCount++;
            }
          }
        } catch {
          kosongCount++;
        }
      });

      const persentaseBenar = totalSelesai > 0 ? Math.round((benarCount / totalSelesai) * 100) : 0;
      let tingkatKesulitan = 'SEDANG';
      if (persentaseBenar >= 75) tingkatKesulitan = 'MUDAH';
      else if (persentaseBenar < 40) tingkatKesulitan = 'SULIT';

      return {
        id: s.id,
        bankSoalId: s.bankSoalId,
        urutan: s.urutan,
        pertanyaan: s.bankSoal.pertanyaan,
        kunciJawaban: kunci,
        bobot: s.bankSoal.bobot,
        benarCount,
        salahCount,
        kosongCount,
        persentaseBenar,
        tingkatKesulitan,
        distribusiOpsi,
      };
    });

    // Peringkat Siswa
    // Ambil nama user siswa
    const siswaIds = hasilList.map((h) => h.siswaId);
    const users = await prisma.user.findMany({
      where: { id: { in: siswaIds } },
      select: { id: true, nama: true, username: true },
    });
    const userMap = new Map(users.map((u) => [u.id, u]));

    const peringkatSiswa = selesaiList.map((h, idx) => {
      const u = userMap.get(h.siswaId);
      const durasiMenit = h.mulaiAt && h.selesaiAt
        ? Math.round((new Date(h.selesaiAt).getTime() - new Date(h.mulaiAt).getTime()) / 60000)
        : null;

      return {
        peringkat: idx + 1,
        siswaId: h.siswaId,
        nama: u?.nama || u?.username || 'Siswa',
        nilai: h.nilaiTotal || 0,
        benar: h.benar || 0,
        salah: h.salah || 0,
        kosong: h.kosong || 0,
        durasiPengerjaanMenit: durasiMenit,
        statusLulus: (h.nilaiTotal || 0) >= kkm ? 'LULUS' : 'REMIDI',
        selesaiAt: h.selesaiAt,
      };
    });

    return successResponse({
      ujian: {
        id: ujian.id,
        judul: ujian.judul,
        jenis: ujian.jenis,
        kkm,
        durasi: ujian.durasi,
        totalSoal: ujian.soal.length,
      },
      statistikRingkasan: {
        totalPeserta,
        totalSelesai,
        lulusKkmCount,
        persenKelulusan,
        rataRataNilai,
        nilaiTertinggi,
        nilaiTerendah,
      },
      peringkatSiswa,
      analisisButirSoal: butirSoalAnalisis,
    }, 'Analisis butir soal dan statistik ujian berhasil dihitung');

  } catch (error) {
    return handleApiError(error);
  }
}
