import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { Role } from '@prisma/client';
import fs from 'fs';
import path from 'path';

// Profil default resmi SMKS Dharma Wanita Kromengan
export const DEFAULT_SCHOOL_PROFILE = {
  namaSekolah: 'SMKS Dharma Wanita Kromengan',
  yayasan: 'YPLP PGRI / Yayasan Dharma Wanita',
  npsn: '20517748',
  akreditasi: 'B',
  tagline: 'Sekolah Vokasi Berkarakter, Unggul & Siap Kerja (BMW)',
  alamat: 'Jl. Nailun Selatan No. 22, Kromengan, Malang',
  kota: 'Kabupaten Malang',
  provinsi: 'Jawa Timur',
  kodePos: '65165',
  telepon: '(0341) 385555',
  email: 'smk.kromengan0735@gmail.com',
  website: 'https://smkdw.id',
  portalApp: 'https://app.smkdw.id',
  whatsappPpdb: '6285700000000',
  jamPelayanan: 'Senin - Sabtu: 07:00 - 15:00 WIB',
  mapsEmbedUrl: 'https://www.google.com/maps/embed?pb=!1m18!1m12!1m3!1d3950.045763529323!2d112.5194411!3d-8.1362244!2m3!1f0!2f0!3f0!3m2!1i1024!2i768!4f13.1!3m3!1m2!1s0x2e789ecc33215979%3A0xc3cf9c7b94ce518f!2sSMK%20Dharma%20Wanita%20Kromengan!5e0!3m2!1sid!2sid!4v1700000000000',
  logoUrl: '/school_assets/logo_smk_hd.png',
  cardBackgroundFront: '/templates/Template_Desain_ID_Card_CR80_Depan.png',
  cardBackgroundBack: '/templates/Template_Desain_ID_Card_CR80_Belakang.png',

  // Pimpinan Sekolah
  kepsek: {
    nama: 'Drs. H. Mulyono, M.Pd.',
    nip: '197508122000031001',
    jabatan: 'Kepala SMKS Dharma Wanita Kromengan',
    foto: '/school_assets/kepala_sekolah.jpg',
    judulSambutan: 'Membangun Kompetensi Kejuruan dengan Karakter Kuat, Disiplin, dan Adaptasi Teknologi Terkini',
    isiSambutan: 'Assalamu’alaikum Warahmatullahi Wabarakatuh,\n\nPuji syukur ke hadirat Allah SWT atas peluncuran portal terpadu dan PPDB Online SMKS Dharma Wanita Kromengan tahun ajaran 2026/2027. Sekolah kami berkomitmen menjadi wadah pembinaan generasi muda yang berakhlak mulia, kompeten di bidang vokasi, serta berdaya saing tinggi.\n\nMelalui program keahlian unggulan Teknik Sepeda Motor (Standar Astra Honda AHASS) dan Teknik Komputer & Jaringan (Mikrotik Academy), kami memastikan setiap siswa memperoleh keahlian praktis yang langsung dibutuhkan dunia industri.\n\nWassalamu’alaikum Warahmatullahi Wabarakatuh.'
  },

  // Pengaturan PPDB Online
  ppdb: {
    status: 'BUKA', // BUKA | TUTUP
    tahunAjaran: '2026/2027',
    gelombang: 'Gelombang 1 (Reguler & Beasiswa)',
    biayaPendaftaran: 'Gratis (Bebas Biaya Formulir)',
    uangGedung: 'Bebas Uang Gedung 100%',
    kuota: 120,
    linkBrosur: '/uploads/brosur_ppdb_2026.pdf',
    linkApk: '/download/DW_REV_4_0.apk',
    catatan: 'Dapatkan seragam praktik gratis untuk 50 pendaftar pertama!'
  },

  // Program Keahlian Vokasi
  jurusan: [
    {
      kode: 'TSM',
      nama: 'Teknik Sepeda Motor',
      sub: 'Standar Astra Honda (AHASS)',
      deskripsi: 'Mencetak mekanik andal dan teknisi injeksi modern dengan sertifikasi industri. Langsung terserap di jaringan AHASS & memiliki teaching factory bengkel resmi.',
      prospek: 'Mekanik Sepeda Motor, Service Advisor, Modifikator, Wirausaha Bengkel Motor Mandiri.',
      fasilitas: 'Bengkel Praktik Standar Astra, Scanner Injeksi Honda, SST Lengkap'
    },
    {
      kode: 'TKJ',
      nama: 'Teknik Komputer & Jaringan',
      sub: 'Mikrotik Academy & Fiber Optic',
      deskripsi: 'Menguasai perakitan komputer, instalasi Linux/Windows, konfigurasi Routerboard Mikrotik, jaringan kabel Fiber Optic, dan administrasi server cloud.',
      prospek: 'Network Administrator, Teknisi ISP / Fiber Optic, IT Support Officer, Freelance Web Engineer.',
      fasilitas: 'Lab Komputer AC, Routerboard Mikrotik per Siswa, Splicer Fiber Optic, Server Cloud'
    }
  ],

  // Fasilitas & Keunggulan Calon Siswa (4 Kartu)
  fasilitas: [
    {
      title: 'Bebas Uang Gedung',
      desc: 'Bebas pungutan sumbangan pembangunan gedung bagi seluruh pendaftar.'
    },
    {
      title: 'Beasiswa Prestasi',
      desc: 'Tersedia beasiswa rapor, tahfidz Qur’an, dan beasiswa kurang mampu.'
    },
    {
      title: 'Bursa Kerja Khusus',
      desc: 'Penyaluran langsung kerja ke 15+ mitra DU/DI ternama Jawa Timur.'
    },
    {
      title: 'Free Akses Hotspot',
      desc: 'Lab komputer full AC, internet gigabit, dan bengkel praktik motor lengkap.'
    }
  ],

  // Visi & Misi
  visi: 'Terwujudnya Lembaga Pendidikan Menengah Kejuruan yang Unggul, Berkarakter Religius, Adaptif terhadap Kemajuan IPTEK, dan Menghasilkan Lulusan yang Mandiri serta Terserap di Dunia Industri.',
  misi: [
    'Menyelenggarakan pendidikan kejuruan yang berlandaskan iman dan taqwa kepada Tuhan Yang Maha Esa.',
    'Mengembangkan kurikulum berbasis industri yang selaras dengan kebutuhan dunia usaha dan dunia kerja (DUDI).',
    'Menyediakan sarana dan prasarana laboratorium serta bengkel standar industri modern.',
    'Membekali peserta didik dengan jiwa kewirausahaan (entrepreneurship) yang tangguh dan mandiri.'
  ]
};

