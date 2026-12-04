import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { Role } from '@prisma/client';
import { FINANCE_STAFF_ROLES } from '@/lib/access-guard';

const DEFAULT_TARIF_GELOMBANG: Record<string, number> = {
  INDENT: 2500000,
  GELOMBANG_1: 3000000,
  GELOMBANG_2: 3500000,
  GELOMBANG_3: 4000000,
  GELOMBANG_4: 4500000,
};

const GELOMBANG_LABELS: Record<string, string> = {
  INDENT: 'Gel. Indent',
  GELOMBANG_1: 'Gel. I',
  GELOMBANG_2: 'Gel. II',
  GELOMBANG_3: 'Gel. III',
  GELOMBANG_4: 'Gel. IV',
};

const DPS_TARIF_CONFIG_KEY = 'DPS_TARIF_CONFIG';

async function getTarifConfig(tenantId: string): Promise<Record<string, number>> {
  const cfg = await prisma.tenantConfig.findUnique({
    where: { tenantId_key: { tenantId, key: DPS_TARIF_CONFIG_KEY } },
  });
  if (!cfg?.value) return { ...DEFAULT_TARIF_GELOMBANG };
  try {
    const parsed = JSON.parse(cfg.value);
    return { ...DEFAULT_TARIF_GELOMBANG, ...parsed };
  } catch {
    return { ...DEFAULT_TARIF_GELOMBANG };
  }
}

export async function GET(request: NextRequest) {
  try {
    const auth = authorize(request, FINANCE_STAFF_ROLES);
    const tenantId = auth.tenantId;

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const { searchParams } = new URL(request.url);
    const targetSiswaId = searchParams.get('siswaId');

    const [tarifGelombangConfig, siswaRecords, dpsTransactions] = await Promise.all([
      getTarifConfig(tenantId),
      prisma.siswa.findMany({
        where: { tenantId, isActive: true },
        include: {
          rombel: { include: { programKeahlian: true } },
        },
        orderBy: { namaLengkap: 'asc' },
        take: 200,
      }),
      prisma.transaksi.findMany({
        where: { tenantId, kategori: 'DPS', jenis: 'MASUK' },
        orderBy: { tanggal: 'desc' },
        take: 1000,
      }),
    ]);

    const dpsSiswaList = siswaRecords.map((s) => {
      const gelombangKey = 'GELOMBANG_1';
      const nilaiGelombang = tarifGelombangConfig[gelombangKey] ?? 3000000;
      const riwayat = dpsTransactions
        .filter((t) => t.anggaranItemId === s.id || (s.nis && t.uraian.includes(s.nis)))
        .map((t) => ({
          tanggal: t.tanggal.toISOString().split('T')[0],
          jumlah: t.jumlah,
          bukti: t.nomorBukti || '-',
        }));

      const sudahBayar = riwayat.reduce((acc, r) => acc + r.jumlah, 0);
      const kurangBayar = Math.max(0, nilaiGelombang - sudahBayar);
      const status = kurangBayar === 0 ? 'LUNAS' : sudahBayar > 0 ? 'DICICIL' : 'BELUM BAYAR';

      return {
        id: s.id,
        nis: s.nis || '-',
        nama: s.namaLengkap,
        kelas: s.rombel?.nama || 'Belum Diatur',
        jurusan: s.rombel?.programKeahlian?.nama || 'Teknik & Bisnis Sepeda Motor',
        gelombangKey,
        gelombangNama: GELOMBANG_LABELS[gelombangKey] || 'Gel. I',
        nilaiGelombang,
        sudahBayar,
        kurangBayar,
        status,
        riwayat,
      };
    });

    if (targetSiswaId) {
      const dataSiswa = dpsSiswaList.find((s) => s.id === targetSiswaId || s.nis === targetSiswaId);
      if (!dataSiswa) {
        return errorResponse('Data DPS siswa tidak ditemukan', 404);
      }
      return successResponse(dataSiswa, 'Data DPS siswa berhasil diambil');
    }

    const totalTargetDPS = dpsSiswaList.reduce((acc, s) => acc + s.nilaiGelombang, 0);
    const totalDpsMasuk = dpsSiswaList.reduce((acc, s) => acc + s.sudahBayar, 0);
    const totalDpsKurang = dpsSiswaList.reduce((acc, s) => acc + s.kurangBayar, 0);

    return successResponse({
      tarifGelombang: Object.keys(GELOMBANG_LABELS).map((key) => ({
        key,
        nama: GELOMBANG_LABELS[key],
        tarif: tarifGelombangConfig[key] ?? DEFAULT_TARIF_GELOMBANG[key],
      })),
      summary: {
        totalTargetDPS,
        totalDpsMasuk,
        totalDpsKurang,
        persentaseTerpenuhi: totalTargetDPS > 0 ? parseFloat(((totalDpsMasuk / totalTargetDPS) * 100).toFixed(1)) : 0,
        jumlahLunas: dpsSiswaList.filter((s) => s.status === 'LUNAS').length,
        jumlahDicicil: dpsSiswaList.filter((s) => s.status === 'DICICIL').length,
        jumlahBelumBayar: dpsSiswaList.filter((s) => s.status === 'BELUM BAYAR').length,
      },
      siswaList: dpsSiswaList,
    }, 'Katalog DPS per gelombang berhasil diambil dari database');
  } catch (error) {
    return handleApiError(error);
  }
}

// POST /api/keuangan/dps: Input Pembayaran DPS atau Update Tarif Gelombang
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
    const { action, tarifUpdates, siswaId, nominal, gelombangKey = 'GELOMBANG_1' } = body;

    // Aksi 1: Update konfigurasi tarif gelombang permanen ke tenant_configs
    if (action === 'UPDATE_TARIF') {
      if (!tarifUpdates || typeof tarifUpdates !== 'object') {
        return errorResponse('Data tarifUpdates tidak valid', 400);
      }

      const currentConfig = await getTarifConfig(tenantId);
      const nextConfig: Record<string, number> = { ...currentConfig };
      for (const [k, v] of Object.entries(tarifUpdates)) {
        const num = Number(v);
        if (!Number.isFinite(num) || num < 0) {
          return errorResponse(`Nominal tarif untuk ${k} harus angka positif`, 400);
        }
        nextConfig[k] = num;
      }

      await prisma.tenantConfig.upsert({
        where: { tenantId_key: { tenantId, key: DPS_TARIF_CONFIG_KEY } },
        update: { value: JSON.stringify(nextConfig) },
        create: {
          tenantId,
          key: DPS_TARIF_CONFIG_KEY,
          value: JSON.stringify(nextConfig),
        },
      });

      return successResponse(nextConfig, 'Tarif DPS gelombang berhasil disimpan ke database');
    }

    // Aksi 2: Pembayaran / Setoran DPS Siswa secara atomic (ACID)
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

    const kwitansiNo = `KW-DPS/${new Date().getFullYear()}/${Date.now().toString().slice(-5)}`;
    const uraianText = `Setoran DPS (${GELOMBANG_LABELS[gelombangKey] || gelombangKey}) - ${targetSiswa.namaLengkap} (${targetSiswa.nis || '-'})`;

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
          kategori: 'DPS',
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
      gelombangKey,
      tanggal: transaksi.tanggal,
      status: 'TERVERIFIKASI',
    }, 'Pembayaran Dana Pengembangan Sekolah berhasil dicatat dan dibukukan ke Kas', 201);
  } catch (error) {
    return handleApiError(error);
  }
}
