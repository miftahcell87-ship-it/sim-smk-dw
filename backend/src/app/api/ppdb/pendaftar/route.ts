import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize, hashPassword } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { Role } from '@prisma/client';

const PPDB_ADMIN_ROLES: Role[] = [
  Role.SUPER_ADMIN,
  Role.ADMIN_SEKOLAH,
  Role.KEPALA_SEKOLAH,
  Role.WAKA_KESISWAAN,
  Role.WAKA_KURIKULUM,
  Role.WAKA_HUMAS,
  Role.KTU,
  Role.STAF_TU,
  Role.OPERATOR,
];

// GET /api/ppdb/pendaftar: Daftar semua calon pendaftar PPDB untuk Panel Panitia
export async function GET(request: NextRequest) {
  try {
    const auth = authorize(request, PPDB_ADMIN_ROLES);
    const tenantId = auth.tenantId;
    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const { searchParams } = new URL(request.url);
    const status = searchParams.get('status')?.trim().toUpperCase();
    const search = searchParams.get('q')?.trim();
    const limit = Math.min(200, Math.max(1, parseInt(searchParams.get('limit') || '100', 10) || 100));

    const where: any = {
      periode: { tenantId },
    };

    if (status && status !== 'SEMUA') {
      where.status = status;
    }

    if (search) {
      where.OR = [
        { namaLengkap: { contains: search, mode: 'insensitive' } },
        { nomorPendaftaran: { contains: search, mode: 'insensitive' } },
        { nisn: { contains: search, mode: 'insensitive' } },
        { asalSekolah: { contains: search, mode: 'insensitive' } },
      ];
    }

    const [pendaftarList, allStatusCounts] = await Promise.all([
      prisma.ppdbPendaftar.findMany({
        where,
        include: {
          periode: { select: { id: true, nama: true, tahunAjaran: true } },
          seleksi: true,
        },
        orderBy: { createdAt: 'desc' },
        take: limit,
      }),
      prisma.ppdbPendaftar.groupBy({
        by: ['status'],
        where: { periode: { tenantId } },
        _count: { _all: true },
      }),
    ]);

    const countByStatus: Record<string, number> = {};
    let total = 0;
    for (const g of allStatusCounts) {
      countByStatus[g.status] = g._count._all;
      total += g._count._all;
    }

    return successResponse({
      summary: {
        total,
        mendaftar: countByStatus['MENDAFTAR'] || 0,
        terverifikasi: countByStatus['TERVERIFIKASI'] || 0,
        diterima: (countByStatus['DITERIMA'] || 0) + (countByStatus['LOLOS'] || 0),
        cadangan: countByStatus['CADANGAN'] || 0,
        ditolak: countByStatus['DITOLAK'] || 0,
      },
      pendaftar: pendaftarList.map((p) => ({
        id: p.id,
        nomorPendaftaran: p.nomorPendaftaran,
        namaLengkap: p.namaLengkap,
        nisn: p.nisn,
        nik: p.nik,
        jenisKelamin: p.jenisKelamin || 'L',
        tempatLahir: p.tempatLahir,
        tanggalLahir: p.tanggalLahir,
        asalSekolah: p.asalSekolah,
        telepon: p.telepon,
        email: p.email,
        programKeahlianPilihan1: p.programKeahlianPilihan1,
        programKeahlianPilihan2: p.programKeahlianPilihan2,
        namaAyah: p.namaAyah,
        namaIbu: p.namaIbu,
        teleponOrtu: p.teleponOrtu,
        status: p.status,
        hasilSeleksi: p.seleksi?.hasilSeleksi || 'PROSES_VERIFIKASI',
        catatan: p.seleksi?.catatan || '',
        periode: p.periode.nama,
        tahunAjaran: p.periode.tahunAjaran,
        createdAt: p.createdAt,
      })),
    }, 'Daftar pendaftar PPDB berhasil dimuat');
  } catch (error) {
    return handleApiError(error);
  }
}

