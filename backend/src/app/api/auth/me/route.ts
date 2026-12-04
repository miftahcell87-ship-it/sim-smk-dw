import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';

// GET /api/auth/me
export async function GET(request: NextRequest) {
  try {
    const auth = authorize(request);

    const user = await prisma.user.findUnique({
      where: { id: auth.userId },
      include: {
        tenant: true,
        siswa: {
          include: {
            rombel: true,
          },
        },
        gtk: true,
        ewalletAkun: true,
      },
    });

    if (!user) {
      return errorResponse('User tidak ditemukan', 404);
    }

    return successResponse({
      id: user.id,
      username: user.username,
      nama: user.nama,
      email: user.email,
      avatar: user.avatar,
      role: user.role,
      lastLogin: user.lastLogin,
      tenant: user.tenant ? {
        id: user.tenant.id,
        kode: user.tenant.kode,
        nama: user.tenant.nama,
        npsn: user.tenant.npsn,
        alamat: user.tenant.alamat,
        kota: user.tenant.kota,
        provinsi: user.tenant.provinsi,
        telepon: user.tenant.telepon,
        email: user.tenant.email,
        website: user.tenant.website,
        logo: user.tenant.logo,
      } : null,
      siswa: user.siswa ? {
        id: user.siswa.id,
        nis: user.siswa.nis,
        nisn: user.siswa.nisn,
        namaLengkap: user.siswa.namaLengkap,
        jenisKelamin: user.siswa.jenisKelamin,
        rombel: user.siswa.rombel ? {
          id: user.siswa.rombel.id,
          nama: user.siswa.rombel.nama,
        } : null,
      } : null,
      gtk: user.gtk ? {
        id: user.gtk.id,
        nip: user.gtk.nip,
        nuptk: user.gtk.nuptk,
        namaLengkap: user.gtk.namaLengkap,
        jabatan: user.gtk.jabatan,
      } : null,
      ewallet: user.ewalletAkun ? {
        id: user.ewalletAkun.id,
        saldo: user.ewalletAkun.saldo,
        limitHarian: user.ewalletAkun.limitHarian,
        isActive: user.ewalletAkun.isActive,
      } : null,
    }, 'Profil user berhasil diambil');

  } catch (error) {
    return handleApiError(error);
  }
}

// PUT /api/auth/me
export async function PUT(request: NextRequest) {
  try {
    const auth = authorize(request);
    const body = await request.json();
    const { avatar, nama, email } = body;

    const updatedUser = await prisma.user.update({
      where: { id: auth.userId },
      data: {
        ...(avatar !== undefined && { avatar }),
        ...(nama && { nama }),
        ...(email && { email }),
      },
      include: {
        tenant: true,
      },
    });

    if (avatar) {
      await prisma.gtk.updateMany({
        where: { userId: auth.userId },
        data: { foto: avatar },
      });
      await prisma.siswa.updateMany({
        where: { userId: auth.userId },
        data: { foto: avatar },
      });
    }

    return successResponse({
      id: updatedUser.id,
      username: updatedUser.username,
      nama: updatedUser.nama,
      email: updatedUser.email,
      avatar: updatedUser.avatar,
      role: updatedUser.role,
      tenant: updatedUser.tenant,
    }, 'Foto profil dan data akun berhasil diperbarui');
  } catch (error) {
    return handleApiError(error);
  }
}