// Helper untuk mencari primary tenant
async function resolveTenantId(requestTenantId?: string | null): Promise<string> {
  if (requestTenantId) return requestTenantId;

  const tenantDw = await prisma.tenant.findFirst({
    where: {
      OR: [
        { kode: 'SMK-DW-KROMENGAN' },
        { nama: { contains: 'Dharma Wanita', mode: 'insensitive' } }
      ]
    }
  });

  if (tenantDw) return tenantDw.id;

  const firstTenant = await prisma.tenant.findFirst();
  if (firstTenant) return firstTenant.id;

  throw new Error('Tenant tidak ditemukan dalam database');
}

// GET: Publik (Website smkdw.id & Flutter App)
export async function GET(request: NextRequest) {
  try {
    const { searchParams } = new URL(request.url);
    const tenantParam = searchParams.get('tenantId');

    const tenantId = await resolveTenantId(tenantParam);

    const configRecord = await prisma.tenantConfig.findUnique({
      where: {
        tenantId_key: {
          tenantId,
          key: 'PROFILE_SEKOLAH_CONFIG',
        },
      },
    });

    if (configRecord && configRecord.value) {
      try {
        const parsed = JSON.parse(configRecord.value);
        // Merge dengan defaults agar jika ada key baru tetap aman
        const merged = { ...DEFAULT_SCHOOL_PROFILE, ...parsed };
        return successResponse(merged, 'Profil sekolah berhasil dimuat dari database');
      } catch (e) {
        console.error('Error parsing stored school profile json:', e);
      }
    }

    // Fallback: baca dari file cache jika ada
    const cachePath = path.join(process.cwd(), 'public', 'profile_config.json');
    if (fs.existsSync(cachePath)) {
      try {
        const fileContent = fs.readFileSync(cachePath, 'utf8');
        const parsedFile = JSON.parse(fileContent);
        return successResponse({ ...DEFAULT_SCHOOL_PROFILE, ...parsedFile }, 'Profil sekolah dimuat dari cache');
      } catch (err) {
        // Abaikan jika error baca file
      }
    }

    // Default response jika belum ada config
    return successResponse(DEFAULT_SCHOOL_PROFILE, 'Profil sekolah default SMKS Dharma Wanita');
  } catch (error) {
    return handleApiError(error);
  }
}

