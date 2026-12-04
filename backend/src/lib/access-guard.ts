import prisma from '@/lib/db';
import { JwtPayload } from '@/lib/auth';
import { Role } from '@prisma/client';

export const STUDENT_DATA_STAFF_ROLES: Role[] = [
  Role.SUPER_ADMIN,
  Role.ADMIN_SEKOLAH,
  Role.KEPALA_SEKOLAH,
  Role.WAKA_KURIKULUM,
  Role.WAKA_KESISWAAN,
  Role.WAKA_HUMAS,
  Role.WAKA_SARPRAS,
  Role.BENDAHARA,
  Role.KTU,
  Role.OPERATOR,
  Role.GURU,
  Role.WALI_KELAS,
  Role.GURU_BK,
  Role.KOORDINATOR_BK,
  Role.KAPROG_TSM,
  Role.KAPROG_TKJ,
];

export const FINANCE_STAFF_ROLES: Role[] = [
  Role.SUPER_ADMIN,
  Role.ADMIN_SEKOLAH,
  Role.KEPALA_SEKOLAH,
  Role.BENDAHARA,
  Role.KTU,
  Role.OPERATOR,
  Role.WALI_KELAS,
  Role.WAKA_KESISWAAN,
];

/**
 * Verifies whether `auth` is authorized to view a specific student's private record
 * (rapor, ijazah, SKL, kuitansi, SPP, surat keterangan).
 * - Staff roles in `allowedStaffRoles` can access any student in their tenant.
 * - SISWA can only access their own student record (`targetSiswa.userId === auth.userId`).
 * - ORANG_TUA can only access students linked via OrangTua -> OrangTuaSiswa.
 * - All other roles (ALUMNI, SATPAM, PETUGAS_KANTIN, etc.) are denied.
 */
export async function canAccessStudentRecord(
  auth: JwtPayload,
  targetSiswa: { id: string; userId?: string | null; tenantId?: string | null },
  allowedStaffRoles: Role[] = STUDENT_DATA_STAFF_ROLES
): Promise<boolean> {
  if (auth.role === Role.SUPER_ADMIN) return true;

  if (targetSiswa.tenantId && auth.tenantId && targetSiswa.tenantId !== auth.tenantId) {
    return false;
  }

  if (allowedStaffRoles.includes(auth.role)) {
    return true;
  }

  if (auth.role === Role.SISWA) {
    return Boolean(targetSiswa.userId && targetSiswa.userId === auth.userId);
  }

  if (auth.role === Role.ORANG_TUA) {
    const link = await prisma.orangTuaSiswa.findFirst({
      where: {
        siswaId: targetSiswa.id,
        orangTua: { userId: auth.userId },
      },
      select: { id: true },
    });
    return Boolean(link);
  }

  return false;
}

