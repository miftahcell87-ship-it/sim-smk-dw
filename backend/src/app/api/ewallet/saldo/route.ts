import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';

// GET /api/ewallet/saldo
export async function GET(request: NextRequest) {
  try {
    const auth = authorize(request);
    const tenantId = auth.tenantId;

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    // Ambil atau inisialisasi akun e-wallet user
    let akun = await prisma.ewalletAkun.findUnique({
      where: { userId: auth.userId },
      include: {
        transaksi: {
          orderBy: { createdAt: 'desc' },
          take: 20,
        },
      },
    });

    if (!akun) {
      akun = await prisma.ewalletAkun.create({
        data: {
          tenantId,
          userId: auth.userId,
          saldo: 150000, // Demo saldo awal siswa/staf
          limitHarian: 500000,
        },
        include: {
          transaksi: true,
        },
      });
    }

    return successResponse({
      id: akun.id,
      saldo: akun.saldo,
      limitHarian: akun.limitHarian,
      isActive: akun.isActive,
      riwayatTransaksi: akun.transaksi,
    }, 'Informasi akun e-Wallet dan riwayat transaksi berhasil diambil');

  } catch (error) {
    return handleApiError(error);
  }
}
