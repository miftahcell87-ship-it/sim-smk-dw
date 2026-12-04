import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize, comparePassword, hashPassword } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { changePasswordSchema, validateBody } from '@/lib/validators';

// POST /api/auth/change-password
export async function POST(request: NextRequest) {
  try {
    const auth = authorize(request);
    const body = await request.json();
    const { oldPassword, newPassword } = validateBody(changePasswordSchema, body);

    const user = await prisma.user.findUnique({
      where: { id: auth.userId },
    });

    if (!user) {
      return errorResponse('Pengguna tidak ditemukan', 404);
    }

    const isMatch = await comparePassword(oldPassword, user.password);
    if (!isMatch) {
      return errorResponse('Password lama Anda salah', 400);
    }

    const hashedPassword = await hashPassword(newPassword);
    await prisma.user.update({
      where: { id: auth.userId },
      data: { password: hashedPassword, refreshToken: null },
    });

    return successResponse(null, 'Password berhasil diubah. Silakan gunakan password baru untuk masuk berikutnya.');
  } catch (error) {
    return handleApiError(error);
  }
}
