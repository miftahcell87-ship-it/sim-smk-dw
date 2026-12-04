import { z } from 'zod';
import { Role } from '@prisma/client';

// ========================================
// AUTH SCHEMAS
// ========================================

export const loginSchema = z.object({
  username: z.string().min(3, 'Username minimal 3 karakter'),
  password: z.string().min(6, 'Password minimal 6 karakter'),
  tenantKode: z.string().optional().nullable(),
});

export const registerSchema = z.object({
  username: z.string().min(3, 'Username minimal 3 karakter').max(50),
  password: z.string().min(6, 'Password minimal 6 karakter'),
  nama: z.string().min(2, 'Nama minimal 2 karakter'),
  email: z.string().email('Email tidak valid').optional().nullable(),
  role: z.nativeEnum(Role).default(Role.SISWA),
  tenantId: z.string().optional().nullable(),
});

export const refreshTokenSchema = z.object({
  refreshToken: z.string().min(1, 'Refresh token wajib diisi'),
});

// ========================================
// TENANT / SEKOLAH SCHEMAS
// ========================================

export const tenantCreateSchema = z.object({
  kode: z.string().min(2, 'Kode sekolah minimal 2 karakter').toUpperCase(),
  nama: z.string().min(3, 'Nama sekolah minimal 3 karakter'),
  npsn: z.string().optional().nullable(),
  alamat: z.string().optional().nullable(),
  kota: z.string().optional().nullable(),
  provinsi: z.string().optional().nullable(),
  telepon: z.string().optional().nullable(),
  email: z.string().email().optional().nullable(),
  website: z.string().optional().nullable(),
});

export const tenantUpdateSchema = tenantCreateSchema.partial();

// ========================================
// GTK SCHEMAS
// ========================================

export const gtkSchema = z.object({
  nip: z.string().optional().nullable(),
  nuptk: z.string().optional().nullable(),
  namaLengkap: z.string().min(2, 'Nama minimal 2 karakter'),
  jenisKelamin: z.enum(['L', 'P']).optional().nullable(),
  tempatLahir: z.string().optional().nullable(),
  tanggalLahir: z.string().optional().nullable(),
  alamat: z.string().optional().nullable(),
  telepon: z.string().optional().nullable(),
  email: z.string().email().optional().nullable(),
  jabatan: z.string().optional().nullable(),
  pangkatGolongan: z.string().optional().nullable(),
  pendidikanTerakhir: z.string().optional().nullable(),
  sertifikasi: z.boolean().default(false),
  bidangKeahlian: z.string().optional().nullable(),
});

// ========================================
// SISWA SCHEMAS
// ========================================

export const siswaSchema = z.object({
  nis: z.string().min(1, 'NIS wajib diisi'),
  nisn: z.string().optional().nullable(),
  nik: z.string().optional().nullable(),
  namaLengkap: z.string().min(2, 'Nama minimal 2 karakter'),
  jenisKelamin: z.enum(['L', 'P']).optional().nullable(),
  tempatLahir: z.string().optional().nullable(),
  tanggalLahir: z.string().optional().nullable(),
  alamat: z.string().optional().nullable(),
  telepon: z.string().optional().nullable(),
  email: z.string().email().optional().nullable(),
  agama: z.string().optional().nullable(),
  statusSiswa: z.string().default('AKTIF'),
});

// ========================================
// ABSENSI & RFID SCHEMAS
// ========================================

export const absensiGpsSchema = z.object({
  latitude: z.coerce.number().finite('Latitude harus berupa angka valid').min(-90).max(90),
  longitude: z.coerce.number().finite('Longitude harus berupa angka valid').min(-180).max(180),
  fotoUrl: z.string().optional().nullable(),
  tipe: z.enum(['MASUK', 'PULANG']).default('MASUK'),
  keterangan: z.string().trim().max(500).optional().nullable(),
});

export const rfidTapSchema = z.object({
  cardUid: z.string().min(1, 'UID kartu wajib diisi'),
  readerId: z.string().min(1, 'Reader ID wajib diisi'),
  lokasi: z.string().default('GERBANG_UTAMA'),
  action: z.enum(['MASUK', 'PULANG', 'PERPUS', 'KANTIN', 'LAB', 'UKS']).default('MASUK'),
});

// ========================================
// HELPDESK & CHAT SCHEMAS
// ========================================

export const helpdeskTicketCreateSchema = z.object({
  judul: z.string().trim().min(3, 'Judul keluhan minimal 3 karakter').max(200),
  deskripsi: z.string().trim().max(2000).optional().nullable(),
  kategori: z.string().trim().max(50).default('SARPRAS'),
  prioritas: z.enum(['RENDAH', 'NORMAL', 'TINGGI', 'DARURAT']).default('NORMAL'),
  lokasi: z.string().trim().max(150).optional().nullable(),
  foto: z.string().trim().max(500).optional().nullable(),
});

