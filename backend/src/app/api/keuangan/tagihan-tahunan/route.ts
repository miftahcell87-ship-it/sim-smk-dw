import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { Role } from '@prisma/client';
import { FINANCE_STAFF_ROLES } from '@/lib/access-guard';

const DEFAULT_TAGIHAN_TAHUNAN_NOMINAL = 4500000;

export async function GET(request: NextRequest) {
  try {
    const auth = authorize(request, FINANCE_STAFF_ROLES);
    const tenantId = auth.tenantId;

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const { searchParams } = new URL(request.url);
    const tahunAjaran = searchParams.get('tahunAjaran') || '2025/2026';
    const targetSiswaId = searchParams.get('siswaId');

    const [targetCfg, siswaRecords, tagihanTransactions] = await Promise.all([
      prisma.tenantConfig.findUnique({
        where: { tenantId_key: { tenantId, key: 'TAGIHAN_TAHUNAN_NOMINAL' } },
      }),
      prisma.siswa.findMany({
        where: { tenantId, isActive: true },
        include: {
          rombel: { include: { programKeahlian: true } },
        },
        orderBy: { namaLengkap: 'asc' },
        take: 200,
      }),
      prisma.transaksi.findMany({
        where: { tenantId, kategori: 'TAGIHAN_TAHUNAN', jenis: 'MASUK' },
        orderBy: { tanggal: 'desc' },
        take: 1000,
      }),
    ]);

    const nominalTagihan = targetCfg?.value ? parseFloat(targetCfg.value) || DEFAULT_TAGIHAN_TAHUNAN_NOMINAL : DEFAULT_TAGIHAN_TAHUNAN_NOMINAL;

    const siswaTagihanList = siswaRecords.map((s) => {
      const riwayatPembayaran = tagihanTransactions
        .filter((t) => t.anggaranItemId === s.id || (s.nis && t.uraian.includes(s.nis)))
        .map((t) => ({
          tanggal: t.tanggal.toISOString().split('T')[0],
          jumlah: t.jumlah,
          keterangan: t.uraian,
          bukti: t.nomorBukti || '-',
        }));

      const sudahBayar = riwayatPembayaran.reduce((acc, r) => acc + r.jumlah, 0);
      const kurangBayar = Math.max(0, nominalTagihan - sudahBayar);
      const persentase = nominalTagihan > 0 ? parseFloat(Math.min(100, (sudahBayar / nominalTagihan) * 100).toFixed(1)) : 0;
      const status = kurangBayar === 0 ? 'LUNAS' : sudahBayar > 0 ? 'DICICIL' : 'BELUM BAYAR';

      return {
        id: s.id,
        nis: s.nis || '-',
        nama: s.namaLengkap,
        kelas: s.rombel?.nama || 'Belum Diatur',
        jurusan: s.rombel?.programKeahlian?.nama || 'Teknik & Bisnis Sepeda Motor',
        tagihanTahunan: nominalTagihan,
        sudahBayar,
        kurangBayar,
        persentase,
        status,
        catatan: status === 'LUNAS' ? 'Tagihan tahunan lunas' : status === 'DICICIL' ? 'Cicilan berjalan' : 'Belum ada setoran',
        riwayatPembayaran,
      };
    });

    if (targetSiswaId) {
      const dataSiswa = siswaTagihanList.find((s) => s.id === targetSiswaId || s.nis === targetSiswaId);
      if (!dataSiswa) {
        return errorResponse('Data tagihan tahunan siswa tidak ditemukan', 404);
      }
      return successResponse(dataSiswa, 'Data tagihan tahunan siswa berhasil diambil');
    }

    const totalTagihanSemua = siswaTagihanList.reduce((acc, s) => acc + s.tagihanTahunan, 0);
    const totalSudahBayarSemua = siswaTagihanList.reduce((acc, s) => acc + s.sudahBayar, 0);
    const totalKurangSemua = siswaTagihanList.reduce((acc, s) => acc + s.kurangBayar, 0);
    const persentaseKolektivitas = totalTagihanSemua > 0 ? ((totalSudahBayarSemua / totalTagihanSemua) * 100).toFixed(1) : '0.0';

    return successResponse({
      tahunAjaran,
      sistemPembayaran: 'TAGIHAN_TAHUNAN_MUSIM_PANEN',
      summary: {
        totalTagihanSemua,
        totalSudahBayarSemua,
        totalKurangSemua,
        persentaseKolektivitas: parseFloat(persentaseKolektivitas),
        jumlahLunas: siswaTagihanList.filter((s) => s.status === 'LUNAS').length,
        jumlahDicicil: siswaTagihanList.filter((s) => s.status === 'DICICIL').length,
        jumlahBelumBayar: siswaTagihanList.filter((s) => s.status === 'BELUM BAYAR').length,
      },
      siswaList: siswaTagihanList,
    }, 'Data tagihan tahunan siswa berhasil diambil dari database');
  } catch (error) {
    return handleApiError(error);
  }
}

