import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';

// POST /api/ppdb/daftar (Pendaftaran Mandiri Calon Siswa Baru)
export async function POST(request: NextRequest) {
  try {
    const body = await request.json();
    const {
      tenantKode = 'SMK-DW-KROMENGAN',
      namaLengkap,
      nisn,
      nik,
      tempatLahir,
      tanggalLahir,
      jenisKelamin,
      agama,
      alamat,
      telepon,
      email,
      asalSekolah,
      programKeahlianPilihan1,
      programKeahlianPilihan2,
      namaAyah,
      namaIbu,
      teleponOrtu,
    } = body;

    if (!namaLengkap || !telepon || !programKeahlianPilihan1) {
      return errorResponse('Nama lengkap, nomor WhatsApp/telepon, dan pilihan jurusan wajib diisi', 400);
    }

    const tenant = await prisma.tenant.findUnique({
      where: { kode: tenantKode },
    });

    if (!tenant) {
      return errorResponse('Sekolah tidak ditemukan', 404);
    }

    // Ambil periode aktif
    let periode = await prisma.ppdbPeriode.findFirst({
      where: { tenantId: tenant.id, isActive: true },
    });

    // Jika belum ada periode aktif, buat default periode otomatis
    if (!periode) {
      periode = await prisma.ppdbPeriode.create({
        data: {
          tenantId: tenant.id,
          tahunAjaran: '2026/2027',
          nama: 'PPDB 2026/2027 Gelombang 1',
          tanggalMulai: new Date(),
          tanggalSelesai: new Date(Date.now() + 90 * 24 * 60 * 60 * 1000),
          kuotaTotal: 250,
          isActive: true,
        },
      });
    }

    // Cek apakah NISN sudah pernah mendaftar di periode ini
    if (nisn) {
      const existing = await prisma.ppdbPendaftar.findFirst({
        where: { periodeId: periode.id, nisn },
      });
      if (existing) {
        return errorResponse(
          `Siswa dengan NISN ${nisn} sudah terdaftar dengan Nomor Pendaftaran: ${existing.nomorPendaftaran}`,
          409
        );
      }
    }

    // Hitung nomor pendaftaran otomatis
    const totalPendaftar = await prisma.ppdbPendaftar.count({
      where: { periodeId: periode.id },
    });
    const nomorUrut = String(totalPendaftar + 1).padStart(4, '0');
    const tahun = new Date().getFullYear();
    const nomorPendaftaran = `PPDB-${tahun}-${nomorUrut}`;

    // Buat data pendaftar baru
    const pendaftar = await prisma.ppdbPendaftar.create({
      data: {
        periodeId: periode.id,
        nomorPendaftaran,
        namaLengkap: namaLengkap.trim(),
        nik: nik ? String(nik).trim() : null,
        nisn: nisn ? String(nisn).trim() : null,
        tempatLahir: tempatLahir || null,
        tanggalLahir: tanggalLahir ? new Date(tanggalLahir) : null,
        jenisKelamin: jenisKelamin || 'L',
        agama: agama || 'Islam',
        alamat: alamat || null,
        telepon: String(telepon).trim(),
        email: email || null,
        asalSekolah: asalSekolah || 'SMP/MTs',
        programKeahlianPilihan1,
        programKeahlianPilihan2: programKeahlianPilihan2 || null,
        namaAyah: namaAyah || null,
        namaIbu: namaIbu || null,
        teleponOrtu: teleponOrtu || null,
        status: 'MENDAFTAR',
      },
    });

    // Inisialisasi record seleksi
    await prisma.ppdbSeleksi.create({
      data: {
        pendaftarId: pendaftar.id,
        hasilSeleksi: 'PROSES_VERIFIKASI',
        catatan: 'Berkas formulir pendaftaran awal telah diterima oleh sistem online.',
      },
    });

    return successResponse({
      nomorPendaftaran: pendaftar.nomorPendaftaran,
      namaLengkap: pendaftar.namaLengkap,
      nisn: pendaftar.nisn,
      jurusanPilihan: pendaftar.programKeahlianPilihan1,
      asalSekolah: pendaftar.asalSekolah,
      status: pendaftar.status,
      tanggalDaftar: pendaftar.createdAt,
      pesan: `Pendaftaran berhasil! Simpan Nomor Pendaftaran Anda: ${nomorPendaftaran} untuk cek pengumuman dan daftar ulang.`,
    }, 'Pendaftaran PPDB Online Berhasil!', 201);

  } catch (error) {
    return handleApiError(error);
  }
}
