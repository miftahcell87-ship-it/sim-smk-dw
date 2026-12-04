import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { chatMessageCreateSchema, validateBody } from '@/lib/validators';

// GET /api/chat/messages
export async function GET(request: NextRequest) {
  try {
    const auth = authorize(request);
    const { searchParams } = new URL(request.url);
    const roomId = searchParams.get('roomId');

    if (!roomId) {
      return errorResponse('roomId wajib disertakan', 400);
    }

    // Verifikasi isolasi tenant ruang percakapan
    const room = await prisma.chatRoom.findUnique({ where: { id: roomId } });
    if (!room) {
      return errorResponse('Ruang percakapan tidak ditemukan', 404);
    }
    if (auth.role !== 'SUPER_ADMIN' && auth.tenantId && room.tenantId !== auth.tenantId) {
      return errorResponse('Anda tidak memiliki akses ke ruang percakapan sekolah lain', 403);
    }

    const messages = await prisma.chatMessage.findMany({
      where: {
        roomId,
        isDeleted: false,
      },
      include: {
        sender: {
          select: { id: true, username: true, role: true },
        },
      },
      orderBy: { createdAt: 'asc' },
      take: 100,
    });

    return successResponse(messages, 'Pesan percakapan berhasil diambil');

  } catch (error) {
    return handleApiError(error);
  }
}

// POST /api/chat/messages
export async function POST(request: NextRequest) {
  try {
    const auth = authorize(request);
    const body = await request.json();
    const validated = validateBody(chatMessageCreateSchema, body);
    const { roomId, content, fileUrl, fileType } = validated;

    // Verifikasi isolasi tenant ruang percakapan
    const room = await prisma.chatRoom.findUnique({ where: { id: roomId } });
    if (!room) {
      return errorResponse('Ruang percakapan tidak ditemukan', 404);
    }
    if (auth.role !== 'SUPER_ADMIN' && auth.tenantId && room.tenantId !== auth.tenantId) {
      return errorResponse('Anda tidak memiliki akses ke ruang percakapan sekolah lain', 403);
    }

    const message = await prisma.chatMessage.create({
      data: {
        roomId,
        senderId: auth.userId,
        content: content ? content.trim() : null,
        fileUrl: fileUrl || null,
        fileType: fileType || null,
      },
      include: {
        sender: {
          select: { id: true, username: true, role: true },
        },
      },
    });

    return successResponse(message, 'Pesan terkirim', 201);

  } catch (error) {
    return handleApiError(error);
  }
}
