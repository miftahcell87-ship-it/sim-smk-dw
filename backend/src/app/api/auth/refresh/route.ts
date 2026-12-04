import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { verifyRefreshToken, generateAccessToken, generateRefreshToken } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { refreshTokenSchema, validateBody } from '@/lib/validators';

// POST /api/auth/refresh
export async function POST(request: NextRequest) {
  try {
    const body = await request.json();
    const { refreshToken } = validateBody(refreshTokenSchema, body);

    const payload = verifyRefreshToken(refreshToken);
    if (!payload) {
      return errorResponse('Refresh token tidak valid atau telah kedaluwarsa', 401);
    }

    // Pastikan user masih aktif di database
    const user = await prisma.user.findUnique({
      where: { id: payload.userId },
      include: { tenant: true },
    });

    if (!user || !user.isActive) {
      return errorResponse('User tidak ditemukan atau tidak aktif', 403);
    }

    if (user.refreshToken !== refreshToken) {
      return errorResponse('Refresh token tidak cocok atau sudah diganti', 401);
    }

    // Generate token baru
    const newPayload = {
      userId: user.id,
      username: user.username,
      tenantId: user.tenantId,
      role: user.role,
      nama: user.nama,
    };

    const newAccessToken = generateAccessToken(newPayload);
    const newRefreshToken = generateRefreshToken(newPayload);

    // Update refresh token di database
    await prisma.user.update({
      where: { id: user.id },
      data: { refreshToken: newRefreshToken },
    });

    return successResponse({
      accessToken: newAccessToken,
      refreshToken: newRefreshToken,
    }, 'Token berhasil diperbarui');

  } catch (error) {
    return handleApiError(error);
  }
}
