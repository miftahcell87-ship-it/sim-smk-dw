import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { Role } from '@prisma/client';

const BANK_SOAL_ALLOWED_ROLES: Role[] = [
  Role.SUPER_ADMIN,
  Role.ADMIN_SEKOLAH,
  Role.KEPALA_SEKOLAH,
  Role.WAKA_KURIKULUM,
  Role.GURU,
  Role.WALI_KELAS,
  Role.KAPROG_TSM,
  Role.KAPROG_TKJ,
];

// GET /api/cbt/bank-soal (Filter per mapelId, tingkat, pencarian teks — khusus Guru & Akademik)
export async function GET(request: NextRequest) {
  try {
    const auth = authorize(request, BANK_SOAL_ALLOWED_ROLES);
    const tenantId = auth.tenantId;

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const { searchParams } = new URL(request.url);
    const mapelId = searchParams.get('mapelId');
    const tingkat = searchParams.get('tingkat');
    const q = searchParams.get('q');
    const page = parseInt(searchParams.get('page') || '1');
    const limit = parseInt(searchParams.get('limit') || '50');
    const skip = (page - 1) * limit;

    const whereClause: any = { tenantId };

    if (mapelId) {
      whereClause.mapelId = mapelId;
    }
    if (tingkat) {
      whereClause.tingkat = tingkat;
    }
    if (q) {
      whereClause.pertanyaan = {
        contains: q,
        mode: 'insensitive',
      };
    }

    const [total, soalList] = await Promise.all([
      prisma.bankSoal.count({ where: whereClause }),
      prisma.bankSoal.findMany({
        where: whereClause,
        include: {
          mapel: {
            select: { id: true, kode: true, nama: true },
          },
        },
        orderBy: { createdAt: 'desc' },
        skip,
        take: limit,
      }),
    ]);

    return successResponse({
      data: soalList,
      pagination: {
        page,
        limit,
        total,
        totalPages: Math.ceil(total / limit),
      },
    }, 'Daftar bank soal berhasil diambil');

  } catch (error) {
    return handleApiError(error);
  }
}

// POST /api/cbt/bank-soal (Tambah soal baru / Batch import)
export async function POST(request: NextRequest) {
  try {
    const auth = authorize(request, [
      Role.SUPER_ADMIN,
      Role.ADMIN_SEKOLAH,
      Role.WAKA_KURIKULUM,
      Role.GURU,
      Role.WALI_KELAS,
    ]);

    const tenantId = auth.tenantId;
    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const body = await request.json();

    // Dukung import batch (array soal)
    if (Array.isArray(body)) {
      if (body.length === 0) {
        return errorResponse('Array soal tidak boleh kosong', 400);
      }

      const createdItems = [];
      for (const item of body) {
        if (!item.pertanyaan || !item.jawabanBenar) continue;

        let mapelId = item.mapelId;
        if (!mapelId) {
          const defaultMapel = await prisma.mataPelajaran.findFirst({
            where: { tenantId },
          });
          mapelId = defaultMapel?.id || 'mapel-umum';
        }

        const bs = await prisma.bankSoal.create({
          data: {
            tenantId,
            mapelId,
            pertanyaan: item.pertanyaan.trim(),
            tipeSoal: item.tipeSoal || 'PILIHAN_GANDA',
            opsiA: item.opsiA || null,
            opsiB: item.opsiB || null,
            opsiC: item.opsiC || null,
            opsiD: item.opsiD || null,
            opsiE: item.opsiE || null,
            jawabanBenar: item.jawabanBenar.toString().trim().toUpperCase(),
            bobot: item.bobot ? parseFloat(item.bobot) : 1,
            tingkat: item.tingkat || 'X',
            pembahasan: item.pembahasan || null,
            kd: item.kd || null,
          },
        });
        createdItems.push(bs);
      }

      return successResponse({
        totalBerhasil: createdItems.length,
        items: createdItems,
      }, `${createdItems.length} soal berhasil di-import ke bank soal`, 201);
    }

    // Input soal tunggal
    const {
      mapelId,
      pertanyaan,
      tipeSoal = 'PILIHAN_GANDA',
      opsiA,
      opsiB,
      opsiC,
      opsiD,
      opsiE,
      jawabanBenar,
      bobot = 1,
      tingkat = 'X',
      pembahasan,
      kd,
    } = body;

    if (!pertanyaan || !jawabanBenar) {
      return errorResponse('Pertanyaan dan kunci jawaban benar wajib diisi', 400);
    }

    // Cari atau gunakan mapel aktif
    let targetMapelId = mapelId;
    if (!targetMapelId) {
      const defaultMapel = await prisma.mataPelajaran.findFirst({
        where: { tenantId },
      });
      targetMapelId = defaultMapel?.id || 'mapel-umum';
    }

    const soal = await prisma.bankSoal.create({
      data: {
        tenantId,
        mapelId: targetMapelId,
        pertanyaan: pertanyaan.trim(),
        tipeSoal,
        opsiA: opsiA || null,
        opsiB: opsiB || null,
        opsiC: opsiC || null,
        opsiD: opsiD || null,
        opsiE: opsiE || null,
        jawabanBenar: jawabanBenar.toString().trim().toUpperCase(),
        bobot: parseFloat(bobot.toString()),
        tingkat,
        pembahasan: pembahasan || null,
        kd: kd || null,
      },
      include: {
        mapel: {
          select: { id: true, kode: true, nama: true },
        },
      },
    });

    return successResponse(soal, 'Soal berhasil disimpan ke bank soal', 201);

  } catch (error) {
    return handleApiError(error);
  }
}
