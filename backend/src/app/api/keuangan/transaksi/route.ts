import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { Role } from '@prisma/client';

// GET /api/keuangan/transaksi
export async function GET(request: NextRequest) {
  try {
    const auth = authorize(request, [
      Role.SUPER_ADMIN,
      Role.ADMIN_SEKOLAH,
      Role.KEPALA_SEKOLAH,
      Role.BENDAHARA,
      Role.KTU,
    ]);

    const tenantId = auth.tenantId;
    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const { searchParams } = new URL(request.url);
    const jenis = searchParams.get('jenis'); // 'MASUK' | 'KELUAR'
    const sumberDana = searchParams.get('sumberDana');
    const limit = parseInt(searchParams.get('limit') || '50', 10);

    const where: any = { tenantId };
    if (jenis) where.jenis = jenis;
    if (sumberDana) where.sumberDana = sumberDana;

    const [transaksiList, agregatMasuk, agregatKeluar] = await Promise.all([
      prisma.transaksi.findMany({
        where,
        orderBy: { tanggal: 'desc' },
        take: limit,
      }),
      prisma.transaksi.aggregate({
        where: { tenantId, jenis: 'MASUK', status: 'VERIFIKASI' },
        _sum: { jumlah: true },
      }),
      prisma.transaksi.aggregate({
        where: { tenantId, jenis: 'KELUAR', status: 'VERIFIKASI' },
        _sum: { jumlah: true },
      }),
    ]);

    const totalMasuk = agregatMasuk._sum.jumlah || 0;
    const totalKeluar = agregatKeluar._sum.jumlah || 0;
    const saldoKas = totalMasuk - totalKeluar;

    return successResponse({
      summary: {
        totalPemasukan: totalMasuk,
        totalPengeluaran: totalKeluar,
        saldoKasUmum: saldoKas,
      },
      transaksi: transaksiList,
    }, 'Daftar transaksi kas dan buku besar berhasil diambil');

  } catch (error) {
    return handleApiError(error);
  }
}

// POST /api/keuangan/transaksi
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
    const {
      jenis, // 'MASUK' | 'KELUAR'
      kategori,
      uraian,
      jumlah,
      sumberDana = 'BOS_REGULER',
      nomorBukti,
      fileBukti,
      ppn = 0,
      pph = 0,
    } = body;

    if (!jenis || !uraian || !jumlah) {
      return errorResponse('Jenis transaksi, uraian, dan jumlah wajib diisi', 400);
    }

    const autoBukti = nomorBukti || `BKK/${sumberDana}/${Date.now().toString().slice(-6)}`;
    const nominalNumber = parseFloat(jumlah);

    // Eksekusi transaksi keuangan dan mutasi kas secara atomic (ACID)
    const transaksi = await prisma.$transaction(async (tx) => {
      // 1. Cari atau buat KasBank utama sekolah dalam konteks transaksi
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

      const saldoBaru = jenis === 'MASUK' ? kas.saldo + nominalNumber : kas.saldo - nominalNumber;

      // 2. Buat record transaksi kas
      const createdTransaksi = await tx.transaksi.create({
        data: {
          tenantId,
          tanggal: new Date(),
          jenis,
          kategori: kategori || 'Operasional',
          uraian: uraian.trim(),
          jumlah: nominalNumber,
          sumberDana,
          nomorBukti: autoBukti,
          fileBukti: fileBukti || null,
          ppn: parseFloat(ppn || '0'),
          pph: parseFloat(pph || '0'),
          status: 'VERIFIKASI',
          dibuatOleh: auth.userId,
        },
      });

      // 3. Mutasi saldo Kas Bank
      await tx.kasBank.update({
        where: { id: kas.id },
        data: { saldo: saldoBaru },
      });

      // 4. Catat histori mutasi kas
      await tx.kasBankMutasi.create({
        data: {
          kasBankId: kas.id,
          tanggal: new Date(),
          jenis,
          uraian: uraian.trim(),
          jumlah: nominalNumber,
          saldoAkhir: saldoBaru,
          transaksiId: createdTransaksi.id,
        },
      });

      return createdTransaksi;
    });

    return successResponse(transaksi, 'Transaksi keuangan berhasil dibukukan dan mutasi kas tercatat secara aman', 201);

  } catch (error) {
    return handleApiError(error);
  }
}
