import { PrismaClient, Role } from '@prisma/client';
import bcrypt from 'bcryptjs';

const prisma = new PrismaClient();

async function main() {
  console.log('🌱 Memulai proses seeding database SIM-SMK SAS...');

  const defaultPassword = await bcrypt.hash('password123', 12);

  // 1. Buat Super Admin (Global platform level)
  const superAdmin = await prisma.user.upsert({
    where: {
      tenantId_username: {
        tenantId: '',
        username: 'superadmin',
      },
    },
    update: {},
    create: {
      username: 'superadmin',
      password: defaultPassword,
      nama: 'Super Administrator SAS',
      email: 'superadmin@smksas.sch.id',
      role: Role.SUPER_ADMIN,
    },
  }).catch(async () => {
    // If compound unique requires null or handled differently
    const existing = await prisma.user.findFirst({ where: { username: 'superadmin' } });
    if (existing) return existing;
    return prisma.user.create({
      data: {
        username: 'superadmin',
        password: defaultPassword,
        nama: 'Super Administrator SAS',
        email: 'superadmin@smksas.sch.id',
        role: Role.SUPER_ADMIN,
      },
    });
  });

  console.log('✅ Super Admin dibuat:', superAdmin.username);

  // 2. Buat Tenant Sekolah Perdana (SMK SAS)
  const tenant = await prisma.tenant.upsert({
    where: { kode: 'SMK-SAS-1' },
    update: {},
    create: {
      kode: 'SMK-SAS-1',
      nama: 'SMK SAS 1 Jakarta',
      npsn: '20109988',
      alamat: 'Jl. Pendidikan Kejuruan Terpadu No. 10',
      kota: 'Jakarta Timur',
      provinsi: 'DKI Jakarta',
      telepon: '021-88997766',
      email: 'info@smksas1.sch.id',
      website: 'https://smksas1.sch.id',
      configs: {
        create: [
          { key: 'RADIUS_ABSENSI_METER', value: '150' },
          { key: 'LATITUDE_SEKOLAH', value: '-6.229728' },
          { key: 'LONGITUDE_SEKOLAH', value: '106.928169' },
          { key: 'JAM_MASUK_MAKSIMAL', value: '07:15' },
          { key: 'JAM_PULANG_MINIMAL', value: '15:30' },
        ],
      },
    },
  });

  console.log('✅ Tenant Sekolah dibuat:', tenant.nama, `[Kode: ${tenant.kode}]`);

  // 3. User Seed List untuk Sekolah
  const schoolUsers = [
    { username: 'admin.sas', nama: 'Admin Sekolah SAS', role: Role.ADMIN_SEKOLAH, email: 'admin@smksas1.sch.id' },
    { username: 'kepsek.sas', nama: 'Drs. H. Ahmad Dahlan, M.Pd.', role: Role.KEPALA_SEKOLAH, email: 'kepsek@smksas1.sch.id' },
    { username: 'kurikulum.sas', nama: 'Budi Santoso, S.Pd., M.Kom.', role: Role.WAKA_KURIKULUM, email: 'kurikulum@smksas1.sch.id' },
    { username: 'kesiswaan.sas', nama: 'Rahmat Hidayat, S.Pd.', role: Role.WAKA_KESISWAAN, email: 'kesiswaan@smksas1.sch.id' },
    { username: 'sarpras.sas', nama: 'Hendra Gunawan, S.T.', role: Role.WAKA_SARPRAS, email: 'sarpras@smksas1.sch.id' },
    { username: 'humas.sas', nama: 'Siti Nurhaliza, S.Pd.', role: Role.WAKA_HUMAS, email: 'humas@smksas1.sch.id' },
    { username: 'ktu.sas', nama: 'Dra. Endang Sulastri', role: Role.KTU, email: 'ktu@smksas1.sch.id' },
    { username: 'bendahara.sas', nama: 'Ratna Dewi, S.E., M.M.', role: Role.BENDAHARA, email: 'bendahara@smksas1.sch.id' },
    { username: 'operator.sas', nama: 'Fajar Nugraha, S.Kom.', role: Role.OPERATOR, email: 'operator@smksas1.sch.id' },
    { username: 'gurubk.sas', nama: 'Dewi Kartika, S.Psi., M.Pd.', role: Role.GURU_BK, email: 'bk@smksas1.sch.id' },
    { username: 'walikelas.sas', nama: 'Agus Setiawan, S.Pd.', role: Role.WALI_KELAS, email: 'walikelas@smksas1.sch.id' },
    { username: 'guru.tsm', nama: 'Wahyu Hidayat, S.T.', role: Role.GURU, email: 'guru.tsm@smksas1.sch.id' },
    { username: 'bengkel.sas', nama: 'Ir. Joko Susilo', role: Role.KEPALA_BENGKEL, email: 'bengkel@smksas1.sch.id' },
    { username: 'labtkj.sas', nama: 'Rian Pratama, M.Kom.', role: Role.KEPALA_LAB_KOMPUTER, email: 'labtkj@smksas1.sch.id' },
    { username: 'labipas.sas', nama: 'Nurul Hidayati, S.Si.', role: Role.KEPALA_LAB_IPAS, email: 'labipas@smksas1.sch.id' },
    { username: 'perpus.sas', nama: 'Sri Rahayu, S.I.Pust.', role: Role.KEPALA_PERPUSTAKAAN, email: 'perpus@smksas1.sch.id' },
    { username: 'satpam.sas', nama: 'Bambang Supriyanto', role: Role.SATPAM, email: 'satpam@smksas1.sch.id' },
    { username: 'uks.sas', nama: 'Ns. Fitri Handayani, S.Kep.', role: Role.PETUGAS_UKS, email: 'uks@smksas1.sch.id' },
    { username: 'kantin.sas', nama: 'Ibu Aminah', role: Role.PETUGAS_KANTIN, email: 'kantin@smksas1.sch.id' },
    { username: 'siswa.sas', nama: 'Muhammad Rizky Pratama', role: Role.SISWA, email: 'rizky@siswa.smksas1.sch.id' },
    { username: 'ortu.sas', nama: 'Bapak Pratama', role: Role.ORANG_TUA, email: 'pratama@gmail.com' },
  ];

  for (const u of schoolUsers) {
    const createdUser = await prisma.user.upsert({
      where: {
        tenantId_username: {
          tenantId: tenant.id,
          username: u.username,
        },
      },
      update: {},
      create: {
        tenantId: tenant.id,
        username: u.username,
        password: defaultPassword,
        nama: u.nama,
        email: u.email,
        role: u.role,
      },
    });

    // Otomatisasi e-wallet untuk akun user
    await prisma.ewalletAkun.upsert({
      where: { userId: createdUser.id },
      update: {},
      create: {
        tenantId: tenant.id,
        userId: createdUser.id,
        saldo: 100000, // Saldo awal uji coba Rp 100.000
      },
    });
  }

  console.log(`✅ ${schoolUsers.length} Sample Users beserta E-Wallet berhasil di-seed.`);
  console.log('🎉 Seeding selesai dengan sukses!');
}

main()
  .catch((e) => {
    console.error('❌ Error saat seeding:', e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