// POST / PUT: Admin Protected (Simpan Perubahan Konten Web & PPDB)
export async function POST(request: NextRequest) {
  try {
    const auth = authorize(request, [
      Role.SUPER_ADMIN,
      Role.ADMIN_SEKOLAH,
      Role.KEPALA_SEKOLAH,
      Role.WAKA_KURIKULUM,
      Role.WAKA_KESISWAAN,
      Role.WAKA_HUMAS,
      Role.KTU,
      Role.STAF_TU,
      Role.OPERATOR,
    ]);

    const body = await request.json();

    const tenantId = await resolveTenantId(auth.tenantId || body.tenantId);

    // Pertahankan data profil existing di database agar partial update (misal kopSurat) tidak menimpa field lain
    let existingProfile: Record<string, any> = {};
    const existingCfg = await prisma.tenantConfig.findUnique({
      where: {
        tenantId_key: {
          tenantId,
          key: 'PROFILE_SEKOLAH_CONFIG',
        },
      },
    });
    if (existingCfg?.value) {
      try {
        existingProfile = JSON.parse(existingCfg.value);
      } catch (_) {}
    }

    // Merge dengan default & existing agar struktur konsisten
    const updatedProfile = {
      ...DEFAULT_SCHOOL_PROFILE,
      ...existingProfile,
      ...body,
      updatedAt: new Date().toISOString(),
      updatedBy: auth.nama || auth.username,
    };

    const jsonString = JSON.stringify(updatedProfile, null, 2);

    // Simpan ke PostgreSQL TenantConfig
    await prisma.tenantConfig.upsert({
      where: {
        tenantId_key: {
          tenantId,
          key: 'PROFILE_SEKOLAH_CONFIG',
        },
      },
      update: {
        value: jsonString,
        updatedAt: new Date(),
      },
      create: {
        tenantId,
        key: 'PROFILE_SEKOLAH_CONFIG',
        value: jsonString,
      },
    });

    // Sync ke static cache file di public/profile_config.json
    try {
      const publicDir = path.join(process.cwd(), 'public');
      if (!fs.existsSync(publicDir)) {
        fs.mkdirSync(publicDir, { recursive: true });
      }
      fs.writeFileSync(path.join(publicDir, 'profile_config.json'), jsonString, 'utf8');
    } catch (fsErr) {
      console.warn('Gagal menulis cache profile_config.json:', fsErr);
    }

    return successResponse(updatedProfile, 'Profil sekolah dan PPDB berhasil diperbarui!');
  } catch (error) {
    return handleApiError(error);
  }
}

export async function PUT(request: NextRequest) {
  return POST(request);
}

