import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { Role } from '@prisma/client';
import { canAccessStudentRecord, FINANCE_STAFF_ROLES } from '@/lib/access-guard';

// GET /api/keuangan/spp
export async function GET(request: NextRequest) {
  try {
    const auth = authorize(request, [...FINANCE_STAFF_ROLES, Role.SISWA, Role.ORANG_TUA]);
    const tenantId = auth.tenantId;

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const { searchParams } = new URL(request.url);
    let targetSiswaId = searchParams.get('siswaId');
    const tahun = parseInt(searchParams.get('tahun') || new Date().getFullYear().toString(), 10);

    if (auth.role === Role.SISWA) {
      const siswa = await prisma.siswa.findFirst({ where: { userId: auth.userId, tenantId } });
      if (!siswa) return errorResponse('Data siswa tidak ditemukan', 404);
      targetSiswaId = siswa.id;
    }

    if (!targetSiswaId) {
      return errorResponse('siswaId wajib disertakan', 400);
    }

    const [siswa, daftarBayar] = await Promise.all([
      prisma.siswa.findFirst({
        where: { id: targetSiswaId, tenantId },
        include: { rombel: true },
      }),
      prisma.pembayaranSpp.findMany({
        where: {
          tenantId,
          siswaId: targetSiswaId,
          tahun,
        },
        orderBy: { bulan: 'asc' },
      }),
    ]);

    if (!siswa) {
      return errorResponse('Siswa tidak ditemukan', 404);
    }

    const allowed = await canAccessStudentRecord(auth, siswa, FINANCE_STAFF_ROLES);
    if (!allowed) {
      return errorResponse('Anda tidak memiliki izin melihat data SPP siswa ini', 403);
    }

    const nominalStandar = 350000; // Standar SPP bulanan
    const monthsName = [
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    ];

    const mappedMonths = monthsName.map((name, index) => {
      const bulanNo = (index + 7) > 12 ? (index + 7) - 12 : (index + 7);
      const paid = daftarBayar.find((p) => p.bulan === bulanNo);

      return {
        bulanAngka: bulanNo,
        bulanNama: name,
        nominal: paid?.nominal ?? nominalStandar,
        status: paid ? paid.status : 'BELUM',
        tanggalBayar: paid?.tanggalBayar ?? null,
        metode: paid?.metode ?? null,
        bukti: paid?.bukti ?? null,
        kwitansiNo: paid ? `KW-SPP/${tahun}/${bulanNo}/${siswa.nis}` : null,
      };
    });

    const totalLunas = mappedMonths.filter((m) => m.status === 'LUNAS').length;
    const totalTunggakan = (12 - totalLunas) * nominalStandar;

    return successResponse({
      siswa: {
        id: siswa.id,
        nama: siswa.namaLengkap,
        nis: siswa.nis,
        kelas: siswa.rombel?.nama ?? '-',
      },
      tahun,
      nominalStandar,
      totalLunas,
      totalTunggakan,
      rincianBulan: mappedMonths,
    }, 'Informasi pembayaran SPP siswa berhasil diambil');

  } catch (error) {
    return handleApiError(error);
  }
}

// POST /api/keuangan/spp
export async function POST(request: NextRequest) {
  try {
    const auth = authorize(request, [
      Role.SUPER_ADMIN,
      Role.ADMIN_SEKOLAH,
      Role.BENDAHARA,
      Role.SISWA,
    ]);

    const tenantId = auth.tenantId;
    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const body = await request.json();
    const { siswaId, bulan, tahun, nominal = 350000, metode = 'TUNAI' } = body;

    let targetSiswaId = siswaId;
    if (auth.role === Role.SISWA) {
      const siswa = await prisma.siswa.findFirst({ where: { userId: auth.userId } });
      if (!siswa) return errorResponse('Data siswa tidak ditemukan', 404);
      targetSiswaId = siswa.id;
    }

    if (!targetSiswaId || !bulan || !tahun) {
      return errorResponse('siswaId, bulan, dan tahun wajib diisi', 400);
    }

    // Jika metode EWALLET, potong saldo E-Wallet
    if (metode === 'EWALLET') {
      const ewallet = await prisma.ewalletAkun.findFirst({
        where: { userId: auth.userId },
      });

      if (!ewallet || ewallet.saldo < nominal) {
        return errorResponse('Saldo e-Wallet tidak mencukupi untuk pembayaran SPP', 400);
      }

      await prisma.$transaction([
        prisma.ewalletAkun.update({
          where: { id: ewallet.id },
          data: { saldo: ewallet.saldo - nominal },
        }),
        prisma.ewalletTransaksi.create({
          data: {
            akunId: ewallet.id,
            jenis: 'DEBIT',
            jumlah: nominal,
            saldoSebelum: ewallet.saldo,
            saldoSesudah: ewallet.saldo - nominal,
            keterangan: `Pembayaran SPP Bulan ${bulan} Tahun ${tahun}`,
          },
        }),
      ]);
    }

    const kwitansiNo = `KW-SPP/${tahun}/${bulan}/${Date.now().toString().slice(-4)}`;

    const bayar = await prisma.pembayaranSpp.upsert({
      where: {
        tenantId_siswaId_bulan_tahun: {
          tenantId,
          siswaId: targetSiswaId,
          bulan: Number(bulan),
          tahun: Number(tahun),
        },
      },
      update: {
        nominal: parseFloat(nominal),
        tanggalBayar: new Date(),
        status: 'LUNAS',
        metode,
        bukti: kwitansiNo,
        petugasId: auth.userId,
      },
      create: {
        tenantId,
        siswaId: targetSiswaId,
        bulan: Number(bulan),
        tahun: Number(tahun),
        nominal: parseFloat(nominal),
        tanggalBayar: new Date(),
        status: 'LUNAS',
        metode,
        bukti: kwitansiNo,
        petugasId: auth.userId,
      },
    });

    return successResponse({
      pembayaran: bayar,
      kwitansiNo,
      status: 'LUNAS',
    }, 'Pembayaran SPP berhasil diproses dan kwitansi diterbitkan');

  } catch (error) {
    return handleApiError(error);
  }
}