export const chatMessageCreateSchema = z.object({
  roomId: z.string().trim().min(1, 'roomId wajib diisi'),
  content: z.string().trim().max(4000, 'Pesan maksimal 4000 karakter').optional().nullable(),
  fileUrl: z.string().trim().max(1000).optional().nullable(),
  fileType: z.string().trim().max(50).optional().nullable(),
}).refine((data) => (data.content && data.content.length > 0) || (data.fileUrl && data.fileUrl.length > 0), {
  message: 'Konten pesan atau lampiran berkas wajib diisi',
  path: ['content'],
});

// ========================================
// BK & UKS SCHEMAS
// ========================================

export const bkPelanggaranCreateSchema = z.object({
  siswaId: z.string().trim().min(1, 'siswaId wajib diisi'),
  jenis: z.string().trim().min(2, 'Jenis pelanggaran minimal 2 karakter').max(200),
  kategori: z.string().trim().max(100).default('Tata Tertib'),
  deskripsi: z.string().trim().max(2000).optional().nullable(),
  poin: z.coerce.number().int().min(1, 'Poin minimal 1').max(100).default(5),
  tindakan: z.string().trim().max(500).optional().nullable(),
  bukti: z.string().trim().max(500).optional().nullable(),
});

export const uksKunjunganCreateSchema = z.object({
  siswaId: z.string().trim().optional().nullable(),
  keluhan: z.string().trim().min(2, 'Keluhan medis minimal 2 karakter').max(500),
  suhu: z.coerce.number().finite().min(30).max(45).default(36.5),
  tekananDarah: z.string().trim().max(20).default('110/70'),
  tindakan: z.string().trim().max(500).default('Istirahat di ruang UKS & pemberian kompres hangat'),
  obatDiberikan: z.string().trim().max(300).default('Paracetamol 500mg'),
  izinPulang: z.coerce.boolean().default(false),
  notifOrtu: z.coerce.boolean().default(true),
  catatan: z.string().trim().max(1000).optional().nullable(),
});

// ========================================
// E-WALLET, MARKETPLACE, TEFA, & KEUANGAN SCHEMAS
// ========================================

export const ewalletPaySchema = z.object({
  nominal: z.coerce.number().finite().positive('Nominal harus lebih dari 0').max(50_000_000, 'Maksimal Rp 50.000.000'),
  merchant: z.string().trim().max(120).optional().nullable(),
  keterangan: z.string().trim().max(300).optional().nullable(),
});

export const ewalletTopupSchema = z.object({
  nominal: z.coerce.number().finite().positive('Nominal harus lebih dari 0').max(10_000_000, 'Maksimal Rp 10.000.000'),
  metode: z.string().trim().max(60).optional().default('TRANSFER_BANK'),
  targetUserId: z.string().trim().optional().nullable(),
});

export const marketplaceProdukSchema = z.object({
  nama: z.string().trim().min(2, 'Nama produk minimal 2 karakter').max(150),
  deskripsi: z.string().trim().max(2000).optional().nullable(),
  harga: z.coerce.number().finite().positive('Harga harus lebih dari 0').max(100_000_000),
  stok: z.coerce.number().int().min(0, 'Stok tidak boleh negatif').max(100_000).default(10),
  kategoriId: z.string().trim().optional().nullable(),
});

export const tefaPesananCreateSchema = z.object({
  unitId: z.string().trim().optional().nullable(),
  pelanggan: z.string().trim().min(2, 'Nama pelanggan wajib diisi').max(150),
  telepon: z.string().trim().max(30).optional().nullable(),
  itemPesanan: z.string().trim().min(2, 'Item pesanan wajib diisi').max(500),
  totalBiaya: z.coerce.number().finite().min(0, 'Total biaya tidak boleh negatif').max(500_000_000).default(0),
  siswaIds: z.any().optional().nullable(),
  guruId: z.string().trim().optional().nullable(),
  tanggalTarget: z.string().optional().nullable(),
  catatan: z.string().trim().max(1000).optional().nullable(),
});

export const changePasswordSchema = z.object({
  oldPassword: z.string().min(1, 'Password lama wajib diisi'),
  newPassword: z.string().min(6, 'Password baru minimal 6 karakter').max(128),
});

// Helper: validate and parse for Zod
export function validateBody<T>(schema: z.ZodSchema<T>, data: unknown): T {
  const result = schema.safeParse(data);
  if (!result.success) {
    const issues = (result.error as any).issues || [];
    const errorDetails = issues.map((e: any) => {
      const pathStr = Array.isArray(e.path) ? e.path.join('.') : 'field';
      return `${pathStr}: ${e.message}`;
    }).join(', ');
    throw new Error(`Validasi gagal: ${errorDetails || result.error.message}`);
  }
  return result.data;
}
