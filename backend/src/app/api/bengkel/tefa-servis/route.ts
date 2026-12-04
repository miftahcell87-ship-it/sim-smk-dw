import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { Role } from '@prisma/client';

// GET /api/bengkel/tefa-servis
export async function GET(request: NextRequest) {
  try {
    const auth = authorize(request);
    const tenantId = auth.tenantId;

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const servisList = await prisma.bengkelServis.findMany({
      where: { tenantId },
      include: {
        motor: true,
      },
      orderBy: { tanggal: 'desc' },
      take: 50,
    });

    return successResponse(servisList, 'Daftar order servis bengkel TEFA TSM berhasil diambil');

  } catch (error) {
    return handleApiError(error);
  }
}

// POST /api/bengkel/tefa-servis
export async function POST(request: NextRequest) {
  try {
    const auth = authorize(request, [
      Role.SUPER_ADMIN,
      Role.ADMIN_SEKOLAH,
      Role.KEPALA_BENGKEL,
      Role.KAPROG_TSM,
      Role.TEKNISI_LABORAN,
      Role.GURU,
    ]);

    const tenantId = auth.tenantId;
    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const body = await request.json();
    const {
      platNomor,
      pemilikNama,
      merk,
      tipeMotor,
      jenisServis = 'TUNE_UP',
      keluhan,
      tindakan,
      biayaJasa = 35000,
      biayaSparepart = 0,
      spareParts,
    } = body;

    if (!platNomor || !keluhan) {
      return errorResponse('Plat nomor dan keluhan servis wajib diisi', 400);
    }

    // Cari atau buat kendaraan motor
    let motor = await prisma.bengkelMotor.findFirst({
      where: { tenantId, noPolisi: platNomor.trim().toUpperCase() },
    });

    if (!motor) {
      motor = await prisma.bengkelMotor.create({
        data: {
          tenantId,
          noPolisi: platNomor.trim().toUpperCase(),
          pemilik: pemilikNama || 'Pelanggan Umum',
          merk: merk || 'Honda',
          tipe: tipeMotor || 'Matic',
        },
      });
    }

    const totalBiaya = parseFloat(biayaJasa) + parseFloat(biayaSparepart);

    const servis = await prisma.bengkelServis.create({
      data: {
        tenantId,
        motorId: motor.id,
        tanggal: new Date(),
        jenis: jenisServis,
        keluhan: keluhan.trim(),
        tindakan: tindakan || 'Tune-up, pembersihan CVT & servis injeksi PGM-FI',
        spareParts: spareParts || null,
        biayaJasa: parseFloat(biayaJasa),
        biayaSparepart: parseFloat(biayaSparepart),
        totalBiaya,
        guruPembimbing: auth.nama,
        status: 'PROSES_PENGERJAAN',
      },
      include: {
        motor: true,
      },
    });

    return successResponse(servis, 'Work order servis motor TEFA berhasil diterbitkan', 201);

  } catch (error) {
    return handleApiError(error);
  }
}
