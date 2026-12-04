import crypto from 'crypto';
import bcrypt from 'bcryptjs';
import { PrismaClient, Role } from '@prisma/client';

const prisma = new PrismaClient();

const PRIVILEGED_ROLES: Role[] = [
  Role.SUPER_ADMIN,
  Role.ADMIN_SEKOLAH,
  Role.KEPALA_SEKOLAH,
  Role.BENDAHARA,
  Role.KTU,
  Role.OPERATOR,
  Role.WAKA_KURIKULUM,
  Role.WAKA_KESISWAAN,
  Role.WAKA_HUMAS,
  Role.WAKA_SARPRAS,
];

function generateStrongPassword(): string {
  const raw = crypto.randomBytes(9).toString('base64url');
  return `Smk#${raw}!9`;
}

async function main() {
  const dryRun = process.argv.includes('--dry-run');
  const users = await prisma.user.findMany({
    where: { role: { in: PRIVILEGED_ROLES }, isActive: true },
    orderBy: [{ role: 'asc' }, { username: 'asc' }],
  });

  console.log(`\n=== ROTASI PASSWORD AKUN ISTIMEWA (${dryRun ? 'DRY RUN' : 'LIVE'}) ===`);
  console.log(`Total akun target: ${users.length}\n`);

  for (const u of users) {
    const newPassword = generateStrongPassword();
    if (!dryRun) {
      const hash = await bcrypt.hash(newPassword, 12);
      await prisma.user.update({
        where: { id: u.id },
        data: { password: hash, refreshToken: null },
      });
    }
    console.log(`${u.role.padEnd(18)} | ${u.username.padEnd(18)} | ${dryRun ? '(dry-run)' : newPassword}`);
  }
  console.log('\nSimpan output ini di password manager offline. Jangan pernah unggah ke webroot atau git!\n');
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(() => prisma.$disconnect());

