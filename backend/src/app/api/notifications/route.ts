import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, handleApiError } from '@/lib/api-response';

// GET /api/notifications
export async function GET(request: NextRequest) {
  try {
    const auth = authorize(request);

    const notifications = await prisma.notification.findMany({
      where: {
        userId: auth.userId,
      },
      orderBy: { createdAt: 'desc' },
      take: 50,
    });

    const unreadCount = await prisma.notification.count({
      where: {
        userId: auth.userId,
        isRead: false,
      },
    });

    return successResponse({
      unreadCount,
      notifications,
    }, 'Daftar notifikasi berhasil diambil');

  } catch (error) {
    return handleApiError(error);
  }
}

// PATCH /api/notifications
// Tandai notifikasi sudah dibaca
export async function PATCH(request: NextRequest) {
  try {
    const auth = authorize(request);
    const body = await request.json().catch(() => ({}));
    const { id, markAll = false } = body;

    if (markAll) {
      await prisma.notification.updateMany({
        where: { userId: auth.userId, isRead: false },
        data: { isRead: true },
      });
      return successResponse(null, 'Semua notifikasi ditandai sudah dibaca');
    }

    if (id) {
      const updated = await prisma.notification.update({
        where: { id },
        data: { isRead: true },
      });
      return successResponse(updated, 'Notifikasi ditandai sudah dibaca');
    }

    return successResponse(null, 'Tidak ada perubahan');

  } catch (error) {
    return handleApiError(error);
  }
}
