import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { Role } from '@prisma/client';

// GET /api/perpus/sirkulasi
export async function GET(request: NextRequest) {
  try {
    const auth = authorize(request);
    const tenantId = auth.tenantId;

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const { searchParams } = new URL(request.url);
    const status = searchParams.get('status'); // 'DIPINJAM' | 'KEMBALI'

    const where: any = { tenantId };
    if (status) where.status = status;

    if (auth.role === Role.SISWA) {
      const siswa = await prisma.siswa.findFirst({ where: { userId: auth.userId } });
      if (siswa) where.siswaId = siswa.id;
    }

    const pinjamanList = await prisma.perpusPeminjaman.findMany({
      where,
      include: {
        buku: true,
        siswa: { select: { id: true, namaLengkap: true, nis: true } },
      },
      orderBy: { tanggalPinjam: 'desc' },
      take: 50,
    });

    return successResponse(pinjamanList, 'Data sirkulasi peminjaman buku perpustakaan berhasil diambil');

  } catch (error) {
    return handleApiError(error);
  }
}

// POST /api/perpus/sirkulasi (Peminjaman / Pengembalian RFID)
export async function POST(request: NextRequest) {
  try {
    const auth = authorize(request, [
      Role.SUPER_ADMIN,
      Role.ADMIN_SEKOLAH,
      Role.KEPALA_PERPUSTAKAAN,
      Role.PETUGAS_PERPUSTAKAAN,
    ]);

    const tenantId = auth.tenantId;
    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const body = await request.json();
    const { action = 'PINJAM', bukuId, siswaId, rfidCardUid } = body;

    // Cari siswa dari RFID jika ada
    let targetSiswaId = siswaId;
    if (rfidCardUid && !targetSiswaId) {
      const card = await prisma.rfidCard.findFirst({
        where: { tenantId, uid: rfidCardUid.trim() },
        include: { user: { include: { siswa: true } } },
      });
      if (card?.user?.siswa) {
        targetSiswaId = card.user.siswa.id;
      }
    }

    if (!bukuId) {
      return errorResponse('bukuId wajib diisi', 400);
    }

    const buku = await prisma.perpusBuku.findUnique({
      where: { id: bukuId },
    });

    if (!buku) {
      return errorResponse('Buku tidak ditemukan di perpustakaan', 404);
    }

    if (action === 'PINJAM') {
      if (buku.jumlahTersedia <= 0) {
        return errorResponse('Stok buku ini sedang habis dipinjam', 400);
      }

      const today = new Date();
      const returnDate = new Date();
      returnDate.setDate(today.getDate() + 7); // Standar 7 hari masa pinjam

      const [peminjaman] = await prisma.$transaction([
        prisma.perpusPeminjaman.create({
          data: {
            tenantId,
            bukuId,
            siswaId: targetSiswaId || null,
            tanggalPinjam: today,
            tanggalHarusKembali: returnDate,
            status: 'DIPINJAM',
            petugasId: auth.userId,
          },
          include: {
            buku: true,
            siswa: true,
          },
        }),
        prisma.perpusBuku.update({
          where: { id: buku.id },
          data: { jumlahTersedia: buku.jumlahTersedia - 1 },
        }),
      ]);

      return successResponse(peminjaman, 'Peminjaman buku berhasil dicatat dengan scan RFID', 201);
    } else {
      // PENGEMBALIAN BUKU
      const pinjamanAktif = await prisma.perpusPeminjaman.findFirst({
        where: {
          bukuId,
          status: 'DIPINJAM',
          ...(targetSiswaId ? { siswaId: targetSiswaId } : {}),
        },
      });

      if (!pinjamanAktif) {
        return errorResponse('Tidak ada data peminjaman aktif untuk buku ini', 400);
      }

      await prisma.$transaction([
        prisma.perpusPeminjaman.update({
          where: { id: pinjamanAktif.id },
          data: {
            status: 'KEMBALI',
            tanggalKembali: new Date(),
          },
        }),
        prisma.perpusBuku.update({
          where: { id: buku.id },
          data: { jumlahTersedia: buku.jumlahTersedia + 1 },
        }),
      ]);

      return successResponse({
        buku: buku.judul,
        status: 'KEMBALI',
      }, 'Buku telah berhasil dikembalikan ke rak perpustakaan');
    }

  } catch (error) {
    return handleApiError(error);
  }
}
