import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { ewalletTopupSchema, validateBody } from '@/lib/validators';
import { Role } from '@prisma/client';

const DIRECT_TOPUP_ROLES: Role[] = [
  Role.SUPER_ADMIN,
  Role.ADMIN_SEKOLAH,
  Role.KEPALA_SEKOLAH,
  Role.BENDAHARA,
  Role.KTU,
  Role.PETUGAS_KANTIN,
];

// POST /api/ewallet/topup
export async function POST(request: NextRequest) {
  try {
    const auth = authorize(request);
    const tenantId = auth.tenantId;

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const body = await request.json();
    const { nominal: jumlah, metode, targetUserId } = validateBody(ewalletTopupSchema, body);

    const canCreditDirectly = DIRECT_TOPUP_ROLES.includes(auth.role);
    const resolvedUserId = canCreditDirectly && targetUserId ? String(targetUserId) : auth.userId;

    let akun = await prisma.ewalletAkun.findUnique({
      where: { userId: resolvedUserId },
    });

    if (!akun) {
      akun = await prisma.ewalletAkun.create({
        data: {
          tenantId,
          userId: resolvedUserId,
          saldo: 0,
        },
      });
    }

    // Siswa / Orang Tua tidak boleh langsung menambah saldo tanpa verifikasi Bendahara / Payment Gateway
    if (!canCreditDirectly) {
      const pendingTopup = await prisma.ewalletTopup.create({
        data: {
          akunId: akun.id,
          jumlah,
          metode,
          status: 'PENDING',
        },
      });

      return successResponse({
        topupId: pendingTopup.id,
        nominal: jumlah,
        saldoBaru: akun.saldo,
        status: 'PENDING',
        metode,
        waktu: pendingTopup.createdAt,
      }, 'Permintaan top-up dicatat (Menunggu verifikasi Bendahara / Virtual Account)');
    }

    const txResult = await prisma.$transaction(async (tx) => {
      const updated = await tx.ewalletAkun.update({
        where: { id: akun!.id },
        data: { saldo: { increment: jumlah } },
      });

      const saldoSesudah = updated.saldo;
      const saldoSebelum = saldoSesudah - jumlah;

      const mutasi = await tx.ewalletTransaksi.create({
        data: {
          akunId: akun!.id,
          jenis: 'KREDIT',
          jumlah,
          saldoSebelum,
          saldoSesudah,
          referensiTipe: 'TOPUP',
          keterangan: `Isi Ulang Saldo via ${metode} (Otorisasi: ${auth.nama})`,
        },
      });

      await tx.ewalletTopup.create({
        data: {
          akunId: akun!.id,
          jumlah,
          metode,
          status: 'SUCCESS',
        },
      });

      return { saldoBaru: saldoSesudah, mutasi };
    });

    return successResponse({
      nominal: jumlah,
      saldoBaru: txResult.saldoBaru,
      status: 'SUCCESS',
      metode,
      waktu: txResult.mutasi.createdAt,
    }, 'Top up saldo e-Wallet berhasil!');

  } catch (error) {
    return handleApiError(error);
  }
}
