import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';

// GET /api/chat/rooms
export async function GET(request: NextRequest) {
  try {
    const auth = authorize(request);
    const tenantId = auth.tenantId;

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    // Ambil ruangan chat di sekolah ini di mana user tergabung
    let rooms = await prisma.chatRoom.findMany({
      where: {
        tenantId,
        members: {
          some: { userId: auth.userId },
        },
      },
      include: {
        members: {
          include: {
            user: { select: { id: true, username: true, role: true } },
          },
        },
        messages: {
          orderBy: { createdAt: 'desc' },
          take: 1,
          include: {
            sender: { select: { id: true, username: true, role: true } },
          },
        },
      },
      orderBy: { createdAt: 'desc' },
    });

    // Jika belum ada chat room default, buatkan secara otomatis (Grup Resmi Sekolah & Pengumuman)
    if (rooms.length === 0) {
      const roomUtama = await prisma.chatRoom.create({
        data: {
          tenantId,
          nama: 'Ruang Informasi & Komunikasi Terpadu SMK SAS',
          jenis: 'GROUP',
          deskripsi: 'Forum resmi komunikasi antar sivitas akademika SMK SAS Terpadu',
          members: {
            create: {
              userId: auth.userId,
              role: 'ADMIN',
            },
          },
          messages: {
            create: {
              senderId: auth.userId,
              content: 'Selamat datang di Super App SIM-SMK SAS! Seluruh pengumuman dan koordinasi dapat diakses secara real-time di sini.',
            },
          },
        },
        include: {
          members: {
            include: {
              user: { select: { id: true, username: true, role: true } },
            },
          },
          messages: {
            include: {
              sender: { select: { id: true, username: true, role: true } },
            },
          },
        },
      });
      rooms = [roomUtama];
    }

    return successResponse(rooms, 'Daftar ruangan percakapan internal berhasil dimuat');

  } catch (error) {
    return handleApiError(error);
  }
}

// POST /api/chat/rooms
export async function POST(request: NextRequest) {
  try {
    const auth = authorize(request);
    const tenantId = auth.tenantId;

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const body = await request.json();
    const { nama, jenis = 'GROUP', deskripsi, memberUserIds = [] } = body;

    if (!nama) {
      return errorResponse('Nama grup percakapan wajib diisi', 400);
    }

    const allMembers = Array.from(new Set([auth.userId, ...memberUserIds]));

    const room = await prisma.chatRoom.create({
      data: {
        tenantId,
        nama: nama.trim(),
        jenis,
        deskripsi: deskripsi || null,
        members: {
          create: allMembers.map((uid) => ({
            userId: uid,
            role: uid === auth.userId ? 'ADMIN' : 'MEMBER',
          })),
        },
      },
      include: {
        members: {
          include: {
            user: { select: { id: true, username: true, role: true } },
          },
        },
      },
    });

    return successResponse(room, 'Grup percakapan berhasil dibentuk', 201);

  } catch (error) {
    return handleApiError(error);
  }
}
