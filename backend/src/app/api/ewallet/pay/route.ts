import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { ewalletPaySchema, validateBody } from '@/lib/validators';

// POST /api/ewallet/pay
export async function POST(request: NextRequest) {
  try {
    const auth = authorize(request);
    const tenantId = auth.tenantId;

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const body = await request.json();
    const { nominal: jumlah, merchant, keterangan } = validateBody(ewalletPaySchema, body);

    const refCode = `TRX-${Date.now().toString().slice(-8)}-${Math.random().toString(36).substring(2, 5).toUpperCase()}`;
    const merchantName = merchant || 'Kantin Sekolah';

    // Transaksi atomik anti-double-spend (menghindari race condition pada request bersamaan)
    const txResult = await prisma.$transaction(async (tx) => {
      const akun = await tx.ewalletAkun.findUnique({
        where: { userId: auth.userId },
      });

      if (!akun) {
        throw new Error('AKUN_NOT_FOUND');
      }

      // Atomic conditional decrement: hanya berhasil jika saldo >= jumlah di level database
      const decremented = await tx.ewalletAkun.updateMany({
        where: {
          id: akun.id,
          saldo: { gte: jumlah },
        },
        data: {
          saldo: { decrement: jumlah },
        },
      });

      if (decremented.count === 0) {
        throw new Error(`INSUFFICIENT_BALANCE:${akun.saldo}`);
      }

      const akunUpdated = await tx.ewalletAkun.findUnique({
        where: { id: akun.id },
      });

      const saldoSesudah = akunUpdated?.saldo ?? akun.saldo - jumlah;
      const saldoSebelum = saldoSesudah + jumlah;

      const mutasi = await tx.ewalletTransaksi.create({
        data: {
          akunId: akun.id,
          jenis: 'DEBIT',
          jumlah,
          saldoSebelum,
          saldoSesudah,
          referensi: refCode,
          referensiTipe: merchant || 'KANTIN_SEKOLAH',
          keterangan: keterangan || `Pembayaran QR Cashless di ${merchantName}`,
        },
      });

      await tx.notification.create({
        data: {
          tenantId,
          userId: auth.userId,
          title: 'Pembayaran QR Berhasil',
          body: `Transaksi sebesar Rp ${jumlah.toLocaleString('id-ID')} di ${merchantName} berhasil. Sisa saldo: Rp ${saldoSesudah.toLocaleString('id-ID')}`,
          type: 'EWALLET',
        },
      });

      return { saldoSebelum, saldoSesudah, mutasi };
    });

    return successResponse({
      referensi: refCode,
      nominal: jumlah,
      saldoSebelum: txResult.saldoSebelum,
      saldoSisa: txResult.saldoSesudah,
      merchant: merchantName,
      waktu: txResult.mutasi.createdAt,
    }, 'Pembayaran cashless e-Wallet berhasil!');

  } catch (error: any) {
    if (error?.message === 'AKUN_NOT_FOUND') {
      return errorResponse('Akun e-Wallet tidak ditemukan', 404);
    }
    if (typeof error?.message === 'string' && error.message.startsWith('INSUFFICIENT_BALANCE:')) {
      const currentSaldo = Number(error.message.split(':')[1] || 0);
      return errorResponse(`Saldo e-Wallet tidak mencukupi (Saldo: Rp ${currentSaldo.toLocaleString('id-ID')})`, 400);
    }
    return handleApiError(error);
  }
}
