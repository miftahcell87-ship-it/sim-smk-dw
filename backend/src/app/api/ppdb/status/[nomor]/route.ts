import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';

// GET /api/ppdb/status/[nomor]
export async function GET(
  _request: NextRequest,
  { params }: { params: Promise<{ nomor: string }> }
) {
  try {
    const { nomor } = await params;
    const query = decodeURIComponent(nomor).trim();

    if (!query) {
      return errorResponse('Nomor pendaftaran atau NISN tidak valid', 400);
    }

    const pendaftar = await prisma.ppdbPendaftar.findFirst({
      where: {
        OR: [
          { nomorPendaftaran: { equals: query, mode: 'insensitive' } },
          { nisn: query },
        ],
      },
      include: {
        periode: {
          select: { nama: true, tahunAjaran: true },
        },
        seleksi: true,
        dokumen: {
          select: { jenis: true, isVerified: true },
        },
      },
    });

    if (!pendaftar) {
      return errorResponse(`Data pendaftar dengan nomor atau NISN "${query}" tidak ditemukan`, 404);
    }

    return successResponse({
      nomorPendaftaran: pendaftar.nomorPendaftaran,
      namaLengkap: pendaftar.namaLengkap,
      nisn: pendaftar.nisn,
      asalSekolah: pendaftar.asalSekolah,
      jurusanPilihan1: pendaftar.programKeahlianPilihan1,
      jurusanPilihan2: pendaftar.programKeahlianPilihan2,
      periode: `${pendaftar.periode.nama} (${pendaftar.periode.tahunAjaran})`,
      statusPendaftaran: pendaftar.status,
      hasilSeleksi: pendaftar.seleksi?.hasilSeleksi || 'DALAM_PROSES',
      catatanPanitia: pendaftar.seleksi?.catatan || 'Menunggu verifikasi berkas dan pengumuman resmi.',
      dokumenTerverifikasi: pendaftar.dokumen.filter(d => d.isVerified).length,
      totalDokumen: pendaftar.dokumen.length,
      tanggalPendaftaran: pendaftar.createdAt,
    }, 'Status pendaftaran PPDB berhasil ditemukan');

  } catch (error) {
    return handleApiError(error);
  }
}