// POST /api/keuangan/tagihan-tahunan: Input Pembayaran / Setoran Panen
export async function POST(request: NextRequest) {
  try {
    const auth = authorize(request, [
      Role.SUPER_ADMIN,
      Role.ADMIN_SEKOLAH,
      Role.BENDAHARA,
    ]);

    const tenantId = auth.tenantId;
    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const body = await request.json();
    const { siswaId, nominal, keterangan, metode = 'TUNAI' } = body;

    const nominalNumber = parseFloat(nominal);
    if (!siswaId || !Number.isFinite(nominalNumber) || nominalNumber <= 0) {
      return errorResponse('siswaId dan nominal pembayaran valid wajib diisi', 400);
    }

    const targetSiswa = await prisma.siswa.findFirst({
      where: {
        tenantId,
        OR: [{ id: siswaId }, { nis: siswaId }],
      },
    });

    if (!targetSiswa) {
      return errorResponse('Siswa tidak ditemukan pada sekolah ini', 404);
    }

    const kwitansiNo = `KW-THN/${new Date().getFullYear()}/${Date.now().toString().slice(-5)}`;
    const uraianText = `${keterangan || 'Setoran Tagihan Tahunan Hasil Panen'} (${metode}) - ${targetSiswa.namaLengkap} (${targetSiswa.nis || '-'})`;

    const transaksi = await prisma.$transaction(async (tx) => {
      let kas = await tx.kasBank.findFirst({
        where: { tenantId, jenis: 'KAS_TUNAI', isActive: true },
      });

      if (!kas) {
        kas = await tx.kasBank.create({
          data: {
            tenantId,
            nama: 'Kas Utama Bendahara Sekolah',
            jenis: 'KAS_TUNAI',
            saldo: 0,
          },
        });
      }

      const saldoBaru = kas.saldo + nominalNumber;

      const createdTransaksi = await tx.transaksi.create({
        data: {
          tenantId,
          tanggal: new Date(),
          jenis: 'MASUK',
          kategori: 'TAGIHAN_TAHUNAN',
          uraian: uraianText,
          jumlah: nominalNumber,
          sumberDana: 'KOMITE_SEKOLAH',
          nomorBukti: kwitansiNo,
          anggaranItemId: targetSiswa.id,
          status: 'VERIFIKASI',
          dibuatOleh: auth.userId,
        },
      });

      await tx.kasBank.update({
        where: { id: kas.id },
        data: { saldo: saldoBaru },
      });

      await tx.kasBankMutasi.create({
        data: {
          kasBankId: kas.id,
          tanggal: new Date(),
          jenis: 'MASUK',
          uraian: uraianText,
          jumlah: nominalNumber,
          saldoAkhir: saldoBaru,
          transaksiId: createdTransaksi.id,
        },
      });

      return createdTransaksi;
    });

    return successResponse({
      id: transaksi.id,
      kwitansiNo,
      siswaId: targetSiswa.id,
      namaSiswa: targetSiswa.namaLengkap,
      nominal: nominalNumber,
      keterangan: uraianText,
      metode,
      tanggal: transaksi.tanggal,
      status: 'TERVERIFIKASI',
    }, 'Pembayaran cicilan tagihan tahunan berhasil dicatat dan dibukukan ke Kas', 201);
  } catch (error) {
    return handleApiError(error);
  }
}
