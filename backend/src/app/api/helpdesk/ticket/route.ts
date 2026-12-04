import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { helpdeskTicketCreateSchema, validateBody } from '@/lib/validators';

// GET /api/helpdesk/ticket
export async function GET(request: NextRequest) {
  try {
    const auth = authorize(request);
    const tenantId = auth.tenantId;

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const tickets = await prisma.helpTicket.findMany({
      where: { tenantId },
      include: {
        creator: { select: { id: true, username: true, role: true } },
        assignee: { select: { id: true, username: true, role: true } },
      },
      orderBy: { createdAt: 'desc' },
      take: 50,
    });

    return successResponse(tickets, 'Daftar tiket keluhan sarpras & IT berhasil diambil');

  } catch (error) {
    return handleApiError(error);
  }
}

// POST /api/helpdesk/ticket
export async function POST(request: NextRequest) {
  try {
    const auth = authorize(request);
    const tenantId = auth.tenantId;

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const body = await request.json();
    const validated = validateBody(helpdeskTicketCreateSchema, body);
    const { judul, deskripsi, kategori, prioritas, lokasi, foto } = validated;

    const countTickets = await prisma.helpTicket.count({ where: { tenantId } });
    const ticketNo = `TKT-${new Date().getFullYear()}-${(countTickets + 1).toString().padStart(4, '0')}`;

    const ticket = await prisma.helpTicket.create({
      data: {
        tenantId,
        nomorTicket: ticketNo,
        judul: judul.trim(),
        deskripsi: deskripsi ? deskripsi.trim() : null,
        kategori,
        prioritas,
        lokasi: lokasi || 'Gedung Utama SMK SAS',
        foto: foto || null,
        creatorId: auth.userId,
        status: 'OPEN',
      },
      include: {
        creator: true,
      },
    });

    return successResponse(ticket, 'Laporan keluhan sarpras/IT berhasil dikirimkan ke teknisi sekolah', 201);

  } catch (error) {
    return handleApiError(error);
  }
}