// PATCH /api/ppdb/pendaftar: Verifikasi status seleksi & konversi pendaftar diterima menjadi Siswa aktif
export async function PATCH(request: NextRequest) {
  try {
    const auth = authorize(request, PPDB_ADMIN_ROLES);
    const tenantId = auth.tenantId;
    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const body = await request.json();
    const { pendaftarId, status, catatan, convertToSiswa = false, rombelId } = body;

    if (!pendaftarId) {
      return errorResponse('pendaftarId wajib diisi', 400);
    }

    const allowedStatuses = new Set(['MENDAFTAR', 'TERVERIFIKASI', 'DITERIMA', 'CADANGAN', 'DITOLAK']);
    const nextStatus = status ? String(status).toUpperCase() : 'DITERIMA';
    if (!allowedStatuses.has(nextStatus)) {
      return errorResponse('Status seleksi tidak valid', 400);
    }

    const pendaftar = await prisma.ppdbPendaftar.findFirst({
      where: {
        id: pendaftarId,
        periode: { tenantId },
      },
      include: { seleksi: true },
    });

    if (!pendaftar) {
      return errorResponse('Data pendaftar PPDB tidak ditemukan', 404);
    }

    const result = await prisma.$transaction(async (tx) => {
      const updated = await tx.ppdbPendaftar.update({
        where: { id: pendaftar.id },
        data: { status: nextStatus },
      });

      const hasilSeleksi =
        nextStatus === 'DITERIMA'
          ? 'LOLOS_SELEKSI'
          : nextStatus === 'DITOLAK'
            ? 'TIDAK_LOLOS'
            : nextStatus === 'CADANGAN'
              ? 'CADANGAN'
              : 'PROSES_VERIFIKASI';

      await tx.ppdbSeleksi.upsert({
        where: { pendaftarId: pendaftar.id },
        update: {
          hasilSeleksi,
          catatan: catatan || `Status diperbarui menjadi ${nextStatus} oleh ${auth.nama || auth.username}`,
        },
        create: {
          pendaftarId: pendaftar.id,
          hasilSeleksi,
          catatan: catatan || `Status ditetapkan ${nextStatus}`,
        },
      });

      let convertedSiswa: any = null;
      let generatedAccount: any = null;

      if (convertToSiswa && nextStatus === 'DITERIMA') {
        // Cek apakah siswa sudah pernah dikonversi berdasarkan NISN atau nomorPendaftaran
        const existingSiswa = await tx.siswa.findFirst({
          where: {
            tenantId,
            OR: [
              ...(pendaftar.nisn ? [{ nisn: pendaftar.nisn }] : []),
              ...(pendaftar.nomorPendaftaran ? [{ nis: pendaftar.nomorPendaftaran }] : []),
            ],
          },
        });

        if (!existingSiswa) {
          const cleanCode = (pendaftar.nisn || pendaftar.nomorPendaftaran || Date.now().toString().slice(-6))
            .replace(/[^a-zA-Z0-9]/g, '')
            .toLowerCase();
          const username = `siswa.${cleanCode}`;
          const existingUser = await tx.user.findFirst({ where: { tenantId, username } });
          const finalUsername = existingUser ? `${username}.${Date.now().toString().slice(-4)}` : username;
          const defaultPassword = 'password123';
          const hashedPassword = await hashPassword(defaultPassword);

          const newUser = await tx.user.create({
            data: {
              tenantId,
              username: finalUsername,
              email: pendaftar.email || `${finalUsername}@siswa.smkdwkromengan.sch.id`,
              password: hashedPassword,
              nama: pendaftar.namaLengkap,
              role: Role.SISWA,
              isActive: true,
            },
          });

          // Cari rombel kelas X sesuai pilihan jurusan atau parameter
          let targetRombelId = rombelId || null;
          if (!targetRombelId) {
            const isTkj = (pendaftar.programKeahlianPilihan1 || '').toUpperCase().includes('TKJ') ||
              (pendaftar.programKeahlianPilihan1 || '').toUpperCase().includes('KOMPUTER');
            const matchedRombel = await tx.rombel.findFirst({
              where: {
                tenantId,
                tingkat: 10,
                ...(isTkj ? { nama: { contains: 'TKJ', mode: 'insensitive' } } : {}),
              },
            }) || await tx.rombel.findFirst({ where: { tenantId, tingkat: 10 } });
            targetRombelId = matchedRombel?.id || null;
          }

          convertedSiswa = await tx.siswa.create({
            data: {
              tenantId,
              userId: newUser.id,
              nis: pendaftar.nomorPendaftaran || cleanCode,
              nisn: pendaftar.nisn || null,
              nik: pendaftar.nik || null,
              namaLengkap: pendaftar.namaLengkap,
              tempatLahir: pendaftar.tempatLahir || null,
              tanggalLahir: pendaftar.tanggalLahir || null,
              jenisKelamin: pendaftar.jenisKelamin || 'L',
              agama: pendaftar.agama || 'Islam',
              alamat: pendaftar.alamat || null,
              telepon: pendaftar.telepon || null,
              email: pendaftar.email || newUser.email,
              asalSekolah: pendaftar.asalSekolah || null,
              namaAyah: pendaftar.namaAyah || null,
              namaIbu: pendaftar.namaIbu || null,
              teleponOrtu: pendaftar.teleponOrtu || null,
              rombelId: targetRombelId,
              statusSiswa: 'AKTIF',
              isActive: true,
            },
          });

          generatedAccount = {
            username: newUser.username,
            defaultPassword,
          };
        } else {
          convertedSiswa = existingSiswa;
        }
      }

      await tx.logActivity.create({
        data: {
          tenantId,
          userId: auth.userId,
          action: 'PPDB_VERIFIKASI',
          module: 'PPDB',
          detail: `Verifikasi PPDB ${pendaftar.nomorPendaftaran} (${pendaftar.namaLengkap}) -> ${nextStatus}${convertedSiswa ? ' & dikonversi ke Siswa Aktif' : ''}`,
          ipAddress: request.headers.get('x-forwarded-for') || 'unknown',
        },
      }).catch(() => {});

      return { updated, convertedSiswa, generatedAccount };
    });

    return successResponse(result, `Status pendaftar ${pendaftar.namaLengkap} berhasil diperbarui ke ${nextStatus}`, 200);
  } catch (error) {
    return handleApiError(error);
  }
}

